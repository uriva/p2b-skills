---
name: p2b-anti-telephony-hacking
description: Security engineering and fraud-prevention playbook for applications using SMS verification, phone-gated trials, outbound voice calls, or programmable SMS (Twilio, Vonage, Telnyx, AWS SNS, SIP trunks). Use when designing, auditing, or responding to SMS OTP pumping (AIT), SIM-farm / SMS-activation trial farming, outbound voice/SMS toll fraud, phone takeover or swap abuse, or forged telephony webhooks.
---

# p2b-anti-telephony-hacking

Telephony endpoints convert unauthenticated or cheap HTTP calls directly into irreversible per-message and per-minute carrier charges. Treat every endpoint that triggers an SMS, voice call, or phone-gated credit unlock with the same rigor as an irreversible financial payout.

## Core Principles

1. **Fail Closed on Unknown Cost:** Never place an outbound call or send a paid SMS if destination pricing cannot be resolved or exceeds the tier ceiling. Unknown carrier rates are an unbounded liability.
2. **Defend Economics, Not Just Identity Checks:** Attackers automate around single-layer identity gates (VPNs beat IP-country checks; real SIM farms beat VoIP lookup checks). Always compare the attacker's marginal cost to mint an identity against the free value unlocked.
3. **Layer Every Rate Limit Across Independent Dimensions:** Per-IP limits fail against proxy rotation; per-phone limits fail against sequential number spraying; per-user limits fail against fresh signups. Enforce **per-user + per-phone + per-IP + global circuit breaker** together.
4. **Prefer Inbound Verification Over Outbound Paid SMS:** When the user sends a one-time code to your channel (e.g., WhatsApp or inbound SMS) instead of your server paying a carrier to send an OTP out, SMS pumping cost drops to zero.
5. **Preserve Usage and Claims in Append-Only Ledgers:** Deleting, unlinking, replacing, or merging an account must never reset metered usage, erase trial days, or free a phone number or card fingerprint to claim a second trial.
6. **Authenticate Every Telecom Ingress:** Cryptographically verify provider webhook signatures and media-stream upgrade tokens. Never trust raw `From`, `To`, or query parameters on inbound telephony routes.

## The Six Threat Classes & Required Invariants

### 1. SMS OTP Pumping / Artificially Inflated Traffic (AIT)
Attackers collude with high-cost MNOs/aggregators to spray sequential numbers in expensive prefixes (often $0.30–$0.80+/SMS) at high cadence, collecting a revenue share while never completing verification.
- **Require real account prerequisites first:** Reject guest/anonymous sessions and disposable email domains before invoking the SMS provider.
- **Enforce all four rate limits** (hourly + daily) before sending: per-user, per-phone, per-IP, and a tight **global circuit breaker** that caps worst-case blast radius even under distributed botnets.
- **Enforce destination SMS segment price caps:** Look up destination SMS pricing (cached per prefix/country) and reject high-cost destinations for free/unpaid flows.
- **Default to free inbound verification** (e.g., user-initiated WhatsApp link code) with SMS OTP as a tightly guarded fallback.

### 2. SIM-Farm & SMS-Activation Trial Arbitrage
Online SMS-receive services sell one-time OTPs on **real physical mobile SIM cards** (~$0.20–$0.50 for SMS, ~$1–$2 for messaging apps). Carrier lookup returns `type: "mobile"`, not VoIP, and VPNs defeat IP-country matching.
- **Eliminate the payoff arbitrage:** Keep the phone-verified free allowance modest enough that paying for burner SIMs is not worth the effort. Gate higher-value trials behind **$0 card-setup verification** (e.g., Stripe Checkout `mode: "setup"`).
- **Deduplicate cards and reject prepaid instruments:** Store card fingerprints in a permanent anti-abuse ledger (one trial per unique card) and reject `funding === "prepaid"` virtual/gift cards.
- **Block disposable email domains** at signup, phone verification, and card verification using a cached, domain-only lookup (never transmit full user email addresses to third-party reputation APIs).
- **Do not let phone verification disable IP pooling:** Keep same-IP and canonical-email (Gmail dot/`+alias`) pooling active across all non-card-verified free accounts so rotating burner phones on one IP yields zero extra quota. Only a verified non-prepaid card (or paid subscription) should exempt an account from IP pooling.

