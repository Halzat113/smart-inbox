[1mdiff --git a/static/app.js b/static/app.js[m
[1mindex 28aab8c..feb8ab2 100644[m
[1m--- a/static/app.js[m
[1m+++ b/static/app.js[m
[36m@@ -10,6 +10,9 @@[m [mconst pullInvalidBtn = document.getElementById("pull-invalid-btn");[m
 const refreshBtn = document.getElementById("refresh-btn");[m
 const dismissFailedBtn = document.getElementById("dismiss-failed-btn");[m
 [m
[32m+[m[32mlet currentEmails = [];[m
[32m+[m[32mlet selectedId = null;[m
[32m+[m
 function renderFailed(failedItems) {[m
   if (!failedItems || failedItems.length === 0) {[m
     failedPanelEl.classList.add("hidden");[m
[36m@@ -35,14 +38,38 @@[m [mfunction renderFailed(failedItems) {[m
   failedPanelEl.classList.remove("hidden");[m
 }[m
 [m
[32m+[m[32m// async function refreshInbox() {[m
[32m+[m[32m//   statusEl.textContent = "Loading inbox...";[m
[32m+[m[32m//   try {[m
[32m+[m[32m//     const res = await fetch("/api/mails");[m
[32m+[m[32m//     if (!res.ok) throw new Error(`GET /api/mails failed (${res.status})`);[m
[32m+[m[32m//     const emails = await res.json();[m
[32m+[m[32m//     renderList(emails);[m
[32m+[m[32m//     statusEl.textContent = `Loaded ${emails.length} email(s).`;[m
[32m+[m[32m//   } catch (err) {[m
[32m+[m[32m//     statusEl.textContent = err.message;[m
[32m+[m[32m//   }[m
[32m+[m[32m// }[m
 async function refreshInbox() {[m
   statusEl.textContent = "Loading inbox...";[m
   try {[m
     const res = await fetch("/api/mails");[m
     if (!res.ok) throw new Error(`GET /api/mails failed (${res.status})`);[m
[31m-    const emails = await res.json();[m
[31m-    renderList(emails);[m
[31m-    statusEl.textContent = `Loaded ${emails.length} email(s).`;[m
[32m+[m[32m    currentEmails = await res.json();[m
[32m+[m
[32m+[m[32m    if (currentEmails.length > 0 && !currentEmails.some((e) => e.id === selectedId)) {[m
[32m+[m[32m      selectedId = currentEmails[0].id;[m
[32m+[m[32m    }[m
[32m+[m
[32m+[m[32m    renderList(currentEmails);[m
[32m+[m[32m    const selectedEmail = currentEmails.find((e) => e.id === selectedId);[m
[32m+[m[32m    if (selectedEmail) {[m
[32m+[m[32m      renderDetail(selectedEmail);[m
[32m+[m[32m    } else {[m
[32m+[m[32m      emailDetailEl.innerHTML = `<p class="muted">Select an email to inspect its summary and body.</p>`;[m
[32m+[m[32m    }[m
[32m+[m
[32m+[m[32m    statusEl.textContent = `Loaded ${currentEmails.length} email(s).`;[m
   } catch (err) {[m
     statusEl.textContent = err.message;[m
   }[m
[36m@@ -50,6 +77,7 @@[m [masync function refreshInbox() {[m
 [m
 async function pullBatch(payload=null) {[m
   statusEl.textContent = "Pulling emails...";[m
[32m+[m[32m  pullBtn.disabled = true;[m
   try {[m
     const fetchOptions = {method: "POST"};[m
     if (payload!==null){[m
[36m@@ -65,6 +93,8 @@[m [masync function pullBatch(payload=null) {[m
     statusEl.textContent = `Pull complete — Newly saved: ${result.saved.length}, Failed: ${result.failed.length}`;[m
   } catch (err) {[m
     statusEl.textContent = err.message;[m
[32m+[m[32m  } finally {[m
[32m+[m[32m    pullBtn.disabled = false;[m
   }[m
 }[m
 [m
[36m@@ -76,31 +106,45 @@[m [mfunction renderList(emails) {[m
 [m
   emailListEl.innerHTML = "";[m
   emails.forEach((email) => {[m
[32m+[m[32m    const category = (email.category || "general").toLowerCase();[m
     const card = document.createElement("div");[m
[31m-    card.className = "email-card";[m
[32m+[m[32m    card.className = "email-card" + (email.id === selectedId ? " active" : "");[m
     card.innerHTML = `[m
       <div class="meta">[m
[31m-        <span>${email.category}</span>[m
[31m-        <span>P${email.priority_score}</span>[m
[31m-        ${email.needs_reply ? "<span>• Reply needed</span>" : ""}[m
[32m+[m[32m        <span class="cat-pill cat-${category}">${category}</span>[m
[32m+[m[32m        <span class="priority-text">P${email.priority_score}</span>[m
[32m+[m[32m        ${email.needs_reply ? `<span class="reply-text">&bull; Reply needed</span>` : ""}[m
       </div>[m
[31m-      <strong>${email.subject}</strong>[m
[31m-      <div class="muted">${email.sender}</div>[m
[31m-      <p>${email.summary}</p>[m
[32m+[m[32m      <strong class="card-subject">${email.subject}</strong>[m
[32m+[m[32m      <div class="card-sender">${email.sender}</div>[m
[32m+[m[32m      <p class="card-summary">${email.summary}</p>[m
     `;[m
[31m-    card.addEventListener("click", () => renderDetail(email));[m
[32m+[m[32m    card.addEventListener("click", () => {[m
[32m+[m[32m      selectedId = email.id;[m
[32m+[m[32m      renderList(currentEmails);[m
[32m+[m[32m      renderDetail(email);[m
[32m+[m[32m    });[m
[32m+[m
     emailListEl.appendChild(card);[m
   });[m
 }[m
 [m
 function renderDetail(email) {[m
   emailDetailEl.innerHTML = `[m
[31m-    <h2>${email.subject}</h2>[m
[31m-    <p class="muted">From: ${email.sender} | source_id: ${email.source_id}</p>[m
[31m-    <p><strong>Summary:</strong> ${email.summary}</p>[m
[31m-    <p><strong>Category:</strong> ${email.category} | <strong>Priority:</strong> ${email.priority_score}/5 | <strong>Needs Reply:</strong> ${email.needs_reply ? "Yes" : "No"}</p>[m
[31m-    <hr />[m
[31m-    <pre style="white-space: pre-wrap; font-family: inherit;">${email.body}</pre>[m
[32m+[m[32m    <div class="detail-header">[m
[32m+[m[32m      <h2>${email.subject}</h2>[m
[32m+[m[32m      <span class="source-pill">${email.source_id}</span>[m
[32m+[m[32m    </div>[m[41m [m
[32m+[m[32m    <p class="detail-from">From: ${email.sender}</p>[m
[32m+[m[32m    <div class="triage-box">[m
[32m+[m[32m      <p><strong>Summary:</strong> ${email.summary}</p>[m
[32m+[m[32m      <div class="triage-meta">[m
[32m+[m[32m        Category: <strong>${email.category}</strong> &nbsp;|&nbsp;[m
[32m+[m[32m        Priority: <strong>${email.priority_score}/5</strong> &nbsp;|&nbsp;[m
[32m+[m[32m        Needs Reply: <strong>${email.needs_reply ? "Yes" : "No"}</strong>[m
[32m+[m[32m      </div>[m
[32m+[m[32m    </div>[m[41m [m
[32m+[m[32m    <pre class="detail-body">${email.body}</pre>[m
   `;[m
 }[m
 [m
[1mdiff --git a/static/style.css b/static/style.css[m
[1mindex 5ccc144..599ec9c 100644[m
[1m--- a/static/style.css[m
[1m+++ b/static/style.css[m
[36m@@ -4,61 +4,78 @@[m
 [m
 body {[m
   margin: 0;[m
[31m-  font-family: system-ui, -apple-system, sans-serif;[m
[31m-  background: #f6f7f9;[m
[31m-  color: #1f2937;[m
[32m+[m[32m  font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;[m
[32m+[m[32m  background: #f3f4f6;[m
[32m+[m[32m  color: #111827;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m.container {[m
[32m+[m[32m  max-width: 1240px;[m
[32m+[m[32m  margin: 0 auto;[m
[32m+[m[32m  padding: 1.25rem 1.5rem 2.5rem;[m
 }[m
 [m
 .topbar {[m
   display: flex;[m
   justify-content: space-between;[m
   align-items: center;[m
[31m-  padding: 1rem 1.5rem;[m
[31m-  background: #ffffff;[m
[31m-  border-bottom: 1px solid #e5e7eb;[m
[32m+[m[32m  flex-wrap: wrap;[m
[32m+[m[32m  gap: 1rem;[m
[32m+[m[32m  margin-bottom: 0.75rem;[m
 }[m
 [m
 .topbar h1 {[m
   margin: 0;[m
[31m-  font-size: 1.2rem;[m
[32m+[m[32m  font-size: 1.45rem;[m
[32m+[m[32m  font-weight: 700;[m
   display: flex;[m
   align-items: center;[m
[31m-  gap: 0.5rem;[m
[32m+[m[32m  gap: 0.55rem;[m
 }[m
 [m
 .badge {[m
   font-size: 0.75rem;[m
[31m-  padding: 0.15rem 0.5rem;[m
[32m+[m[32m  font-weight: 600;[m
[32m+[m[32m  padding: 0.2rem 0.55rem;[m
   border-radius: 999px;[m
[31m-  background: #e0e7ff;[m
[31m-  color: #3730a3;[m
[32m+[m[32m  background: #e5e7eb;[m
[32m+[m[32m  color: #4b5563;[m
 }[m
 [m
 .actions {[m
   display: flex;[m
[31m-  gap: 0.5rem;[m
[32m+[m[32m  gap: 0.6rem;[m
 }[m
 [m
 button {[m
[31m-  padding: 0.5rem 0.9rem;[m
[32m+[m[32m  padding: 0.55rem 1rem;[m
   border: 1px solid #d1d5db;[m
[31m-  border-radius: 6px;[m
[32m+[m[32m  border-radius: 8px;[m
   background: #ffffff;[m
[32m+[m[32m  color: #111827;[m
   cursor: pointer;[m
[31m-  font-weight: 500;[m
[32m+[m[32m  font: inherit;[m
[32m+[m[32m  font-size: 0.875rem;[m
[32m+[m[32m  font-weight: 600;[m
[32m+[m[32m  transition: background-color 0.15s ease, border-color 0.15s ease;[m
 }[m
 [m
[31m-button:hover {[m
[32m+[m[32mbutton:hover:not(:disabled) {[m
   background: #f9fafb;[m
 }[m
 [m
[32m+[m[32mbutton:disabled {[m
[32m+[m[32m  opacity: 0.6;[m
[32m+[m[32m  cursor: not-allowed;[m
[32m+[m[32m}[m
[32m+[m
 button#pull-btn {[m
   background: #111827;[m
   color: #ffffff;[m
   border-color: #111827;[m
 }[m
 [m
[31m-button#pull-btn:hover {[m
[32m+[m[32mbutton#pull-btn:hover:not(:disabled) {[m
   background: #1f2937;[m
 }[m
 [m
[36m@@ -68,7 +85,7 @@[m [mbutton#pull-btn:hover {[m
 }[m
 [m
 .status {[m
[31m-  margin: 0.75rem 1.5rem 0;[m
[32m+[m[32m  margin: 0 0 1rem;[m
   font-size: 0.9rem;[m
   color: #4b5563;[m
 }[m
[36m@@ -78,11 +95,11 @@[m [mbutton#pull-btn:hover {[m
 }[m
 [m
 .failed-panel {[m
[31m-  margin: 0.75rem 1.5rem 0;[m
[32m+[m[32m  margin-bottom: 1rem;[m
   padding: 0.85rem 1rem;[m
   background: #fef2f2;[m
   border: 1px solid #fecaca;[m
[31m-  border-radius: 8px;[m
[32m+[m[32m  border-radius: 10px;[m
   color: #991b1b;[m
 }[m
 [m
[36m@@ -113,43 +130,182 @@[m [mbutton#pull-btn:hover {[m
 [m
 .layout {[m
   display: grid;[m
[31m-  grid-template-columns: 360px 1fr;[m
[32m+[m[32m  grid-template-columns: 390px 1fr;[m
   gap: 1rem;[m
[31m-  padding: 1rem 1.5rem;[m
[32m+[m[32m  min-height: 540px;[m
 }[m
 [m
 .email-list,[m
 .email-detail {[m
   background: #ffffff;[m
   border: 1px solid #e5e7eb;[m
[31m-  border-radius: 8px;[m
[32m+[m[32m  border-radius: 12px;[m
   padding: 1rem;[m
 }[m
 [m
[32m+[m[32m.email-list {[m
[32m+[m[32m  display: flex;[m
[32m+[m[32m  flex-direction: column;[m
[32m+[m[32m  gap: 0.65rem;[m
[32m+[m[32m  max-height: 75vh;[m
[32m+[m[32m  overflow-y: auto;[m
[32m+[m[32m}[m
[32m+[m
 .email-card {[m
[31m-  padding: 0.75rem;[m
[31m-  border-bottom: 1px solid #f3f4f6;[m
[32m+[m[32m  padding: 0.9rem 1rem;[m
[32m+[m[32m  border: 1px solid #e5e7eb;[m
[32m+[m[32m  border-radius: 10px;[m
[32m+[m[32m  background: #ffffff;[m
   cursor: pointer;[m
[32m+[m[32m  transition: background-color 0.15s ease, border-color 0.15s ease;[m
 }[m
 [m
 .email-card:hover {[m
   background: #f9fafb;[m
[32m+[m[32m  border-color: #cbd5e1;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m.email-card.active {[m
[32m+[m[32m  background: #f8fafc;[m
[32m+[m[32m  border-color: #cbd5e1;[m
[32m+[m[32m  box-shadow: inset 4px 0 0 #2563eb;[m
 }[m
 [m
 .meta {[m
   display: flex;[m
[32m+[m[32m  align-items: center;[m
   gap: 0.5rem;[m
   font-size: 0.8rem;[m
[32m+[m[32m  margin-bottom: 0.4rem;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m.cat-pill {[m
[32m+[m[32m  display: inline-flex;[m
[32m+[m[32m  align-items: center;[m
[32m+[m[32m  padding: 0.18rem 0.55rem;[m
[32m+[m[32m  border-radius: 6px;[m
[32m+[m[32m  font-weight: 700;[m
[32m+[m[32m  font-size: 0.75rem;[m
[32m+[m[32m  text-transform: capitalize;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m.cat-urgent { background: #fee2e2; color: #b91c1c; }[m
[32m+[m[32m.cat-billing { background: #fef3c7; color: #b45309; }[m
[32m+[m[32m.cat-work { background: #dbeafe; color: #1d4ed8; }[m
[32m+[m[32m.cat-newsletter { background: #f3f4f6; color: #374151; }[m
[32m+[m[32m.cat-general { background: #e0f2fe; color: #0369a1; }[m
[32m+[m
[32m+[m[32m.priority-text {[m
[32m+[m[32m  font-weight: 700;[m
[32m+[m[32m  color: #111827;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m.reply-text {[m
[32m+[m[32m  font-weight: 600;[m
[32m+[m[32m  color: #d97706;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m.card-subject {[m
[32m+[m[32m  display: block;[m
[32m+[m[32m  font-size: 0.95rem;[m
[32m+[m[32m  color: #111827;[m
[32m+[m[32m  margin-bottom: 0.15rem;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m.card-sender {[m
[32m+[m[32m  font-size: 0.82rem;[m
   color: #6b7280;[m
[31m-  margin-bottom: 0.25rem;[m
[32m+[m[32m  margin-bottom: 0.45rem;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m.card-summary {[m
[32m+[m[32m  margin: 0;[m
[32m+[m[32m  font-size: 0.84rem;[m
[32m+[m[32m  color: #4b5563;[m
[32m+[m[32m  line-height: 1.45;[m
[32m+[m[32m  display: -webkit-box;[m
[32m+[m[32m  -webkit-line-clamp: 2;[m
[32m+[m[32m  -webkit-box-orient: vertical;[m
[32m+[m[32m  overflow: hidden;[m
 }[m
 [m
 .muted {[m
   color: #6b7280;[m
 }[m
 [m
[31m-@media (max-width: 768px) {[m
[32m+[m[32m/* Right Detail Pane */[m
[32m+[m[32m.email-detail {[m
[32m+[m[32m  padding: 1.5rem 1.75rem;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m.detail-header {[m
[32m+[m[32m  display: flex;[m
[32m+[m[32m  justify-content: space-between;[m
[32m+[m[32m  align-items: flex-start;[m
[32m+[m[32m  gap: 1rem;[m
[32m+[m[32m  margin-bottom: 0.35rem;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m.detail-header h2 {[m
[32m+[m[32m  margin: 0;[m
[32m+[m[32m  font-size: 1.25rem;[m
[32m+[m[32m  line-height: 1.3;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m.source-pill {[m
[32m+[m[32m  flex-shrink: 0;[m
[32m+[m[32m  font-family: ui-monospace, SFMono-Regular, Menlo, monospace;[m
[32m+[m[32m  font-size: 0.75rem;[m
[32m+[m[32m  color: #6b7280;[m
[32m+[m[32m  background: #f3f4f6;[m
[32m+[m[32m  border: 1px solid #e5e7eb;[m
[32m+[m[32m  padding: 0.2rem 0.5rem;[m
[32m+[m[32m  border-radius: 6px;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m.detail-from {[m
[32m+[m[32m  margin: 0 0 1.1rem;[m
[32m+[m[32m  font-size: 0.88rem;[m
[32m+[m[32m  color: #4b5563;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m.triage-box {[m
[32m+[m[32m  background: #f8fafc;[m
[32m+[m[32m  border: 1px solid #e5e7eb;[m
[32m+[m[32m  border-radius: 10px;[m
[32m+[m[32m  padding: 0.9rem 1rem;[m
[32m+[m[32m  margin-bottom: 1.25rem;[m
[32m+[m[32m  font-size: 0.9rem;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m.triage-box p {[m
[32m+[m[32m  margin: 0 0 0.55rem;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m.triage-meta {[m
[32m+[m[32m  font-size: 0.82rem;[m
[32m+[m[32m  color: #4b5563;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m.triage-meta strong {[m
[32m+[m[32m  color: #111827;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m.detail-body {[m
[32m+[m[32m  margin: 0;[m
[32m+[m[32m  white-space: pre-wrap;[m
[32m+[m[32m  font-family: inherit;[m
[32m+[m[32m  font-size: 0.94rem;[m
[32m+[m[32m  line-height: 1.6;[m
[32m+[m[32m  color: #1f2937;[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32m@media (max-width: 820px) {[m
   .layout {[m
     grid-template-columns: 1fr;[m
   }[m
[32m+[m
[32m+[m[32m  .email-list {[m
[32m+[m[32m    max-height: 45vh;[m
[32m+[m[32m  }[m
 }[m
\ No newline at end of file[m
[1mdiff --git a/templates/index.html b/templates/index.html[m
[1mindex 87a54eb..90e0545 100644[m
[1m--- a/templates/index.html[m
[1m+++ b/templates/index.html[m
[36m@@ -7,12 +7,13 @@[m
   <link rel="stylesheet" href="/static/style.css" />[m
 </head>[m
 <body>[m
[31m-  <header class="topbar">[m
[31m-    <h1>Smart Inbox <span class="badge">v0</span></h1>[m
[31m-    <div class="actions">[m
[31m-      <button id="pull-btn">Pull Dummy Emails</button>[m
[31m-      <button id="pull-invalid-btn">Test Invalid Item</button>[m
[31m-      <button id="refresh-btn">Refresh Inbox</button>[m
[32m+[m[32m  <div class="container">[m
[32m+[m[32m    <header class="topbar">[m
[32m+[m[32m      <h1>Smart Inbox <span class="badge">v0</span></h1>[m
[32m+[m[32m      <div class="actions">[m
[32m+[m[32m        <button id="pull-btn">Pull Dummy Emails</button>[m
[32m+[m[32m        <button id="pull-invalid-btn">Test Invalid Item</button>[m
[32m+[m[32m        <button id="refresh-btn">Refresh Inbox</button>[m
     </div>[m
   </header>[m
 [m
[36m@@ -30,8 +31,9 @@[m
     <section id="email-list" class="email-list"></section>[m
     <section id="email-detail" class="email-detail">[m
       <p class="muted">Select an email to inspect its summary and body.</p>[m
[31m-    </section>[m
[31m-  </main>[m
[32m+[m[32m     </section>[m
[32m+[m[32m    </main>[m
[32m+[m[32m  </div>[m
 [m
   <script src="/static/app.js"></script>[m
 </body>[m
