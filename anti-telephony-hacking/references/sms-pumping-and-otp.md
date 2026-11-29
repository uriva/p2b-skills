# SMS Pumping (AIT) & OTP Hardening

## Recognizing Artificially Inflated Traffic (AIT)

AIT is the fastest-burning telephony attack in production. A single compromised or poorly rate-limited OTP endpoint can burn hundreds of dollars per hour.

**Typical live signature:**
- Verification SMS attempts fire every 3–10 seconds from one user ID or a pool of guest sessions.
- Destination numbers are sequential or clustered in a single high-cost country/MNO prefix (e.g., $0.35–$0.80+ per SMS).
- Conversion status is `unconverted` on 95–100% of sends (the attacker never submits a code; they profit from the carrier termination revenue share).
- Attacker rotates IPs or uses cloud/residential proxies to evade IP-only throttles.

## Required Guardrail Stack (Execute in Order Before Calling Carrier)

Run cheap local checks first, then pricing checks, then global circuit breakers — never call the SMS provider until every gate passes:

1. **Input normalization & format validation:** Normalize to E.164 digits and reject malformed or impossible lengths before consuming any rate-limit budget or external lookups.
2. **Account eligibility gate:**
   - Reject unauthenticated callers and guest/anonymous accounts.
   - Require a verified non-disposable email address on the account before allowing outbound SMS OTP.
   - Reject if the target phone is already linked to a different account, or if the caller already has a different verified phone (force them through the hardened phone-replacement flow instead).
3. **Actor rate limits (hourly + daily windows):**
   - **Per-user:** Very tight (e.g., 2/hour, 5/day). This stops a single authenticated account from pumping even when rotating both IPs and destination phone numbers.
   - **Per-phone:** Tight (e.g., 3/day per destination E.164) to stop SMS bombing of a victim.
   - **Per-IP:** Bounded (e.g., 5/hour, 15/day) to slow guest/multi-account bursts from a single origin.
4. **Destination price ceiling (fail-closed):**
   - Resolve the carrier's current per-segment SMS price for the destination prefix/country (cache lookups for 24h; never cache transient API errors).
   - Reject any destination whose price exceeds your free-tier ceiling (e.g., $0.25–$0.30/segment) OR when pricing cannot be resolved.
   - Direct blocked regions to free inbound verification instead of silently failing.
5. **Global circuit breaker (hourly + daily):**
   - Cap total outbound verification SMS across the entire platform (e.g., 15–30/hour for small/medium apps, tuned to ~3–5x legitimate peak traffic).
   - Even if an attacker solves CAPTCHAs and creates 500 accounts across 500 IPs, worst-case hourly loss stays strictly bounded.

## Prefer Inbound Verification Over Outbound SMS

Outbound SMS OTP puts you on the wrong side of telecom economics: every untrusted click costs you carrier money.

**Inbound verification flips the economics:**
1. Authenticated user requests a short-lived single-use verification code (e.g., `VERIFY-XXXXXX`, 10–15 min TTL, stored in KV with per-user generation rate limit).
2. UI shows a deep link / QR code pre-filled with that code to your official WhatsApp or inbound messaging number.
3. User sends the message from their own phone; your webhook verifies the code under an atomic lock, deletes the code, and links `senderPhone` to the user.
4. **Result:** $0 outbound SMS cost, impossible to SMS-pump, and works globally even in high-cost SMS corridors. Keep outbound SMS OTP only as a secondary fallback behind the full guardrail stack above.

## Carrier-Level Defense in Depth

Application guardrails should be backed by carrier console settings:
- Enable **Geo Permissions** to allow only countries you legitimately serve (disable unused high-AIT-risk prefixes by default).
- Enable carrier **Fraud Guard / AIT Protection** (e.g., Twilio Verify Fraud Guard) as a second layer.
- Configure carrier **billing anomaly / balance threshold alerts** independent of application telemetry.

## Incident Containment Runbook (Active Pumping)

1. Identify the offending actor (`userId`, IP, destination prefix) from provider attempts and application telemetry.
2. Immediately stop the bleed: disable/exhaust the offending user record (without deleting it, so identifiers remain claimed) and/or temporarily disable the targeted country prefix in carrier Geo Permissions.
3. Audit why the request reached the carrier (missing per-user cap? guest allowed? missing price cap? unauthenticated route?).
4. Write a behavioral regression test reproducing the exact attack pattern (rotating IPs + sequential high-cost numbers) against the real handler and verify zero carrier calls are made after the fix.
