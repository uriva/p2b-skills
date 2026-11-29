# Outbound Voice, Programmable SMS, & Phone Takeover Hardening

## Outbound Voice Toll Fraud Defenses

AI voice agents are high-value targets for toll fraud (IRSF — International Revenue Share Fraud) because an attacker can prompt an agent to dial a premium/high-cost number and hold the line open.

### Mandatory Controls Before Dialing
1. **Dynamic prefix-level pricing lookup (fail-closed):**
   - Query the carrier's Voice Pricing API for the exact destination number (not just the 2-letter country code — mobile and special prefixes inside the same country code can cost 10–30x more than landlines).
   - Cache results for 24h; never cache errors.
   - Enforce separate per-minute USD ceilings for free tier (e.g., <= $0.25/min) and paid tiers (e.g., <= $1.00/min). Reject if pricing lookup fails or exceeds ceiling.
2. **Carrier-enforced duration cap (`timeLimit`):**
   - Always pass an explicit `timeLimit` (in seconds) to the carrier's call-creation API, bounded by both the tier max call duration and the user's remaining credit balance converted to seconds.
   - Never rely solely on an application timer to hang up — isolate crashes or lost callbacks would leave the call billing indefinitely.
3. **Mid-call quota termination:**
   - Meter active call minutes incrementally during the call; if the account hits zero balance mid-call, immediately hang up via the carrier API.
4. **Rate-scaled billing:**
   - Scale credit consumption upward when a destination's per-minute carrier rate exceeds your baseline cost per credit so paid users cannot turn $10 of credits into $80 of carrier charges.
5. **Concurrency & daily caps:**
   - Acquire an atomic active-call slot in KV (with TTL = `maxCallDuration + grace`) per user/account before dialing and release it on call completion/failure.
   - Enforce strict daily outbound call limits (e.g., 2/day free, bounded/day paid).
6. **Human approval for sensitive dials:**
   - Require explicit owner approval (or restrict destinations) when an untrusted third party asks an AI agent to place an outbound phone call.

## Programmable SMS & Inbound Loop Defenses

- **Destination SMS pricing ceiling (fail-closed):** Same prefix/country pricing lookup and USD/segment cap before sending outbound SMS.
- **Strict body length + encoding awareness:** GSM-7 fits 160 chars (153 concatenated), whereas a single emoji or non-GSM character switches the entire message to **UCS-2 (70 chars, 67 concatenated)** — tripling carrier cost on the same character count. Cap body length tightly (e.g., 320–480 chars) and account for multi-segment billing.
- **Daily outbound SMS caps:** Tight free-tier cap (e.g., 5/day) and bounded paid-tier cap.
- **Inbound SMS auto-reply loop prevention:**
  - Cap automated replies per sender per hour and per day (e.g., 10/hr, 30/day).
  - Apply an ultra-tight daily cap (e.g., 2/day) for unknown/unmatched senders so two auto-responding numbers or a spoofed sender cannot trap your bot in a paid SMS ping-pong loop.

## Tamper-Proof Phone Replacement & Takeover Prevention

A naive "update phone number" endpoint is a favorite vector for both account takeover and infinite trial farming.

Enforce all of the following on phone replacement:
1. **Web session only:** Reject API keys / bot tokens; require an interactive authenticated user session.
2. **Existing verified email required:** Send a short-lived confirmation code to the account's existing verified email (with max attempt limit, e.g., 5 tries, and rate limit) before allowing the change.
3. **TOTP step-up:** If the account has 2FA/TOTP enabled, require a valid TOTP code.
4. **Target phone uniqueness:** Verify the new phone via OTP and reject if it already belongs to another web account.
5. **State-change race guard:** Re-check that the account's original phone did not change mid-challenge before committing.
6. **Long cooldown:** Enforce a multi-week cooldown (e.g., 30 days) between phone replacements.
7. **Security notification & ledger lock:** Email a security alert to the account owner on completion, and keep the old phone permanently recorded in the anti-abuse trial ledger.

## Telephony Webhook & Media-Stream Authentication

- **HTTP webhooks (voice inbound/status/recording, SMS inbound):**
  - Validate the carrier's cryptographic signature header (e.g., `X-Twilio-Signature` HMAC-SHA1 using your auth token over the exact request URL + sorted POST parameters) with constant-time comparison **before** any business logic or DB read.
  - Reject unsigned or invalidly signed requests with `401 Unauthorized`.
- **WebSocket media streams:**
  - Generate an HMAC-signed, short-lived stream token bound to the specific call/bot ID when returning TwiML/stream instructions, and verify it on the WebSocket upgrade request before accepting the socket.

## Telemetry & Alerting Schema

Emit structured events for every telephony lifecycle step and block so you can alert on anomalies immediately:
- `Voice Call Started` / `Voice Call Ended` (userId, tier, destination prefix/country, durationSec, estimatedUsd)
- `Outbound SMS Sent` (userId, tier, destination prefix/country, segments, estimatedUsd)
- `Phone Verification SMS Sent` / `Phone Verification Inbound Completed` (userId, flow)
- `PSTN Guardrail Blocked` (userId, channel: `voice | sms | phone_verify`, reason)

Alert on:
- Any sudden burst in `PSTN Guardrail Blocked` (early warning of active probing/pumping).
- High `Phone Verification SMS Sent` with near-zero completions (active AIT).
- Hourly outbound PSTN USD spend crossing baseline thresholds.
