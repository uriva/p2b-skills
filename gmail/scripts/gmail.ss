doc({ target: encodeRfc1342Subject, text: "Internal helper: encodes a subject string as an RFC 2047 UTF-8 Base64 header value." })
encodeRfc1342Subject = (subject: string): string => {
  subjectB64 = base64Encode({ text: subject })
  rfcSubject = stringConcat({ parts: ["=?utf-8?B?", subjectB64.encoded, "?="] })
  return rfcSubject.result
}

doc({ target: buildMimeMessage, text: "Internal helper: builds a Base64url-encoded RFC 5322 HTML MIME message with optional threading and Cc/Bcc headers." })
buildMimeMessage = (to: string, subject: string, htmlBody: string, inReplyTo: string = "", references: string = "", cc: string = "", bcc: string = ""): string => {
  cleanTo = stringTrim({ text: stringReplace({ haystack: stringReplace({ haystack: to, needle: "\r", replacement: "", all: true }).result, needle: "\n", replacement: "", all: true }).result })
  cleanCc = stringTrim({ text: stringReplace({ haystack: stringReplace({ haystack: cc, needle: "\r", replacement: "", all: true }).result, needle: "\n", replacement: "", all: true }).result })
  cleanBcc = stringTrim({ text: stringReplace({ haystack: stringReplace({ haystack: bcc, needle: "\r", replacement: "", all: true }).result, needle: "\n", replacement: "", all: true }).result })
  cleanInReplyTo = stringTrim({ text: stringReplace({ haystack: stringReplace({ haystack: inReplyTo, needle: "\r", replacement: "", all: true }).result, needle: "\n", replacement: "", all: true }).result })
  cleanReferences = stringTrim({ text: stringReplace({ haystack: stringReplace({ haystack: references, needle: "\r", replacement: "", all: true }).result, needle: "\n", replacement: " ", all: true }).result })

  withOpenBracket = cleanInReplyTo != "" ? (stringStartsWith({ text: cleanInReplyTo, prefix: "<" }) ? cleanInReplyTo : stringConcat({ parts: ["<", cleanInReplyTo] }).result) : ""
  normalizedInReplyTo = withOpenBracket != "" ? (stringEndsWith({ text: withOpenBracket, suffix: ">" }) ? withOpenBracket : stringConcat({ parts: [withOpenBracket, ">"] }).result) : ""

  refsContainReply = normalizedInReplyTo != "" && cleanReferences != "" ? stringIncludes({ haystack: cleanReferences, needle: normalizedInReplyTo }).result : false
  resolvedReferences = normalizedInReplyTo == "" ? cleanReferences : (cleanReferences == "" ? normalizedInReplyTo : (refsContainReply ? cleanReferences : stringConcat({ parts: [cleanReferences, " ", normalizedInReplyTo] }).result))

  rfcSubject = encodeRfc1342Subject(subject)
  ccHeader = cleanCc != "" ? stringConcat({ parts: ["Cc: ", cleanCc, "\r\n"] }).result : ""
  bccHeader = cleanBcc != "" ? stringConcat({ parts: ["Bcc: ", cleanBcc, "\r\n"] }).result : ""
  inReplyToHeader = normalizedInReplyTo != "" ? stringConcat({ parts: ["In-Reply-To: ", normalizedInReplyTo, "\r\n"] }).result : ""
  referencesHeader = resolvedReferences != "" ? stringConcat({ parts: ["References: ", resolvedReferences, "\r\n"] }).result : ""

  mimeText = stringConcat({ parts: [
    "To: ", cleanTo, "\r\n",
    ccHeader,
    bccHeader,
    "Subject: ", rfcSubject, "\r\n",
    inReplyToHeader,
    referencesHeader,
    "MIME-Version: 1.0\r\n",
    "Content-Type: text/html; charset=utf-8\r\n\r\n",
    htmlBody
  ] })
  encoded = base64urlEncode({ text: mimeText.result })
  return encoded.encoded
}

