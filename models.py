from __future__ import annotations

from datetime import UTC, datetime

from sqlalchemy import DateTime, Integer, String
from sqlalchemy.orm import Mapped, mapped_column

from database import Base


class EmailRecord(Base):
    __tablename__ = 'emails'

    id: Mapped[int] = mapped_column(Integer,primary_key=True,index=True)
    sender: Mapped[str] = mapped_column(String,nullable=False)
    subject: Mapped[str] = mapped_column(String)
    body:Mapped[str] = mapped_column(String)
    category: Mapped[str] = mapped_column(String)
    priority: Mapped[int] = mapped_column(Integer)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=lambda: datetime.now(UTC)
    )