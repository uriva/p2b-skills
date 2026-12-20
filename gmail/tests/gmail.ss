import { encodeRfc1342Subject, buildMimeMessage, sendGmailEmail, replyGmailEmail, createGmailDraft } from "../scripts/gmail.ss"

mockSendSuccess = (host, method, path, headers, body) => {
  assert({ condition: host == "gmail.googleapis.com", message: "expected gmail.googleapis.com host" })
  assert({ condition: method == "POST", message: "expected POST method" })
  assert({ condition: path == "/gmail/v1/users/me/messages/send", message: "expected messages/send path" })
  return { status: 200, body: body }
}

mockDraftSuccess = (host, method, path, headers, body) => {
  assert({ condition: host == "gmail.googleapis.com", message: "expected gmail.googleapis.com host" })
  assert({ condition: method == "POST", message: "expected POST method" })
  assert({ condition: path == "/gmail/v1/users/me/drafts", message: "expected drafts path" })
  return { status: 200, body: body }
}

mockMustNotBeCalled = (host, method, path, headers, body) => {
  assert({ condition: false, message: "httpRequest must not be called when threading fields are missing" })
  return { status: 500, body: "{\"error\":\"should not be called\"}" }
}

encodesSubjectWithPaddedRfc2047Base64 = () => {
  encoded = encodeRfc1342Subject({ subject: "שלום" })
  assert({ condition: encoded == "=?utf-8?B?16nXnNeV150=?=", message: "expected standard padded RFC 2047 Base64 subject" })
  return true
}

sendsStandaloneEmailWithoutThreadId = () => {
  f = override(sendGmailEmail, { httpRequest: mockSendSuccess })
  res = f({ googleToken: "tok", to: "recipient@example.com", subject: "Hello", htmlBody: "<p>Hi</p>" })
  assert({ condition: res.success == true, message: "expected standalone send to succeed" })
  hasRaw = stringIncludes({ haystack: res.result, needle: "\"raw\"" }).result
  hasThreadId = stringIncludes({ haystack: res.result, needle: "\"threadId\"" }).result
  assert({ condition: hasRaw == true, message: "expected raw field in payload" })
  assert({ condition: hasThreadId == false, message: "expected threadId to be omitted on standalone send" })
  parsed = jsonParse({ text: res.result })
  mime = base64urlDecode({ encoded: parsed.value.raw }).text
  assert({ condition: stringIncludes({ haystack: mime, needle: "To: recipient@example.com\r\n" }).result, message: "expected CRLF To header" })
  assert({ condition: stringIncludes({ haystack: mime, needle: "MIME-Version: 1.0\r\n" }).result, message: "expected CRLF MIME-Version header" })
  assert({ condition: stringIncludes({ haystack: mime, needle: "Content-Type: text/html; charset=utf-8\r\n\r\n<p>Hi</p>" }).result, message: "expected CRLF Content-Type and body" })
  assert({ condition: stringIncludes({ haystack: mime, needle: "In-Reply-To:" }).result == false, message: "expected no In-Reply-To header" })
  assert({ condition: stringIncludes({ haystack: mime, needle: "References:" }).result == false, message: "expected no References header" })
  assert({ condition: stringIncludes({ haystack: mime, needle: "Cc:" }).result == false, message: "expected no Cc header" })
  assert({ condition: stringIncludes({ haystack: mime, needle: "Bcc:" }).result == false, message: "expected no Bcc header" })
  return true
}

sendsInThreadReplyWithHeadersAndCcBcc = () => {
  f = override(sendGmailEmail, { httpRequest: mockSendSuccess })
  res = f({
    googleToken: "tok",
    to: "recipient@example.com",
    subject: "Re: Hello",
    htmlBody: "<p>Reply</p>",
    threadId: "18c1a2b3c4d5e6f7",
    inReplyTo: "msg-2@example.com",
    references: "<msg-1@example.com>",
    cc: "cc@example.com",
    bcc: "bcc@example.com"
  })
  assert({ condition: res.success == true, message: "expected threaded send to succeed" })
  assert({ condition: stringIncludes({ haystack: res.result, needle: "\"threadId\":\"18c1a2b3c4d5e6f7\"" }).result, message: "expected threadId in JSON payload" })
  parsed = jsonParse({ text: res.result })
  mime = base64urlDecode({ encoded: parsed.value.raw }).text
  assert({ condition: stringIncludes({ haystack: mime, needle: "Cc: cc@example.com\r\n" }).result, message: "expected Cc header" })
  assert({ condition: stringIncludes({ haystack: mime, needle: "Bcc: bcc@example.com\r\n" }).result, message: "expected Bcc header" })
  assert({ condition: stringIncludes({ haystack: mime, needle: "In-Reply-To: <msg-2@example.com>\r\n" }).result, message: "expected normalized angle-bracketed In-Reply-To header" })
  assert({ condition: stringIncludes({ haystack: mime, needle: "References: <msg-1@example.com> <msg-2@example.com>\r\n" }).result, message: "expected References to include parent and In-Reply-To" })
  return true
}

