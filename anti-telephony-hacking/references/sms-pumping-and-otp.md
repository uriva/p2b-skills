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
5. **Global circuit breaker (hourly + daily) — run LAST before calling the carrier:**
   - Cap total outbound verification SMS across the entire platform (e.g., 15/hour, 40/day for small/medium apps, tuned to ~3–5x legitimate peak traffic).
   - Always run steps 1–4 (eligibility, per-actor limits, destination price cap) **before** incrementing the global bucket so a single attacker spraying blocked high-cost numbers cannot exhaust the global quota and DoS legitimate users in cheap corridors.
   - Even if an attacker solves CAPTCHAs and creates hundreds of accounts across rotating IPs, worst-case hourly loss stays strictly bounded.

## Prefer Inbound Verification Over Outbound SMS

Outbound SMS OTP puts you on the wrong side of telecom economics: every untrusted click costs you carrier money.

**Inbound verification flips the economics:**
1. Authenticated user requests a short-lived single-use verification code (e.g., `VERIFY-XXXXXX`, 10–15 min TTL, stored in KV with per-user generation rate limit).
2. UI shows a deep link / QR code pre-filled with that code to your official WhatsApp or inbound messaging number.
3. User sends the message from their own phone; your webhook verifies the code under an atomic lock, deletes the code, and links `senderPhone` to the user.
4. **Result:** $0 outbound SMS cost, impossible to SMS-pump, and works globally even in high-cost SMS corridors. Keep outbound SMS OTP only as a secondary fallback behind the full guardrail stack above.

## Carrier-Level Defense in Depth

Application guardrails must be backed by carrier console settings across **every** Verify/OTP service on the account:
- **Set Fraud Guard / AIT Protection to Max Protection:** Default/Standard protection regularly misses sustained multi-country bursts across rotating prefixes. Enable **Max Protection** on every service sharing the account.
- **Disable unused Verify channels:** Carrier Verify services frequently default **Voice** to `Allow all traffic` worldwide even when your app only sends SMS — disable Voice globally across all regions. Also disable unconfigured channels (such as unlinked WhatsApp/Email) that can cause console settings saves to fail silently or block updates.
- **Lock down Verify Geo Permissions:** Disable unused high-risk / high-cost regions and prefixes (including every carrier-flagged "High Risk" corridor) while keeping active user regions under Fraud Guard monitoring.
- **Audit all sibling apps and CI tests sharing the account:** Multiple apps often share one carrier account SID or Verify Service SID. Hardening only one repo leaves every sibling endpoint exposed on the same balance. Also verify tests inject/mock carrier calls so CI runs never leak real verification SMS charges.
- **Configure billing anomaly alerts** independent of application telemetry.

## Incident Containment & Recovery Runbook (Active Pumping)

1. **Query the right carrier logs:** Dedicated Verify/OTP traffic usually does **not** appear in standard Programmable SMS logs (`/Messages`). Pull the Verify **Attempts** API alongside account usage records to see real-time destinations, conversion status, and per-attempt cost.
2. **Distinguish live traffic from delayed settlement:** International SMS charges often take 1–5 minutes to settle (`price: null` initially), which can trigger a follow-up auto-recharge *after* the attacker has already stopped or been blocked. Always check the latest attempt timestamp before assuming a fix failed, and **pause auto-recharge** while mitigating.
3. **Contain and patch the root cause:** Identify the offending actor (`userId`, IP pattern, destination prefixes) and why requests reached the carrier (missing per-user cap? guest allowed? missing price cap? unauthenticated route?). Deploy the full guardrail stack above and confirm live telemetry shows the attacker getting blocked with zero new carrier attempts.
4. **Harden sibling apps and carrier console before re-enabling auto-recharge:** Audit every other project sharing the same carrier account, upgrade Fraud Guard to Max Protection on all services, restrict Verify Geo Permissions, and only re-enable auto-recharge once every surface is locked down and verified quiet.
5. **Write a behavioral regression test:** Reproduce the exact attack pattern (rotating IPs + sequential high-cost numbers + guest callers + distributed global burst) against the real handler and verify zero carrier calls are made after the fix.
6. **Submit a carrier fraud credit ticket immediately:** While attempt logs are fresh, open a support ticket with the exact UTC attack window, Account/Service SID, total unconverted count (0% conversion), per-prefix cost breakdown, sample Verification Attempt SIDs, Fraud Guard status during the attack, and the code + console mitigations deployed.
