from fastapi import FastAPI,Depends,status,Request,Body,Query
from fastapi.responses import HTMLResponse
from fastapi.staticfiles import StaticFiles
from fastapi.templating import Jinja2Templates
from database import engine,Base,get_db
from models import EmailRecord
from schemas import EmailResponse,TriageResult,PullBatchResponse,EmailCreate,FailedEmail
from mock import mock_triage
from dummy_emails import DUMMY_EMAILS
from typing import Annotated, Any
from sqlalchemy import select
from sqlalchemy.orm import Session
from pydantic import ValidationError

Base.metadata.create_all(bind=engine)

app = FastAPI()

app.mount('/static',StaticFiles(directory='static'),name='static')
templates = Jinja2Templates(directory='templates')

@app.get('/',response_class=HTMLResponse)
def home(request:Request):
    return templates.TemplateResponse(request,'index.html',{'request':request})



@app.get('/api/mails',response_model=list[EmailResponse])
def get_mails(db:Annotated[Session,Depends(get_db)],
              category:str|None=Query(default=None),
              needs_reply:bool|None=Query(default=None),
              min_poriority:int|None=Query(default=None,ge=1,le=5),
             ):
    stmt = select(EmailRecord)
    if category:
        stmt=stmt.where(EmailRecord.category==category.lower())
    if needs_reply is not None:
        stmt=stmt.where(EmailRecord.needs_reply==needs_reply)
    if min_poriority is not None:
        stmt=stmt.where(EmailRecord.priority_score>=min_poriority)   

    stmt.order_by(EmailRecord.id.desc())
    result = db.execute(stmt)
    emails = result.scalars().all()
    return emails




@app.post('/api/pull',
          response_model=PullBatchResponse,
          status_code=status.HTTP_201_CREATED,)
def pull_emails(db:Annotated[Session,Depends(get_db)],email_ins:list[dict[str,Any]]|None = Body(default=None)):
    items_to_process =email_ins if email_ins is not None else DUMMY_EMAILS
    saved_lst:list[EmailResponse] = []
    failed_lst:list[FailedEmail] = []
    for email_in in items_to_process:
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