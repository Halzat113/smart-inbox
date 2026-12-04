# Smart Inbox API (`v0` Prototype)

A lean, local-first email ingestion and triage API built with **FastAPI**, **SQLAlchemy**, and **SQLite**. Smart Inbox ingests raw email payloads, enforces deterministic deduplication, categorizes and prioritizes messages, and serves structured triage results for an upcoming frontend client.

> **Project Status (`v0`):** Backend API prototype complete for local testing. Currently backed by SQLite with Python-generated dummy email data. **Frontend UI is currently in development.**

---

## Key Features (`v0`)

- **Batch Email Ingestion (`POST /api/mails/pull`):** Validates incoming email payloads per item, isolates malformed records into a `failed` list without dropping valid items, and persists valid messages.
- **Deterministic Deduplication:** Uses explicit `source_id` values or generates a SHA-256 fallback hash (`hash-<digest>`) from normalized `sender`, `subject`, and `body` fields to prevent duplicate records.
- **Automated Triage & Summarization:** Classifies emails into categories (`urgent`, `billing`, `work`, `general`, `newsletter`), assigns a priority score (`1–5`), flags `needs_reply`, and stores concise summaries directly on the email record.
- **Inbox Retrieval (`GET /api/mails`):** Returns stored emails paired with structured `TriageResult` metadata ready for UI rendering.

---

## Tech Stack

- **Framework:** FastAPI
- **ORM & Database:** SQLAlchemy 2.x + SQLite (`smart_inbox.db`)
- **Validation & Serialization:** Pydantic v2
- **Server:** Uvicorn

---

## Project Structure

```text
smart-inbox/
├── main.py          # FastAPI application and route handlers (/api/mails, /api/mails/pull)
├── models.py        # SQLAlchemy ORM models (EmailRecord)
├── schemas.py       # Pydantic v2 request/response and triage validation schemas
├── db.py            # SQLite engine, session factory, and dependency injection
├── seed.py          # Python script to generate and insert dummy emails for local testing
└── smart_inbox.db   # Local SQLite database (auto-created on first run)
```

---

## Getting Started (Local Run)

### 1. Clone the Repository & Create a Virtual Environment

```bash
git clone https://github.com/<your-username>/smart-inbox.git
cd smart-inbox

python -m venv .venv
```

Activate the virtual environment:

- **Windows (PowerShell):**
  ```powershell
  .venv\Scripts\Activate.ps1
  ```
- **macOS / Linux:**
  ```bash
  source .venv/bin/activate
  ```

### 2. Install Dependencies

```bash
pip install fastapi uvicorn sqlalchemy pydantic
```

### 3. Seed Dummy Emails (Optional)

Run the Python seed script to populate your local SQLite database with sample dummy emails:

```bash
python seed.py
```

### 4. Start the API Server

```bash
uvicorn main:app --reload
```

Once running, open the interactive Swagger UI in your browser:

- **Swagger Docs:** [http://127.0.0.1:8000/docs](http://127.0.0.1:8000/docs)

---

## API Endpoints

### `GET /api/mails`
Fetches all stored emails along with their persisted triage classification and summary.

### `POST /api/mails/pull`
Accepts a JSON array of email objects, validates and deduplicates each entry, runs triage, and returns a `PullBatchResponse` containing `saved` and `failed` items.

**Example Request Body:**
```json
[
  {
    "sender": "billing@cloudhost.io",
    "subject": "Invoice #4092 Due Soon",
    "body": "Your monthly infrastructure invoice is ready for review."
  },
  {
    "sender": "alerts@prod-monitor.io",
    "subject": "URGENT: API 500 error spike in production",
    "body": "Error rate exceeded threshold on the checkout service."
  }
]
```

---

## Roadmap

- [x] `v0`: FastAPI + SQLite backend prototype with batch pull, deduplication, and mock triage
- [ ] `v0.5`: Frontend web interface for viewing, filtering, and managing triaged emails
- [ ] `v1.0`: Live email provider integration (IMAP / Gmail API) and LLM-powered triage


## Author
Halzat Halik
