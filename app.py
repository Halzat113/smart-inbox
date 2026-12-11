import logging
import os
from typing import Annotated, Any

from fastapi import Body, Depends, FastAPI, HTTPException, Query, Request, status
from fastapi.staticfiles import StaticFiles
from fastapi.templating import Jinja2Templates
from pydantic import ValidationError
from sqlalchemy import select
from sqlalchemy.orm import Session

from database import Base, engine, get_db
from dummy_emails import DUMMY_EMAILS
from mock import mock_triage
from models import EmailRecord
from schemas import (
    EmailCreate,
    EmailResponse,
    EmailUpdate,
    FailedEmail,
    PullBatchResponse,
    TriageResult,
)
from triage_service import triageEmail

Base.metadata.create_all(bind=engine)

app = FastAPI()

app.mount('/static',StaticFiles(directory='static'),name='static')
templates = Jinja2Templates(directory='templates')

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
)
logger = logging.getLogger("smart_inbox")

@app.get('/',include_in_schema=False)
def home(request:Request):
    return templates.TemplateResponse(request,'index.html',{'request':request})



@app.get('/api/mails',response_model=list[EmailResponse])
def get_mails(db:Annotated[Session,Depends(get_db)],
              category:str|None=Query(default=None),
              needs_reply:bool|None=Query(default=None),
              min_priority:int|None=Query(default=None,ge=1,le=5),
             ):
    stmt = select(EmailRecord)
    if category:
        stmt=stmt.where(EmailRecord.category==category.lower())
    if needs_reply is not None:
        stmt=stmt.where(EmailRecord.needs_reply==needs_reply)
    if min_priority is not None:
        stmt=stmt.where(EmailRecord.priority_score>=min_priority)   

    stmt=stmt.order_by(EmailRecord.id.desc())
    result = db.execute(stmt)
    emails = result.scalars().all()
    return emails




@app.post('/api/pull',
          response_model=PullBatchResponse,
          status_code=status.HTTP_201_CREATED,)
def pull_emails(db:Annotated[Session,Depends(get_db)],email_ins:list[dict[str,Any]]|None = Body(default=None)):
    items_to_process =email_ins if email_ins is not None else DUMMY_EMAILS
    saved_records:list[EmailRecord] = []
    failed_lst:list[FailedEmail] = []
    for email_in in items_to_process:
        try:
            email_create = EmailCreate(**email_in)
            existing_email = db.scalar(select(EmailRecord).where(EmailRecord.source_id==email_create.source_id))
            if existing_email:
                continue
            triage:TriageResult =run_triage(email_create)
            saved_email = EmailRecord(**email_create.model_dump(),**triage.model_dump()) 
            saved_records.append(saved_email)
        except ValidationError as e:
            error_msg = "; ".join(f"{err['loc'][0]}: {err['msg']}" if err["loc"] else err["msg"]for err in e.errors())
            failed_response = FailedEmail(error_message=error_msg,source_id=email_in.get("source_id") or "unknown")
            failed_lst.append(failed_response)
        except Exception as e:
                failed_response = FailedEmail(error_message=str(e),source_id=email_in.get("source_id") or "unknown")
                failed_lst.append(failed_response)

    if saved_records:
        db.add_all(saved_records)
        db.commit()
        for each in saved_records:
            db.refresh(each)

    saved_lst:list[EmailResponse] = [EmailResponse.model_validate(record) for record in saved_records]
    
    logger.info(
    "Pull complete: saved=%d, failed=%d",
    len(saved_lst),
    len(failed_lst),
)

    return PullBatchResponse(saved=saved_lst,failed=failed_lst)


@app.patch('/api/mails/{source_id}',response_model=EmailResponse)
def update_email_partial(source_id:str,post_data:EmailUpdate,db:Annotated[Session,Depends(get_db),]):
    result = db.execute(select(EmailRecord).where(EmailRecord.source_id==source_id))
    email = result.scalars().first()

    if not email:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f'Email not found with source_id:{source_id}'
        )
    update_data = post_data.model_dump(exclude_unset=True)

    for field,value in update_data.items():
        setattr(email,field,value)

    db.commit()
    db.refresh(email)
    return email    


def run_triage(email:EmailCreate)->TriageResult:
    if os.getenv("TRIAGE_MODE", "ai")=='mock':
        return mock_triage(email)

    try:
        return triageEmail(email)
    except Exception as e:
        logger.warning("AI triage failed for source_id=%s (%s); using mock fallback.", email.source_id, e)
        return mock_triage(email) #fallback if ollama sewrvice is down
