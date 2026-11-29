# SIM-Farm & Phone-Trial Arbitrage Defense

## Why Traditional Phone Verification Fails Against Determined Abusers

A single persistent user can easily defeat naive phone-verified free trials by climbing a predictable escalation ladder:

1. **Multi-account & alias tricks:** Multiple emails, Gmail `+alias` (`user+1@gmail.com`) and dot variants (`u.ser@gmail.com`).
2. **Disposable email domains:** Rotating obscure temp-mail domains (`*@random-domain.com`) to mint fresh accounts in seconds.
3. **VPN & dynamic residential IP rotation:** Bypassing exact-IP rate limits and IP pools.
4. **SIM-farm / SMS-activation numbers:** Purchasing one-time OTPs ($0.20–$0.50 for SMS, ~$1–$2 for WhatsApp) from services backed by **real physical SIM banks**.

**Two common traps to avoid:**
- **Trap 1 — Relying on VoIP carrier lookup:** SIM-farm numbers belong to real mobile carriers (e.g., major US/EU MNOs) and return `line_type: "mobile"`. VoIP-only blocking does not catch them.
- **Trap 2 — Relying on IP-country vs. phone-country matching:** Any abuser already using a VPN can switch to an exit node matching the burner number's country in two clicks.

## Breaking the Arbitrage Economics

Phone verification only works if the **value unlocked is close to or smaller than the attacker's cost + hassle to acquire a burner identity**.

### Recommended Tiered Verification Ladder
- **Unverified (guest / email-only):** Tiny sandbox cap (e.g., 10–15 runs), pooled across same-IP and canonical-email peers.
- **Phone-verified (no card):** Modest evaluation cap (e.g., 50–100 runs — enough for a real user to build and validate a workflow, but too small to justify repeatedly buying burner SIMs).
- **Card-verified ($0 setup, no auto-charge):** Full trial cap (e.g., 500 runs across non-consecutive active days).

## Implementing $0 Card-Setup Verification Safely

Use a payment-method setup flow (such as Stripe Checkout `mode: "setup"` with `allowed_payment_method_types: ["card"]`) rather than an auto-billing subscription trial when you want strong anti-abuse without surprise-chargeback risk:

1. **Pre-session checks (server-side):**
   - Require authenticated user with a real (non-disposable) email address.
   - Attach or create a persistent payment customer ID on the user record.
2. **Webhook completion checks (server-side, signed webhook only):**
   - Expand the completed `SetupIntent` to inspect the underlying `PaymentMethod.card`.
   - **Reject prepaid cards** (`card.funding === "prepaid"`) to block cheap disposable gift/virtual cards while allowing standard credit and debit cards.
   - **Deduplicate globally by `card.fingerprint`:** Check an append-only KV ledger (`["card-trial-claimed-v1", fingerprint]`). If already claimed by another `userId`, reject silently (log telemetry, do not grant trial).
   - Claim the fingerprint, set a server-protected `cardVerifiedAt` timestamp on the user, and retry any quota-blocked background jobs.
3. **Protect the DB field:** Explicitly block client-side writes to `cardVerifiedAt` in both `create` and `update` database security rules.
4. **Preserve across merges:** Carry the earliest `cardVerifiedAt` when merging guest/secondary accounts.

## Disposable Email Domain Blocking

- Check email domains at **all three entry points**: magic-code/email signup, phone verification (SMS + inbound messaging), and card verification.
- **Privacy-preserving lookup:** Extract only the domain and query with a synthetic local part (e.g., `check@<domain>`) — never leak real user email addresses to third-party reputation endpoints.
- **Cache aggressively** (e.g., 7 days for confirmed disposable domains, 24 hours for clean domains) and **fail open** with a short timeout (~3s) so an upstream reputation outage never blocks legitimate signups. Never cache errors.
- **Skip external calls for RFC 2606 reserved test domains** (`.example`, `example.com`, `.test`, `.invalid`, `.localhost`) and wrap the checker behind dependency injection for deterministic testing.

## Pooling Rules & Anti-Abuse Ledgers

- **Canonical email normalization:** Strip Gmail dots and `+tag` suffixes (`googlemail.com` → `gmail.com`) and pool usage + active trial days across canonical peers.
- **Do not let `user.phone` exempt a free account from IP pooling:**
  - Pool all non-paying, non-card-verified accounts sharing an IP (`signupIp` / `lastIp`).
  - A legitimate user who uses 15 runs unverified and verifies their phone still gets the remaining balance up to the 100-run phone cap on that IP.
  - A second phone-verified burner on the same IP inherits the 100 runs already burned on that IP → **0 extra runs**.
  - Only `cardVerifiedAt` (backed by unique non-prepaid card fingerprint) or a paid plan exempts an account from IP pooling.
- **Append-only phone trial ledger:** Record `["phone-trial-claimed-v1", e164Digits] -> { ownerUserId, claimedAt }`. When checking quota, strip phone-trial eligibility if the phone is claimed by another user.

## Cleanly Disabling an Active Abuser

When shutting down a live free-tier abuser in production:
- **Do NOT delete the user row** — deletion frees their email and phone to re-register a fresh trial and can orphan related records.
- Instead, update the existing user record to exhaust their trial days (past dates excluding today) and set metered run counters above the trial + grace ceiling. The account stays locked cleanly with zero schema hacks.