doc({ target: sendGmailEmail, text: "Sends an HTML email via the Gmail API. IMPORTANT: omitting threadId and inReplyTo always starts a brand-new thread (even with a 'Re:' subject). To reply in an existing thread, prefer replyGmailEmail or pass both threadId and inReplyTo." })
doc({ target: sendGmailEmail.googleToken, text: "Secret reference for the Gmail OAuth token (e.g. \"SECRET:GMAIL_ACCESS_TOKEN\")." })
doc({ target: sendGmailEmail.to, text: "Recipient email address (or comma-separated addresses)." })
doc({ target: sendGmailEmail.subject, text: "Email subject line (UTF-8 encoded via RFC 2047 Base64)." })
doc({ target: sendGmailEmail.htmlBody, text: "HTML content of the email body." })
doc({ target: sendGmailEmail.threadId, text: "Optional Gmail hex thread ID (e.g. \"18c1a2b3c4d5e6f7\"). Omit to start a new thread; do not confuse with the RFC 5322 Message-ID header." })
doc({ target: sendGmailEmail.inReplyTo, text: "Optional RFC 5322 Message-ID header of the message being replied to (e.g. \"<abc@mail.gmail.com>\"). Angle brackets are added automatically if omitted." })
doc({ target: sendGmailEmail.references, text: "Optional space-separated RFC 5322 Message-ID chain for the References header. Defaults to inReplyTo, or appends inReplyTo if not already present." })
doc({ target: sendGmailEmail.cc, text: "Optional Cc recipient email address(es), comma-separated." })
doc({ target: sendGmailEmail.bcc, text: "Optional Bcc recipient email address(es), comma-separated." })
sendGmailEmail = (googleToken: string, to: string, subject: string, htmlBody: string, threadId: string = "", inReplyTo: string = "", references: string = "", cc: string = "", bcc: string = ""): { success: boolean, result: string, error: string } => {
  rawMime = buildMimeMessage({ to, subject, htmlBody, inReplyTo, references, cc, bcc })
  cleanThreadId = stringTrim({ text: threadId })
  payload = cleanThreadId != "" ? { raw: rawMime, threadId: cleanThreadId } : { raw: rawMime }
  auth = stringConcat({ parts: ["Bearer ", googleToken] })
  body = jsonStringify({ value: payload })
  res = httpRequest({
    host: "gmail.googleapis.com",
    method: "POST",
    path: "/gmail/v1/users/me/messages/send",
    headers: { "Authorization": auth.result, "content-type": "application/json" },
    body: body.text
  })
  isSuccess = res.status == 200 ? true : false
  errorBody = stringConcat({ parts: ["GMAIL_API_ERROR: ", res.body] }).result
  return isSuccess ? { success: true, result: res.body, error: "" } : { success: false, result: "", error: errorBody }
}

