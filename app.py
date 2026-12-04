from fastapi import FastAPI,Depends,status,HTTPException
from database import engine,Base,get_db
from models import EmailRecord
from schemas import EmailResponse,TriageResult,PullBatchResponse,EmailCreate,FailedEmail
from mock import mock_triage
from typing import Annotated, Any
from sqlalchemy import select
from sqlalchemy.orm import Session
from pydantic import ValidationError

Base.metadata.create_all(bind=engine)

app = FastAPI()

@app.get('/api/mails',response_model=list[EmailResponse])
def get_mails(db:Annotated[Session,Depends(get_db)]):
    result = db.execute(select(EmailRecord))
    emials = result.scalars().all()
    return emials


@app.post('/api/pull',
          response_model=PullBatchResponse,
          status_code=status.HTTP_201_CREATED,)
def pull_emails(email_ins:list[dict[str,Any]],db:Annotated[Session,Depends(get_db)]):
    saved_lst:list[EmailResponse] = []
    failed_lst:list[FailedEmail] = []
    for email_in in email_ins:
        try:
            email_create = EmailCreate(**email_in)
            existing_email = db.scalar(select(EmailRecord).where(EmailRecord.source_id==email_create.source_id))
            if existing_email:
                continue
            triage:TriageResult = mock_triage(email_create)
            saved_email = EmailRecord(**email_create.model_dump(),**triage.model_dump()) 
            db.add(saved_email)
            db.commit()
            db.refresh(saved_email)

            saved_lst.append(EmailResponse.model_validate(saved_email))
        except ValidationError as e:
            error_msg = "; ".join(f"{err['loc'][0]}: {err['msg']}" if err["loc"] else err["msg"]for err in e.errors())
            failed_response = FailedEmail(error_message=error_msg,source_id=email_in.get("source_id") or "unknown")
            failed_lst.append(failed_response)


    return PullBatchResponse(saved=saved_lst,failed=failed_lst)