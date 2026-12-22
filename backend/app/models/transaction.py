
from sqlalchemy import Column, Integer, ForeignKey, JSON
from app.database import Base


class Transaction(Base):
    __tablename__ = "transactions"

    id = Column(Integer, primary_key=True, index=True)
    customer_id = Column(Integer, ForeignKey("customers.id"), nullable=False)
    items = Column(JSON, nullable=False)
    total = Column(Integer, nullable=False)
