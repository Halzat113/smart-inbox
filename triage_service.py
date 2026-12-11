import os
import time

from dotenv import load_dotenv
from openai import OpenAI

from schemas import EmailCreate, TriageResult

load_dotenv()

SYSTEM_PROMPT = """You are an inbox triage assistant. Classify the email and return valid JSON matching the schema.

Rules:
- category (use ONLY one of these):
  - "urgent": time-sensitive request, same-day deadline, or blocking issue
  - "billing": invoices, receipts, payment confirmations, or subscription notices
  - "work": job, project, contract, client, or workplace tasks and discussions
  - "newsletter": marketing, digests, promotions, or bulk updates
  - "general": personal, casual, or miscellaneous messages that are not urgent/billing/work/newsletter
- priority_score (integer from 1 to 5, where 5 is highest):
  - 5: urgent / same-day deadline / critical issue
  - 3 or 4: normal work or action item
  - 1 or 2: FYI, newsletter, or low-stakes email
- needs_reply: true only if a person expects a direct response from you (never true for newsletters).
- summary: concise 1-sentence summary (4 to 100 characters)."""


client = OpenAI(
    base_url=os.environ["LLM_BASE_URL"],
    api_key=os.environ["LLM_API_KEY"],
    timeout=60.0,
)


def triageEmail(email:EmailCreate)->TriageResult:
    start = time.perf_counter()

    sender = email.sender or ''
    subject = email.subject or ''
    body = (email.body or '').strip()[:4000]


    completion = client.beta.chat.completions.parse(
        model=os.environ['LLM_MODEL'],
        temperature=0,
        messages=[
        {
            'role':'system',
            "content": SYSTEM_PROMPT,
        },
        {
            "role": "user",
            "content": f"From: {sender}\nSubject: {subject}\n\n{body}",
        }
    ],
        response_format=TriageResult,
    )

    result: TriageResult = completion.choices[0].message.parsed
    if result is None:
        raise ValueError("Model returned empty structured output for triage.")
    
    print(f"Elapsed: {time.perf_counter() - start:.2f}s")
    return result



