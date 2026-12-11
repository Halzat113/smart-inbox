const emailListEl = document.getElementById("email-list");
const emailDetailEl = document.getElementById("email-detail");
const statusEl = document.getElementById("status");
const failedPanelEl = document.getElementById("failed-panel");
const failedTitleEl = document.getElementById("failed-title");
const failedListEl = document.getElementById("failed-list");

const pullBtn = document.getElementById("pull-btn");
const refreshBtn = document.getElementById("refresh-btn");
const dismissFailedBtn = document.getElementById("dismiss-failed-btn");

const categorySelect = document.getElementById("category-select");
const prioritySelect = document.getElementById("priority-select");
const needsReplyCheckbox = document.getElementById("needs_reply");
const clearFiltersBtn = document.getElementById("clear-filters");

let currentEmails = [];
let selectedId = null;

function renderFailed(failedItems) {
  if (!failedItems || failedItems.length === 0) {
    failedPanelEl.classList.add("hidden");
    failedListEl.innerHTML = "";
    return;
  }

  failedTitleEl.textContent = `Failed Emails (${failedItems.length})`;
  failedListEl.innerHTML = "";

  failedItems.forEach((item) => {
    const li = document.createElement("li");
    const sourceBadge = document.createElement("span");
    sourceBadge.className = "failed-source";
    sourceBadge.textContent = `source_id: ${item.source_id || "unknown"}`;

    const msgText = document.createTextNode(` — ${item.error_message}`);
    li.appendChild(sourceBadge);
    li.appendChild(msgText);
    failedListEl.appendChild(li);
  });

  failedPanelEl.classList.remove("hidden");
}

async function pullBatch(payload=null) {
  statusEl.textContent = "Pulling emails...";
  pullBtn.disabled = true;
  try {
    const fetchOptions = {method: "POST"};
    if (payload!==null){
      fetchOptions.headers = {"Content-Type":"application/json"};
      fetchOptions.body = JSON.stringify(payload)
    }
    const res = await fetch("/api/pull",fetchOptions);
    if (!res.ok) throw new Error(`POST /api/pull failed (${res.status})`);
    const result = await res.json();

    renderFailed(result.failed);
    await loadMails();
    statusEl.textContent = `Pull complete — Newly saved: ${result.saved.length}, Failed: ${result.failed.length}`;
  } catch (err) {
    statusEl.textContent = err.message;
  } finally {
    pullBtn.disabled = false;
  }
}

function escapeHtml(value) {
  return String(value ?? "")
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#39;");
}

function renderList(emails) {
  if (!emails.length) {
    emailListEl.innerHTML = `<p class="muted">No emails yet. Click "Pull Dummy Emails".</p>`;
    return;
  }

  emailListEl.innerHTML = "";
  emails.forEach((email) => {
    const category = (email.category || "general").toLowerCase();
    const card = document.createElement("div");
    card.className = "email-card" + (email.id === selectedId ? " active" : "");
    card.innerHTML = `
      <div class="meta">
        <span class="cat-pill cat-${escapeHtml(category)}">${escapeHtml(category)}</span>
        <span class="priority-text">P${escapeHtml(email.priority_score)}</span>
        ${email.needs_reply ? `<span class="reply-text">&bull; Reply needed</span>` : ""}
      </div>
      <strong class="card-subject">${escapeHtml(email.subject)}</strong>
      <div class="card-sender">${escapeHtml(email.sender)}</div>
      <p class="card-summary">${escapeHtml(email.summary)}</p>
    `;
    card.addEventListener("click", () => {
      selectedId = email.id;
      renderList(currentEmails);
      renderDetail(email);
    });

    emailListEl.appendChild(card);
  });
}