### 3. Outbound Voice & SMS Toll Fraud
Compromised agents, prompt injection, or abusive users trigger expensive international/premium voice calls, long-running audio streams, or UCS-2 multi-segment SMS floods.
- **Price every destination dynamically at prefix granularity:** Country-level averages hide expensive mobile or special-service prefixes. Cache provider pricing lookups and fail closed when missing or above ceiling.
- **Enforce hard carrier-side call limits:** Pass a strict `timeLimit` to the carrier API on call creation (never rely solely on application-side timers), plus mid-call quota checks that terminate active calls when credits hit zero.
- **Bound concurrency and daily bursts:** Use atomic KV/lock slots with TTL for concurrent calls, daily outbound call/SMS counts, and strict SMS body character limits (accounting for UCS-2 67-char segmentation).
- **Meter proportionally to destination cost:** Scale quota consumption with destination rate so expensive corridors cannot drain 10x more USD per unit than standard corridors.
- **Cap inbound SMS auto-replies:** Rate-limit automated replies per sender (hourly/daily) and severely cap unrecognized senders to prevent SMS ping-pong loops between bots.

### 4. Phone Takeover, Swap, & Account-Merge Abuse
Attackers hijack accounts by linking a victim's phone, or farm infinite trials by swapping/unlinking phones and merging fresh accounts.
- **Never allow direct phone-link endpoints to overwrite an existing verified phone** or claim a phone already linked to another account.
- **Gate phone replacement behind high-assurance proof:** Active web session only (reject API tokens), verified email confirmation code (with attempt caps), TOTP if enabled, long cooldown (e.g., 30 days), and security alert email to the account's email address.
- **Lock trial ownership in an append-only phone ledger:** Replacing or unlinking a phone must never free the old number for a fresh trial or referral reward.
- **Sum usage and keep earliest trial anchors on merge:** Account merges must combine all metered counters, merge active trial days, and retain the earliest signup/trial start timestamp.

### 5. Webhook & Media-Stream Forgery
Unauthenticated telephony webhooks let attackers spoof caller ID (`From`), inject fake agent turns, trigger outbound callbacks, or connect unauthorized WebSocket audio streams.
- **Verify provider signatures on every inbound HTTP webhook** (e.g., HMAC-SHA1 `X-Twilio-Signature` over exact URL + sorted form params) using constant-time comparison before parsing or enqueuing.
- **Authenticate WebSocket media streams on upgrade** with signed short-lived tokens bound to the call/session ID, and reject unsigned upgrades immediately.

### 6. Telemetry & Incident Response
Telephony fraud compounds in minutes, not days.
- **Emit structured PSTN events on every send, call start/end, and guardrail block** (`channel`, `reason`, `userId`, destination prefix/country, estimated USD).
- **Watch the classic AIT signature:** Sudden spike in verification SMS sends with ~0% conversion (`unconverted`) targeting sequential numbers in one high-cost prefix.
- **Contain first, fix systemically second:** When an attack is live, disable the abused account (by exhausting its quota/trial state rather than deleting the row, so identifiers stay locked), tighten the global circuit breaker or disable the abused prefix at the carrier console, then ship the structural guardrail.

## Fast Production Audit Checklist

When auditing any telephony-enabled app, verify every item:
1. Are SMS OTP sends guarded by per-user, per-phone, per-IP, AND global hourly/daily caps?
2. Are guests and disposable email domains blocked before any paid carrier API call?
3. Are destination SMS and voice prices checked dynamically (fail-closed) before sending/dialing?
4. Is phone-verified trial value small enough to prevent SIM-farm arbitrage, with larger trials gated on non-prepaid card fingerprint dedup?
5. Do phone-verified free accounts remain IP-pooled (or otherwise Sybil-bounded)?
6. Are outbound calls constrained by carrier-enforced `timeLimit`, concurrency slots, daily caps, and mid-call cutoff?
7. Are SMS bodies length-capped with UCS-2 multi-segment cost accounted for, and inbound auto-replies rate-limited?
8. Are phone/card trial claims persisted in append-only ledgers and client-side DB write permissions locked down?
9. Do all telephony webhooks and media WebSockets enforce cryptographic signature/token verification?
10. Do guardrail blocks and PSTN sends emit real-time telemetry and anomaly alerts?

## References

Load these on demand for detailed patterns, edge cases, and verification checklists:
- `references/sms-pumping-and-otp.md` — Read when designing, auditing, or mitigating SMS OTP pumping (AIT), rate-limit tiers, destination SMS pricing guardrails, or inbound WhatsApp/messaging verification flows.
- `references/sim-farm-and-trial-abuse.md` — Read when hardening phone-gated free trials against SIM-farm / SMS-activation numbers, disposable emails, VPN/IP rotation, or implementing $0 card-setup verification with fingerprint ledgers.
- `references/voice-and-sms-toll-fraud.md` — Read when securing outbound voice calls, programmable SMS, inbound SMS auto-replies, phone replacement flows, or telephony webhook/media-stream authentication.
