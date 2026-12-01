from __future__ import annotations

from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator


class EmailBase(BaseModel):
    sender: str
    subject: str | None=''
    body:str | None=''


    @field_validator('sender')
    @classmethod
    def sender_validation(cls,sender:str)->str:
        if sender is None or sender.strip()=='':
            raise ValueError('Sender cannot be blank')
        if '@' not in sender.strip().lower():
            raise ValueError('Sender must contain \'@\'')
        return sender.strip().lower()

    @field_validator('subject')
    @classmethod
    def subject_cleanup(cls,subject:str|None)->str:
        if subject is None:
            return ''
        return subject.strip()

class EmailCreate(EmailBase):
    pass

class EmailResponse(EmailBase):
    model_config = ConfigDict(from_attributes=True)

    id:int
    created_at: datetime
    triage: TriageResult

class TriageResult(BaseModel):
    category:Literal['urgent','billing','work','general','newsletter']
#    email_id : int =Field(description='temporarly removed for prototype before v1')
    summary: str = Field(min_length=4,max_length=100)
    priority_score:int = Field(ge=1,le=5,description='1 (lowerst) to 5 (highest)')
    needs_reply: bool = False

    @model_validator(mode='after')
    def disable_reply_for_newsletters(self)->TriageResult:
        if self.category=='newsletter':
            self.needs_reply=False
        return self

class FailedEmail(BaseModel):
    error_message: str=Field(description='Validation or processing error message')

class PullBatchResponse(BaseModel):
    saved: list[EmailResponse]=[]
    failed: list[FailedEmail]=[]
    