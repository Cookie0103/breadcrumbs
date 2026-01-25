from sqlalchemy import create_engine # 连接数据库
from sqlalchemy.orm import sessionmaker # 生成“操作数据库的会话”
from sqlalchemy.ext.declarative import declarative_base # 所有 ORM 模型的父类

from core.config import settings

engine = create_engine(
    settings.DATABASE_URL
)

SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

Base = declarative_base()

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally: 
        db.close()

def create_tables():
    Base.metadata.create_all(bind=engine)