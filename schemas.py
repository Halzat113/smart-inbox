from __future__ import annotations

import hashlib
from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator


class EmailBase(BaseModel):
    sender: str
    subject: str | None=''
    body:str | None=''
    source_id: str|None=None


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

    #Populates auto source_id if none
    @model_validator(mode='after')                      
    def create_source_id(self)->EmailCreate:
         self.source_id = resolve_source_id(
              source_id = self.source_id,
              sender= self.sender,
              subject=self.subject,
              body=self.body
         )
         return self
         

      

class EmailResponse(EmailBase):
    model_config = ConfigDict(from_attributes=True)

    id:int
    created_at: datetime
    category: Literal["urgent", "billing", "work", "general", "newsletter"] | None = None
    summary: str | None = None
    priority_score: int | None = None
    needs_reply: bool = False



class TriageResult(BaseModel):
    category:Literal['urgent','billing','work','general','newsletter']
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
    source_id: str

class PullBatchResponse(BaseModel):
    saved: list[EmailResponse]=[]
    failed: list[FailedEmail]=[]

class EmailUpdate(BaseModel):
    priority_score: int | None = Field(default=None, ge=1, le=5)
    needs_reply: bool | None = None 

def generate_fallback_source_id(sender: str, subject: str, body: str) -> str:
        payload = "|".join([
        sender.strip().lower(),
        subject.strip(),
        body.strip(),
    ])
        digest = hashlib.sha256(payload.encode("utf-8")).hexdigest()
        return f"hash-{digest}"


def resolve_source_id(source_id: str | None, sender: str, subject: str, body: str) -> str:
        if source_id and source_id.strip():
            return source_id.strip()
        return generate_fallback_source_id(sender, subject, body)      