replyGmailEmailSendsThreadedReplyAndDefaultsReferences = () => {
  f = override(replyGmailEmail, { httpRequest: mockSendSuccess })
  res = f({
    googleToken: "tok",
    to: "recipient@example.com",
    subject: "Re: Hello",
    htmlBody: "<p>Reply</p>",
    threadId: "18c1a2b3c4d5e6f7",
    inReplyTo: "<msg-1@example.com>"
  })
  assert({ condition: res.success == true, message: "expected replyGmailEmail to succeed" })
  assert({ condition: stringIncludes({ haystack: res.result, needle: "\"threadId\":\"18c1a2b3c4d5e6f7\"" }).result, message: "expected threadId in reply payload" })
  parsed = jsonParse({ text: res.result })
  mime = base64urlDecode({ encoded: parsed.value.raw }).text
  assert({ condition: stringIncludes({ haystack: mime, needle: "In-Reply-To: <msg-1@example.com>\r\n" }).result, message: "expected In-Reply-To header" })
  assert({ condition: stringIncludes({ haystack: mime, needle: "References: <msg-1@example.com>\r\n" }).result, message: "expected References to default to In-Reply-To" })
  return true
}

replyGmailEmailDoesNotDuplicateInReplyToInReferences = () => {
  f = override(replyGmailEmail, { httpRequest: mockSendSuccess })
  res = f({
    googleToken: "tok",
    to: "recipient@example.com",
    subject: "Re: Hello",
    htmlBody: "<p>Reply</p>",
    threadId: "18c1a2b3c4d5e6f7",
    inReplyTo: "<msg-2@example.com>",
    references: "<msg-1@example.com> <msg-2@example.com>"
  })
  assert({ condition: res.success == true, message: "expected replyGmailEmail to succeed" })
  parsed = jsonParse({ text: res.result })
  mime = base64urlDecode({ encoded: parsed.value.raw }).text
  assert({ condition: stringIncludes({ haystack: mime, needle: "References: <msg-1@example.com> <msg-2@example.com>\r\n" }).result, message: "expected References without duplicate Message-ID" })
  assert({ condition: stringIncludes({ haystack: mime, needle: "<msg-2@example.com> <msg-2@example.com>" }).result == false, message: "expected no duplicated In-Reply-To in References" })
  return true
}

replyGmailEmailRejectsMissingThreading = () => {
  f = override(replyGmailEmail, { httpRequest: mockMustNotBeCalled })
  missingThread = f({
    googleToken: "tok",
    to: "recipient@example.com",
    subject: "Re: Hello",
    htmlBody: "<p>Reply</p>",
    threadId: "",
    inReplyTo: "<msg-1@example.com>"
  })
  assert({ condition: missingThread.success == false, message: "expected empty threadId to fail" })
  assert({ condition: stringIncludes({ haystack: missingThread.error, needle: "REPLY_MISSING_THREADING" }).result, message: "expected REPLY_MISSING_THREADING error for empty threadId" })
  missingInReplyTo = f({
    googleToken: "tok",
    to: "recipient@example.com",
    subject: "Re: Hello",
    htmlBody: "<p>Reply</p>",
    threadId: "18c1a2b3c4d5e6f7",
    inReplyTo: "   "
  })
  assert({ condition: missingInReplyTo.success == false, message: "expected whitespace inReplyTo to fail" })
  assert({ condition: stringIncludes({ haystack: missingInReplyTo.error, needle: "REPLY_MISSING_THREADING" }).result, message: "expected REPLY_MISSING_THREADING error for whitespace inReplyTo" })
  return true
}

createGmailDraftSupportsThreadingAndCcBcc = () => {
  f = override(createGmailDraft, { httpRequest: mockDraftSuccess })
  res = f({
    googleToken: "tok",
    to: "recipient@example.com",
    subject: "Re: Draft",
    htmlBody: "<p>Draft reply</p>",
    threadId: "18c1a2b3c4d5e6f7",
    inReplyTo: "<msg-1@example.com>",
    cc: "cc@example.com",
    bcc: "bcc@example.com"
  })
  assert({ condition: res.success == true, message: "expected threaded draft creation to succeed" })
  parsed = jsonParse({ text: res.result })
  assert({ condition: parsed.value.message.threadId == "18c1a2b3c4d5e6f7", message: "expected message.threadId in draft payload" })
  mime = base64urlDecode({ encoded: parsed.value.message.raw }).text
  assert({ condition: stringIncludes({ haystack: mime, needle: "Cc: cc@example.com\r\n" }).result, message: "expected Cc header in draft MIME" })
  assert({ condition: stringIncludes({ haystack: mime, needle: "Bcc: bcc@example.com\r\n" }).result, message: "expected Bcc header in draft MIME" })
  assert({ condition: stringIncludes({ haystack: mime, needle: "In-Reply-To: <msg-1@example.com>\r\n" }).result, message: "expected In-Reply-To header in draft MIME" })
  assert({ condition: stringIncludes({ haystack: mime, needle: "References: <msg-1@example.com>\r\n" }).result, message: "expected References header in draft MIME" })
  return true
}

createGmailDraftOmitsEmptyThreadId = () => {
  f = override(createGmailDraft, { httpRequest: mockDraftSuccess })
  res = f({
    googleToken: "tok",
    to: "recipient@example.com",
    subject: "New Draft",
    htmlBody: "<p>Fresh</p>"
  })
  assert({ condition: res.success == true, message: "expected standalone draft creation to succeed" })
  assert({ condition: stringIncludes({ haystack: res.result, needle: "\"threadId\"" }).result == false, message: "expected threadId to be omitted on standalone draft" })
  return true
}
