---
name: gmail
description: AI agent skill for sending emails, replying in-thread, and creating drafts via Gmail.
---

# Gmail Skill

Allows the bot to interact with the Gmail API to send emails, reply inside existing threads, and create drafts securely, with automatic RFC 2047 UTF-8 Base64 encoding of non-ASCII subjects (e.g. Hebrew) to prevent garbled text/mojibake.

## Important Usage Rules

- **Direct Callable Tools:** `sendGmailEmail`, `replyGmailEmail`, and `createGmailDraft` are exposed directly as callable tools. Call them directly as tools (or via `run_command` with `"gmail/sendGmailEmail"`, `"gmail/replyGmailEmail"`, or `"gmail/createGmailDraft"`). **Never** write `import { ... } from "./scripts/gmail.ss"` inside `run_safescript`.
- **Replying in an Existing Thread:** `sendGmailEmail` starts a **new thread** unless `threadId` and `inReplyTo` are passed (setting `Subject: Re: ...` alone does **not** thread replies in Gmail). Whenever replying to an existing email or ticket thread, use `replyGmailEmail` (or pass `threadId`, `inReplyTo`, and optionally `references` to `sendGmailEmail` / `createGmailDraft`).
- **`threadId` vs `inReplyTo`:**
  - `threadId`: Gmail's hex thread ID (e.g. `"18c1a2b3c4d5e6f7"`).
  - `inReplyTo`: the parent message's RFC 5322 `Message-ID` header (e.g. `"<abc@mail.gmail.com>"`). Angle brackets are added automatically if omitted.
  - Both values come from reading the target message (e.g. Composio `GMAIL_FETCH_MESSAGE_BY_MESSAGE_ID`).
- **Secret Prefix:** Pass the configured secret name with the `SECRET:` prefix as `googleToken` (for example `"SECRET:GMAIL_ACCESS_TOKEN"` or `"SECRET:GOOGLE_ACCESS_TOKEN"`). Use `list_env_variables` from `secrets_and_variables` if you need to check which secret name is configured.
- **Reading / Searching Emails (Inbox):** This skill is for sending, replying, and drafting emails (`gmail.send` scope). To read, list, or search incoming Gmail messages in the user's inbox, use the `composio` skill (`list_composio_tools` with `app: "gmail"`, `inspect_composio_tool`, and `execute_composio_tool` with `GMAIL_FETCH_EMAILS` or `GMAIL_FETCH_MESSAGE_BY_MESSAGE_ID`).

All functions return `{ success, result, error }`.

## Example Tool Calls

### New Email (`sendGmailEmail`)

```json
{
  "googleToken": "SECRET:GMAIL_ACCESS_TOKEN",
  "to": "recipient@example.com",
  "subject": "הצעה להופעה אקוסטית",
  "htmlBody": "<h1>היי!</h1><p>זהו גוף המייל.</p>"
}
```

### In-Thread Reply (`replyGmailEmail`)

```json
{
  "googleToken": "SECRET:GMAIL_ACCESS_TOKEN",
  "to": "recipient@example.com",
  "subject": "Re: הצעה להופעה אקוסטית",
  "htmlBody": "<p>תודה, מאושר!</p>",
  "threadId": "18c1a2b3c4d5e6f7",
  "inReplyTo": "<msg-2@example.com>",
  "references": "<msg-1@example.com> <msg-2@example.com>",
  "cc": "team@example.com"
}
```

---

## Gmail Functions

### sendGmailEmail(googleToken, to, subject, htmlBody, threadId?, inReplyTo?, references?, cc?, bcc?)
Sends an HTML email directly through the Gmail API. **Omitting `threadId` and `inReplyTo` always starts a new thread** (even with a `Re:` subject).
- `googleToken`: Secret reference for the Gmail OAuth token (e.g. `"SECRET:GMAIL_ACCESS_TOKEN"`).
- `to`: Recipient email address (or comma-separated addresses).
- `subject`: Email subject (encoded to ASCII using RFC 2047 UTF-8 Base64).
- `htmlBody`: HTML content of the email body.
- `threadId` *(optional)*: Gmail hex thread ID to keep the message in an existing thread.
- `inReplyTo` *(optional)*: RFC 5322 `Message-ID` header of the parent message (angle brackets added automatically if omitted).
- `references` *(optional)*: Space-separated RFC 5322 `Message-ID` chain. Defaults to `inReplyTo`, or appends `inReplyTo` if not already included.
- `cc` *(optional)*: Cc recipient email address(es), comma-separated.
- `bcc` *(optional)*: Bcc recipient email address(es), comma-separated.

### replyGmailEmail(googleToken, to, subject, htmlBody, threadId, inReplyTo, references?, cc?, bcc?)
Replies in-thread to an existing Gmail conversation. Rejects calls with empty/whitespace `threadId` or `inReplyTo` (`REPLY_MISSING_THREADING`) so replies cannot silently fork a new thread.
- `googleToken`: Secret reference for the Gmail OAuth token (e.g. `"SECRET:GMAIL_ACCESS_TOKEN"`).
- `to`: Recipient email address (or comma-separated addresses).
- `subject`: Reply subject line (typically `"Re: <original subject>"`).
- `htmlBody`: HTML content of the reply body.
- `threadId` *(required)*: Gmail hex thread ID of the existing conversation.
- `inReplyTo` *(required)*: RFC 5322 `Message-ID` header of the parent message (angle brackets added automatically if omitted).
- `references` *(optional)*: Space-separated RFC 5322 `Message-ID` chain. Defaults to `inReplyTo`, or appends `inReplyTo` if not already included.
- `cc` *(optional)*: Cc recipient email address(es), comma-separated.
- `bcc` *(optional)*: Bcc recipient email address(es), comma-separated.

### createGmailDraft(googleToken, to, subject, htmlBody, threadId?, inReplyTo?, references?, cc?, bcc?)
Creates an email draft in the user's Gmail account. Pass `threadId` and `inReplyTo` to attach the draft as an in-thread reply; omitting them creates a draft for a new thread.
- `googleToken`: Secret reference for the Gmail OAuth token (e.g. `"SECRET:GMAIL_ACCESS_TOKEN"`).
- `to`: Recipient email address (or comma-separated addresses).
- `subject`: Email subject (encoded to ASCII using RFC 2047 UTF-8 Base64).
- `htmlBody`: HTML content of the draft body.
- `threadId` *(optional)*: Gmail hex thread ID to attach the draft to an existing thread.
- `inReplyTo` *(optional)*: RFC 5322 `Message-ID` header of the parent message (angle brackets added automatically if omitted).
- `references` *(optional)*: Space-separated RFC 5322 `Message-ID` chain. Defaults to `inReplyTo`, or appends `inReplyTo` if not already included.
- `cc` *(optional)*: Cc recipient email address(es), comma-separated.
- `bcc` *(optional)*: Bcc recipient email address(es), comma-separated.
