from sqlalchemy.orm import Session
from core.config import settings

# from langchain_openai import ChatOpenAI

from zai import ZhipuAiClient
from langchain_core.messages import BaseMessage, HumanMessage, SystemMessage, AIMessage
from langchain_core.outputs import ChatResult, ChatGeneration
from langchain_core.language_models.chat_models import BaseChatModel
from langchain_core.callbacks.manager import CallbackManagerForLLMRun
from typing import List, Optional, Any
from pydantic import Field

from langchain_core.prompts import ChatPromptTemplate
from langchain_core.output_parsers import PydanticOutputParser


from core.prompts import STORY_PROMPT
from models.story import Story, StoryNode
from core.models import StoryLLMResponse, StoryNodeLLM


class ChatZhipuAI(BaseChatModel):
    """自定义的智谱AI聊天模型类"""
    
    client: Any = Field(default=None)
    model: str = "GLM-4.7-Flash"
    temperature: float = 0.5
    
    def __init__(self, api_key: str, model: str = "", temperature: float = 0.9, **kwargs):
        super().__init__(**kwargs)
        self.client = ZhipuAiClient(api_key=api_key)
        self.model = model
        self.temperature = temperature
        
    @property
    def _llm_type(self) -> str:
        return "zhipuai"
    
    def _generate(
        self,
        messages: List[BaseMessage],
        stop: Optional[List[str]] = None,
        run_manager: Optional[CallbackManagerForLLMRun] = None,
        **kwargs: Any,
    ) -> ChatResult:
        # 将 LangChain 消息转换为智谱AI格式
        converted_messages = []
        for msg in messages:
            if isinstance(msg, HumanMessage):
                converted_messages.append({"role": "user", "content": msg.content})
            elif isinstance(msg, SystemMessage):
                converted_messages.append({"role": "system", "content": msg.content})
            elif isinstance(msg, AIMessage):
                converted_messages.append({"role": "assistant", "content": msg.content})
            else:
                converted_messages.append({"role": "user", "content": str(msg.content)})
        
        # 调用智谱AI API
        response = self.client.chat.completions.create(
            model=self.model,
            messages=converted_messages,
            temperature=self.temperature,
        )
        
        # 处理响应
        content = response.choices[0].message.content
        
        # 创建 LangChain 格式的输出
        generation = ChatGeneration(message=AIMessage(content=content))
        return ChatResult(generations=[generation])
class StoryGenerator:
    @classmethod
    def _get_llm(cls):
        # TODO: 需要改为能用GLM模型调用的格式
        return ChatZhipuAI(api_key=settings.ZAI_API_KEY, model="GLM-4.7-Flash")
        # return ChatOpenAI(model="gpt-4-turbo")

    @classmethod
    def generate_story(cls, db: Session, session_id: str, theme: str = "fantasy") -> Story:
        llm = cls._get_llm()
        story_parser = PydanticOutputParser(pydantic_object=StoryLLMResponse)
        
        prompt = ChatPromptTemplate.from_messages([
            (
                "system",
                STORY_PROMPT
            ),
            (
                "human",
                f"Create the story with this theme: {theme}"
            )
        ]).partial(format_instructions=story_parser.get_format_instructions())
        
        raw_response = llm.invoke(prompt.invoke({}))
        
        response_text = raw_response
        
        if hasattr(raw_response, "content"):
            response_text = raw_response.content
        
        story_structure = story_parser.parse(response_text)
        
        story_db = Story(title=story_structure.title, session_id=session_id)
        db.add(story_db)
        db.flush()
        
        root_node_data = story_structure.rootNode
        if isinstance(root_node_data, dict):
            root_node_data = StoryNodeLLM.model_validate(root_node_data)
        
        # TODO: process data
        cls._process_story_node(db, story_db.id, root_node_data, is_root=True)
        
        db.commit()
        return story_db

    @classmethod
    def _process_story_node(cls, db: Session, story_id: int, node_data: StoryNodeLLM, is_root: bool = False) -> StoryNode:
        node = StoryNode(
            story_id=story_id,
            content=node_data.content if hasattr(node_data, "content") else node_data["content"],
            is_root=is_root,
            is_ending=node_data.isEnding if hasattr(node_data, "isEnding") else node_data["isEnding"],
            is_winning_ending=node_data.isWinningEnding if hasattr(node_data, "isWinningEnding") else node_data["isWinningEnding"],
            options=[]
        )
        db.add(node)
        db.flush()
        
        if not node.is_ending and (hasattr(node_data, "options") and node_data.options):
            options_list = []
            for option_data in node_data.options:
                next_node = option_data.nextNode
                
                if isinstance(next_node, dict):
                    next_node = StoryNodeLLM.model_validate(next_node)
                
                child_node = cls._process_story_node(db, story_id, next_node, is_root=False)
                
                options_list.append({
                    "text": option_data.text,
                    "node_id": child_node.id,
                })
                
            node.options = options_list
            
        db.flush()
        return node