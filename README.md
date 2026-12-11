# Smart Inbox API (`v0.5`)

A lean, local-first email ingestion and triage API built with **FastAPI**, **SQLAlchemy**, and **SQLite**. Smart Inbox ingests raw email payloads, enforces deterministic deduplication, categorizes and prioritizes messages, and serves structured triage results for an upcoming frontend client.

## Current Status 
## Current Status
- **Batch ingestion (`POST /api/pull`):** Accepts an optional list of email objects or falls back to `DUMMY_EMAILS` when no body is provided. Validates items with Pydantic, skips existing `source_id` entries, runs local LLM triage with `mock_triage` fallback, commits valid records to SQLite, and returns `saved` and `failed` lists.
- **Inbox retrieval (`GET /api/mails`):** Returns stored emails from SQLite with optional filtering by `category`, `min_priority`, and `needs_reply`.
- **Reply status updates (`PATCH /api/mails/{source_id}`):** Persists partial updates (such as toggling `needs_reply`) directly in SQLite.
- **Web UI (`/`):** Two-pane interface (`templates/index.html`, `static/app.js`, `static/style.css`) for pulling batches, filtering messages, inspecting email details, toggling reply status, and viewing failed items.
---

## Key Features 

- **Per-Item Validation & Error Isolation:** Malformed email items are recorded in `failed` with error details while valid emails in the same batch still save.
- **Idempotent Ingestion:** Skips emails whose `source_id` already exists in the database.
- **Structured Triage:** Categorizes emails (`urgent`, `billing`, `work`, `general`, `newsletter`), assigns a priority score (`1`–`5`), sets `needs_reply`, and generates a short summary.
- **Inbox Filtering & Detail View:** Filter by category, minimum priority, and `needs_reply`, and inspect full email bodies or mark messages as replied/needs reply.

---

---

## Tech Stack

- **Backend & API:** FastAPI, Uvicorn
- **Database & ORM:** SQLite, SQLAlchemy
- **Validation:** Pydantic v2
- **Local LLM / Triage:** Ollama (`llama3.1:8b`) with `mock_triage` fallback (`TRIAGE_MODE`)
- **Frontend:** Jinja2 (`index.html`), vanilla JavaScript (`app.js`), CSS (`style.css`)

---

## Project Structure

```text
smart-inbox/
├── app.py            # FastAPI application, UI route, and API endpoints (/api/mails, /api/pull)
├── models.py          # SQLAlchemy ORM models (EmailRecord)
├── schemas.py         # Pydantic v2 request/response and triage validation schemas
├── db.py              # SQLite engine, session factory, and dependency injection
├── seed.py            # Python script to generate and insert dummy emails for local testing
├── triage_service.py  # Local LLM triage logic
├── mock.py            # Mock triage service /Fallback
├── dummy.emails.py    # List of dictionaries that pulls as email payload for local testing(not in the database until it is pulled)
├── templates/
│   └── index.html     # Basic Jinja2 HTML layout for the v0 inbox UI
├── static/
│   └── app.js         # Lightweight fetch() client and DOM rendering helpers
│   └──style.css       # UI styling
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
pip install fastapi uvicorn sqlalchemy pydantic jinja2
```
(Install your Ollama / OpenAI client package as configured in `triage_service.py`.)

### 3. Start Ollama & Run the App
Make sure Ollama is running locally with llama3.1:8b available (or set TRIAGE_MODE=mock if testing without Ollama), then start the server:

```bash
uvicorn main:app --reload
```

Once running, open the interactive Swagger UI in your browser:
- **Web UI(`v0.5`Prototypr):** [http://127.0.0.1:8000](http://127.0.0.1:8000/)

- **Swagger Docs:** [http://127.0.0.1:8000/docs](http://127.0.0.1:8000/docs)

---

## API Endpoints

### `GET /api/mails`
Fetches stored emails along with their persisted triage classification and summary. Supports optional query parameters:
- `category`: Filter by category (`urgent`, `billing`, `work`, `general`, `newsletter`).
- `min_priority`: Filter by minimum priority score (`1`–`5`).
- `needs_reply`: Filter by boolean reply flag (`true` or `false`).
Example Query:`GET /api/mails?category=urgent&min_priority=4&needs_reply=true`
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
- [x] Query-parameter filtering on GET /api/mails connected to the frontend filter bar and app.js
- [x] `v0.5`: Persistent triage/management actions (e.g., updating needs_reply or priority in SQLite) and further UI polish.
- [ ] pywebview desktop window wrapper
- [ ] `v1.0`: Live email provider integration (IMAP / Gmail API) and LLM-powered triage


## Author & Credits
- Author: Halzat Halik
- Acknowledgments: Frontend prototype structure and JavaScript snippets `static/app.js` were created with assistance from AI Gemini (Google AI), allowing development to stay focused on the Python backend.