function renderDetail(email) {
  const replyButtonLabel = email.needs_reply ? "Mark as Replied" : "Mark Needs Reply";

  emailDetailEl.innerHTML = `
    <div class="detail-header">
      <h2>${escapeHtml(email.subject)}</h2>
      <span class="source-pill">${escapeHtml(email.source_id)}</span>
    </div>
    <p class="detail-from">From: ${escapeHtml(email.sender)}</p>
    <div class="triage-box">
      <p><strong>Summary:</strong> ${escapeHtml(email.summary)}</p>
      <div class="triage-meta">
        Category: <strong>${escapeHtml(email.category)}</strong> &nbsp;|&nbsp;
        Priority: <strong>${escapeHtml(email.priority_score)}/5</strong> &nbsp;|&nbsp;
        Needs Reply: <strong>${email.needs_reply ? "Yes" : "No"}</strong>
      </div>
      <button id="toggle-reply-btn" type="button">${escapeHtml(replyButtonLabel)}</button>
    </div>
    <pre class="detail-body">${escapeHtml(email.body)}</pre>
  `;

  const toggleReplyBtn = document.getElementById("toggle-reply-btn");
  toggleReplyBtn.addEventListener("click", () => toggleNeedsReply(email));
}

async function toggleNeedsReply(email) {
  const toggleReplyBtn = document.getElementById("toggle-reply-btn");
  const nextNeedsReply = !email.needs_reply;

  if (toggleReplyBtn) {
    toggleReplyBtn.disabled = true;
  }
  statusEl.textContent = "Updating reply status...";

  try {
    const res = await fetch(`/api/mails/${encodeURIComponent(email.source_id)}`, {
      method: "PATCH",
      headers: {
        "Content-Type": "application/json",
      },
      body: JSON.stringify({ needs_reply: nextNeedsReply }),
    });

    if (!res.ok) {
      throw new Error(`PATCH /api/mails/${email.source_id} failed (${res.status})`);
    }

    const updated = await res.json();
    selectedId = updated.id;
    await loadMails();
    statusEl.textContent = `Updated reply status for ${updated.source_id}.`;
  } catch (err) {
    console.error("Failed to update needs_reply:", err);
    statusEl.textContent = err.message;
  } finally {
    const btnAfterRender = document.getElementById("toggle-reply-btn");
    if (btnAfterRender) {
      btnAfterRender.disabled = false;
    }
  }
}


pullBtn.addEventListener("click", () => pullBatch());

refreshBtn.addEventListener("click", () => {
  renderFailed([]);
  loadMails();
});

dismissFailedBtn.addEventListener("click", () => renderFailed([]));


function buildMailsUrl(){
  const params = new URLSearchParams();
  if (categorySelect.value){
    params.set("category",categorySelect.value);
  }

  if (prioritySelect.value){
    params.set("min_priority",prioritySelect.value);
  }

  if (needsReplyCheckbox.checked){
    params.set("needs_reply","true")
  }

  const queryString = params.toString();
  return queryString ? `/api/mails?${queryString}`:'/api/mails';
}

async function loadMails() {
  const url = buildMailsUrl();
  statusEl.textContent = "Loading inbox...";

  try {
    const response = await fetch(url);
    if (!response.ok) {
      throw new Error(`Request failed with status ${response.status}`);
    }

    currentEmails = await response.json();

    if (currentEmails.length > 0 && !currentEmails.some((e) => e.id === selectedId)) {
      selectedId = currentEmails[0].id;
    }

    renderList(currentEmails);

    const selectedEmail = currentEmails.find((e) => e.id === selectedId);
    if (selectedEmail) {
      renderDetail(selectedEmail);
    } else {
      emailDetailEl.innerHTML = `<p class="muted">Select an email to inspect its summary and body.</p>`;
    }

    statusEl.textContent = `Loaded ${currentEmails.length} email(s).`;
  } catch (error) {
    statusEl.textContent = error.message;
    console.error("Failed to load mails:", error);
  }
}

categorySelect.addEventListener("change", loadMails);
prioritySelect.addEventListener("change", loadMails);
needsReplyCheckbox.addEventListener("change", loadMails);

clearFiltersBtn.addEventListener("click", () => {
  categorySelect.value = "";
  prioritySelect.value = "";
  needsReplyCheckbox.checked = false;
  loadMails();
});

loadMails();