doc({ target: replyGmailEmail, text: "Replies in-thread to an existing Gmail conversation. Requires both threadId (Gmail hex thread ID) and inReplyTo (parent RFC 5322 Message-ID header) so Gmail and external mail/ticketing clients keep the reply in the same thread." })
doc({ target: replyGmailEmail.googleToken, text: "Secret reference for the Gmail OAuth token (e.g. \"SECRET:GMAIL_ACCESS_TOKEN\")." })
doc({ target: replyGmailEmail.to, text: "Recipient email address (or comma-separated addresses)." })
doc({ target: replyGmailEmail.subject, text: "Reply subject line (typically \"Re: <original subject>\")." })
doc({ target: replyGmailEmail.htmlBody, text: "HTML content of the reply body." })
doc({ target: replyGmailEmail.threadId, text: "Required Gmail hex thread ID of the existing conversation (e.g. \"18c1a2b3c4d5e6f7\")." })
doc({ target: replyGmailEmail.inReplyTo, text: "Required RFC 5322 Message-ID header of the message being replied to (e.g. \"<abc@mail.gmail.com>\"). Angle brackets are added automatically if omitted." })
doc({ target: replyGmailEmail.references, text: "Optional space-separated RFC 5322 Message-ID chain for the References header. Defaults to inReplyTo, or appends inReplyTo if not already present." })
doc({ target: replyGmailEmail.cc, text: "Optional Cc recipient email address(es), comma-separated." })
doc({ target: replyGmailEmail.bcc, text: "Optional Bcc recipient email address(es), comma-separated." })
replyGmailEmail = (googleToken: string, to: string, subject: string, htmlBody: string, threadId: string, inReplyTo: string, references: string = "", cc: string = "", bcc: string = ""): { success: boolean, result: string, error: string } => {
  cleanThreadId = stringTrim({ text: threadId })
  cleanInReplyTo = stringTrim({ text: inReplyTo })
  if (cleanThreadId == "" || cleanInReplyTo == "") {
    return { success: false, result: "", error: "REPLY_MISSING_THREADING: replyGmailEmail requires non-empty threadId (Gmail hex thread ID) and inReplyTo (parent RFC 5322 Message-ID header, e.g. <abc@mail.gmail.com>)." }
  }
  return sendGmailEmail({ googleToken, to, subject, htmlBody, threadId: cleanThreadId, inReplyTo: cleanInReplyTo, references, cc, bcc })
}

doc({ target: createGmailDraft, text: "Creates an HTML email draft in Gmail. Pass threadId and inReplyTo to attach the draft as an in-thread reply; omitting them creates a draft for a new thread." })
doc({ target: createGmailDraft.googleToken, text: "Secret reference for the Gmail OAuth token (e.g. \"SECRET:GMAIL_ACCESS_TOKEN\")." })
doc({ target: createGmailDraft.to, text: "Recipient email address (or comma-separated addresses)." })
doc({ target: createGmailDraft.subject, text: "Email subject line (UTF-8 encoded via RFC 2047 Base64)." })
doc({ target: createGmailDraft.htmlBody, text: "HTML content of the draft body." })
doc({ target: createGmailDraft.threadId, text: "Optional Gmail hex thread ID (e.g. \"18c1a2b3c4d5e6f7\") to attach the draft to an existing thread." })
doc({ target: createGmailDraft.inReplyTo, text: "Optional RFC 5322 Message-ID header of the message being replied to (e.g. \"<abc@mail.gmail.com>\"). Angle brackets are added automatically if omitted." })
doc({ target: createGmailDraft.references, text: "Optional space-separated RFC 5322 Message-ID chain for the References header. Defaults to inReplyTo, or appends inReplyTo if not already present." })
doc({ target: createGmailDraft.cc, text: "Optional Cc recipient email address(es), comma-separated." })
doc({ target: createGmailDraft.bcc, text: "Optional Bcc recipient email address(es), comma-separated." })
createGmailDraft = (googleToken: string, to: string, subject: string, htmlBody: string, threadId: string = "", inReplyTo: string = "", references: string = "", cc: string = "", bcc: string = ""): { success: boolean, result: string, error: string } => {
  rawMime = buildMimeMessage({ to, subject, htmlBody, inReplyTo, references, cc, bcc })
  cleanThreadId = stringTrim({ text: threadId })
  messagePayload = cleanThreadId != "" ? { raw: rawMime, threadId: cleanThreadId } : { raw: rawMime }
  auth = stringConcat({ parts: ["Bearer ", googleToken] })
  body = jsonStringify({ value: { message: messagePayload } })
  res = httpRequest({
    host: "gmail.googleapis.com",
    method: "POST",
    path: "/gmail/v1/users/me/drafts",
    headers: { "Authorization": auth.result, "content-type": "application/json" },
    body: body.text
  })
  isSuccess = res.status == 200 ? true : false
  errorBody = stringConcat({ parts: ["GMAIL_API_ERROR: ", res.body] }).result
  return isSuccess ? { success: true, result: res.body, error: "" } : { success: false, result: "", error: errorBody }
}
