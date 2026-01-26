from sqlalchemy import Column, Integer, String, DateTime
from sqlalchemy.sql import func  # 定义SQL函数

from db.database import Base

class StoryJob(Base):
    # 存储故事生成任务的状态
    __tablename__ = "story_jobs"

    id = Column(Integer, primary_key=True, index=True)
    job_id = Column(Integer, index=True, unique=True)
    session_id = Column(String, index=True)
    theme = Column(String)
    status = Column(String)
    story_id = Column(Integer, nullable=True) # 可以是Null
    error = Column(String, nullable=True)
    # 由数据库生成当前时间，告诉SQLAlchemy这是带时区的时间戳
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    completed_at = Column(DateTime(timezone=True), nullable=True)