const emailListEl = document.getElementById("email-list");
const emailDetailEl = document.getElementById("email-detail");
const statusEl = document.getElementById("status");
const failedPanelEl = document.getElementById("failed-panel");
const failedTitleEl = document.getElementById("failed-title");
const failedListEl = document.getElementById("failed-list");

const pullBtn = document.getElementById("pull-btn");
const pullInvalidBtn = document.getElementById("pull-invalid-btn");
const refreshBtn = document.getElementById("refresh-btn");
const dismissFailedBtn = document.getElementById("dismiss-failed-btn");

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

async function refreshInbox() {
  statusEl.textContent = "Loading inbox...";
  try {
    const res = await fetch("/api/mails");
    if (!res.ok) throw new Error(`GET /api/mails failed (${res.status})`);
    const emails = await res.json();
    renderList(emails);
    statusEl.textContent = `Loaded ${emails.length} email(s).`;
  } catch (err) {
    statusEl.textContent = err.message;
  }
}

async function pullBatch(payload=null) {
  statusEl.textContent = "Pulling emails...";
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
    await refreshInbox();
    statusEl.textContent = `Pull complete — Newly saved: ${result.saved.length}, Failed: ${result.failed.length}`;
  } catch (err) {
    statusEl.textContent = err.message;
  }
}

function renderList(emails) {
  if (!emails.length) {
    emailListEl.innerHTML = `<p class="muted">No emails yet. Click "Pull Dummy Emails".</p>`;
    return;
  }

  emailListEl.innerHTML = "";
  emails.forEach((email) => {
    const card = document.createElement("div");
    card.className = "email-card";
    card.innerHTML = `
      <div class="meta">
        <span>${email.category}</span>
        <span>P${email.priority_score}</span>
        ${email.needs_reply ? "<span>• Reply needed</span>" : ""}
      </div>
      <strong>${email.subject}</strong>
      <div class="muted">${email.sender}</div>
      <p>${email.summary}</p>
    `;
    card.addEventListener("click", () => renderDetail(email));
    emailListEl.appendChild(card);
  });
}

function renderDetail(email) {
  emailDetailEl.innerHTML = `
    <h2>${email.subject}</h2>
    <p class="muted">From: ${email.sender} | source_id: ${email.source_id}</p>
    <p><strong>Summary:</strong> ${email.summary}</p>
    <p><strong>Category:</strong> ${email.category} | <strong>Priority:</strong> ${email.priority_score}/5 | <strong>Needs Reply:</strong> ${email.needs_reply ? "Yes" : "No"}</p>
    <hr />
    <pre style="white-space: pre-wrap; font-family: inherit;">${email.body}</pre>
  `;
}

pullBtn.addEventListener("click", () => pullBatch());

pullInvalidBtn.addEventListener("click", () => {
  const invalidBatch = [
    {
      source_id: "bad-email-999",
      // Missing required fields (e.g., subject/body) to trigger ValidationError
    }
  ];
  pullBatch(invalidBatch);
});

refreshBtn.addEventListener("click", () => {
  renderFailed([]);
  refreshInbox();
});

dismissFailedBtn.addEventListener("click", () => renderFailed([]));

refreshInbox();