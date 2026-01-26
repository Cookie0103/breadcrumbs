from sqlalchemy import Column, Integer, String, DateTime, Boolean, ForeignKey, JSON # 定义sql表字段名
from sqlalchemy.sql import func  # 定义SQL函数
from sqlalchemy.orm import relationship  # 定义关联表

from db.database import Base

class Story(Base):
    # 故事基本信息表
    __tablename__ = "stories"

    id = Column(Integer, primary_key=True, index=True)
    title = Column(String, index=True)
    session_id = Column(String, index=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    # back_populates: 当你在 Python 里改一个对象时，另一个对象能立刻同步
    nodes = relationship("StoryNode", back_populates="story")

class StoryNode(Base):
    # 故事节点表，存储每个分支节点
    __tablename__ = "story_nodes"

    id = Column(Integer, primary_key=True, index=True)
    story_id = Column(Integer, ForeignKey("stories.id"), index=True)
    content = Column(String)
    is_root = Column(Boolean, default=False)
    is_ending = Column(Boolean, default=False)
    is_winning_ending = Column(Boolean, default=False)
    options = Column(JSON, default=list)

    story = relationship("Story", back_populates="nodes")