from schemas import *
from schemas import EmailCreate, TriageResult
from pydantic import ValidationError
from datetime import UTC

def mock_triage(email:EmailCreate)->TriageResult:
    lower_text = (f'{email.subject} {email.body}').lower()
    cleaned_body = email.body.strip()

    caterogy = 'general'
    priority_score = 2
    summery = cleaned_body[:100] if len(cleaned_body) >= 4 else f"Here is your summary: {cleaned_body}"
    needs_reply=False

    if 'urgent' in email.subject.lower() or 'important' in email.subject.lower():
        caterogy = 'urgent'
        priority_score = 5
        summery = f'Urgent: \"{email.subject}\"'
        needs_reply = True
    elif 'newsletter' in lower_text or 'unsubscribe' in lower_text:        
        caterogy = 'newsletter'
        priority_score=1
        summery = f'Newsletter: {email.subject}'
    elif 'work' in lower_text or 'task' in lower_text:
        caterogy = 'work'
        priority_score=3
        summery = f'Needs attention: {email.subject}'
        needs_reply = True
    elif 'billing' in lower_text:
        caterogy = 'billing'
        priority_score = 4
        summery = f'Billing info: {email.subject}'
        needs_reply = False

    return TriageResult(category=caterogy,
                        summary= summery,
                        priority_score=priority_score,
                        needs_reply=needs_reply
                        )



#     MOCK_EMAILS: list[dict] = [
#     {
#         "sender": "ceo@company.com",
#         "subject": "URGENT: Production server down",
#         "body": "The main checkout service is returning 500 errors. Please investigate immediately.",
#     },
#     {
#         "sender": "billing@cloudhost.io",
#         "subject": "Invoice #4821 ready",
#         "body": "Your monthly billing statement for $149.00 is ready. Auto-pay runs on Friday.",
#     },
#     {
#         "sender": "alex.chen@company.com",
#         "subject": "Sprint task update",
#         "body": "Can you review the pull request for the FastAPI work item before standup?",
#     },
#     {
#         "sender": "news@pythonweekly.com",
#         "subject": "Python Weekly Issue #640",
#         "body": "Top articles on Pydantic v2 and SQLAlchemy. Click here to unsubscribe anytime.",
#     },
#     {
#         "sender": "friend@example.com",
#         "subject": "Weekend coffee?",
#         "body": "Hey, let me know if you want to grab coffee on Saturday morning.",
#     },
#     {
#         "sender": "support@service.com",
#         "subject": "",
#         "body": "ok",  # Tests short/empty subject & body summary fallback
#     },
#     {
#         "sender": "   ",  # Invalid: blank sender -> goes to PullBatchResponse.failed
#         "subject": "Missing sender test",
#         "body": "This entry should fail EmailCreate validation.",
#     },
#     {
#         "sender": "not-an-email",  # Invalid: missing '@' -> goes to PullBatchResponse.failed
#         "subject": "Malformed sender test",
#         "body": "This entry should also fail EmailCreate validation.",
#     },
# ]