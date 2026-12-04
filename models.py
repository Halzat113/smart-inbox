from __future__ import annotations

from datetime import UTC, datetime

from sqlalchemy import DateTime, Integer, String
from sqlalchemy.orm import Mapped, mapped_column

from database import Base

from sqlalchemy import Boolean


class EmailRecord(Base):
    __tablename__ = 'emails'

    id: Mapped[int] = mapped_column(Integer,primary_key=True,index=True)
    source_id:Mapped[str] = mapped_column(String,unique=True,index=True,nullable=False)
    sender: Mapped[str] = mapped_column(String,nullable=False)
    subject: Mapped[str] = mapped_column(String)
    body:Mapped[str] = mapped_column(String)
    category: Mapped[str] = mapped_column(String)
    priority_score: Mapped[int] = mapped_column(Integer)
    summary: Mapped[str] = mapped_column(String,nullable=False)
    needs_reply:Mapped[bool] = mapped_column(Boolean)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=lambda: datetime.now(UTC)
    )