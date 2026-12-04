from sqlalchemy import select
from database import SessionLocal,engine,Base
from models import EmailRecord

def seed_data():
    Base.metadata.create_all(bind=engine)

    with SessionLocal() as db:
            

        #Defining initial record
        dummy=EmailRecord(
        sender= "alex.chen@company.com",
        subject= "Sprint task update",
        body= "Can you review the pull request for the FastAPI work item before standup?",
        source_id = 'email_3',
        category= 'work',
        priority=3
    )
    result = db.execute(select(EmailRecord).where(EmailRecord.source_id==dummy.source_id))
    email = result.scalars().first()
    if email:
        print('Database already seeded. Skipping....')
        return

    db.add(dummy)
    db.commit()
    print('database seeded')

if __name__=='__main__':
    seed_data()