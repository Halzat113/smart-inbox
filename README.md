# Smart Inbox API (`v0` Prototype)

A lean, local-first email ingestion and triage API built with **FastAPI**, **SQLAlchemy**, and **SQLite**. Smart Inbox ingests raw email payloads, enforces deterministic deduplication, categorizes and prioritizes messages, and serves structured triage results for an upcoming frontend client.

## Current Status (`v0`)
* **Backend ingestion (`POST /api/pull`):** Accepts an optional list of email payloads and falls back to backend `DUMMY_EMAILS` when no request body is sent. Validates items with Pydantic, deduplicates by `source_id`, runs `mock_triage`, persists valid records to SQLite, and returns structured `saved` and `failed` results.
* **Inbox retrieval (`GET /api/mails`):** Returns stored emails from SQLite for rendering in the UI or inspecting via API/Swagger.
* **Simple frontend prototype:** Uses a Jinja2 HTML template (`index.html`), static assets (`static/app.js` and CSS), and `fetch()` calls to trigger pulls, refresh the inbox, inspect email details, and display failed validation items.

---

## Key Features (`v0`)

- **Batch Email Ingestion (`POST /api/mails/pull`):** Validates incoming email payloads per item, isolates malformed records into a `failed` list without dropping valid items, and persists valid messages.
- **Deterministic Deduplication:** Uses explicit `source_id` values or generates a SHA-256 fallback hash (`hash-<digest>`) from normalized `sender`, `subject`, and `body` fields to prevent duplicate records.
- **Automated Triage & Summarization:** Classifies emails into categories (`urgent`, `billing`, `work`, `general`, `newsletter`), assigns a priority score (`1–5`), flags `needs_reply`, and stores concise summaries directly on the email record.
- **Inbox Retrieval & Basic UI (`GET /api/mails`):** Serves stored emails paired with structured `TriageResult` metadata to both the API and the `v0` browser client.

---

## Tech Stack

- **Framework:** FastAPI
- **ORM & Database:** SQLAlchemy 2.x + SQLite (`smart_inbox.db`)
- **Validation & Serialization:** Pydantic v2
**Frontend Prototype:** Jinja2 templates (`index.html`), vanilla JavaScript (`app.js`), and CSS
- **Server:** Uvicorn

---

## Project Structure

```text
smart-inbox/
├── app.py            # FastAPI application, UI route, and API endpoints (/api/mails, /api/pull)
├── models.py          # SQLAlchemy ORM models (EmailRecord)
├── schemas.py         # Pydantic v2 request/response and triage validation schemas
├── db.py              # SQLite engine, session factory, and dependency injection
├── seed.py            # Python script to generate and insert dummy emails for local testing
├── dummy.emails.py    # List of dictionaries that pulls as email payload for local testing(not in the database until it is pulled)
├── templates/
│   └── index.html     # Basic Jinja2 HTML layout for the v0 inbox UI
├── static/
│   └── app.js         # Lightweight fetch() client and DOM rendering helpers
└── smart_inbox.db     # Local SQLite database (auto-created on first run)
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
- **Web UI(`v0`Prototypr):** [http://127.0.0.1:8000](http://127.0.0.1:8000/)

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

- [x] `v0`: FastAPI + SQLite backend prototype with batch pull, deduplication, and mock triage, and a basic web UI
- [ ] `v0.5`: Frontend web interface for viewing, filtering, and managing triaged emails
- [ ] `v1.0`: Live email provider integration (IMAP / Gmail API) and LLM-powered triage


## Author & Credits
- Author: Halzat Halik
- Acknowledgments: Frontend prototype structure and JavaScript snippets `static/app.js` were created with assistance from AI Gemini (Google AI), allowing development to stay focused on the Python backend.


### What Changed
* **Updated stack & structure:** Added `jinja2` to `pip install`, included `templates/` and `static/` in the project tree, and added the `[http://127.0.0.1:8000/](http://127.0.0.1:8000/)` link alongside Swagger `/docs`.
* **Updated Roadmap & Credits:** Marked `v0` (including the basic web UI) complete and added an **Author & Credits** section crediting **AI Gemini** for the frontend and JavaScript (`static/app.js`) snippets.
* **Updated UI(Polishing) & API endpoint** added color css features on front-end. GET `/api/mails` now has query param options to filter based on categoty,priority,needs_reply. **NOTE**: filtering/managing is now only available on the API back-end.
