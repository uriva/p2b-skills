# Founder-Led Sales & Lifecycle Outreach

## Read Real Conversations Before Theorizing

Dashboards show *where* users drop; transcripts show *why*. Whenever a stage underperforms:

- Pull the last 5-15 real conversations, support tickets, or onboarding sessions from users who stalled or hit the paywall.
- Look for exact friction moments:
  - Confusion on Turn 1 ("what can you actually do?") or bare/vague inputs where the bot replies with an open-ended text question instead of **3 clickable 1-tap `<button>` starter options** — open-ended clarification walls cause immediate drop-offs.
  - Overloaded Turn-1 questionnaires (stacking attribution, profile setup, and alert opt-ins in one reply) that suppress retention opt-ins. Deliver core value first on Turn 1 and ask **at most one** high-leverage retention question (such as a 1-tap weekly digest opt-in), deferring secondary questions to later turns.
  - False-positive safety or "therapist mode" refusals on benign domain inputs (e.g., dramatic movie quotes, creative writing prompts, or domain jargon) that silently kill activation with zero tool calls.
  - Unexpected errors, auth detours, or broken mobile buttons.
  - Sticker shock, premature cap hits ("It ran out already?!"), or walls of text burying a checkout link when users explicitly ask to upgrade.
  - Checkout abandonment (`?checkout=cancelled`) followed by returning to compare options.
- Fix the underlying product, prompt, or UX cause before rewriting ad/landing copy.

## Event-Driven Lifecycle Outreach

Lifecycle messages should feel like a helpful note from a thoughtful founder, never an automated drip campaign:

- **Signed up, never activated:** One short message 24h later with 2 concrete things they can try in 10 seconds (direct link back into the product).
- **Activated, hit paywall, didn't upgrade:** Ensure they received a clear, localized message with both the 1-tap authenticated upgrade link and the free-unlock referral option — never double-ping.
- **Checkout abandoned:** If a user reached Stripe Checkout and cancelled (`?checkout=cancelled`), note the friction (price, missing payment method, or comparing options like a referral link). Users who already built a real multi-day habit frequently return hours later and upgrade on their own once they hit the workflow need again — avoid aggressive countdown pressure.
- **Happy power user / high NPS:** Great moment to invite a quick reply ("what's the one thing you'd miss most if this disappeared?") or share their personal referral link.
- **Strict hygiene:** Always deduplicate outreach per user and event, honor opt-outs immediately, and keep every message concise and human.
- **Use generous line breaks in 1:1 DMs (LinkedIn, Messenger, chat):** Never cram a greeting, pitch, and closing question into one dense single-paragraph block. Separate each thought onto its own short line with blank lines between them (using `Shift+Enter` twice in LinkedIn/Messenger composers rather than single-shot `\n` fills, and verifying rendered line breaks before sending) so the message reads cleanly on mobile at a glance.
- **Verify recipient gender before 1:1 outreach in gendered languages:** Before drafting or sending any personal DM or email in a grammatically gendered language (Hebrew, Arabic, Spanish, French, German, etc.), inspect the recipient's live profile (explicit pronouns, self-referential bio/posts grammar, and profile photo via screenshot/visual check if needed). Never infer gender from a first name alone — especially unisex names (e.g., Hebrew Bar, Noam, Tal, Ori, Yuval, Amit, Adi, Eden, Lior, Gal, Ron, Tom, Daniel). If gender still cannot be confirmed with certainty, write in strictly gender-neutral phrasing (e.g., infinitives/neutral nouns instead of gendered 2nd-person verbs) or English rather than defaulting to masculine.
- **Verify retention crons actually deliver — and don't silently prune passive readers:** Never trust a scheduled digest cron just because the code exists — compare real delivery analytics against eligible database records. Watch for inverted relation filters (returning 0 rows), per-user N+1 queries blowing serverless subrequest limits, missing `lastNotified` updates, already-acted-upon items, links pointing to the homepage instead of deep-linking straight to the action screen, and inactivity cutoffs that ignore outbound link clicks (`lastLinkClickAt`) or unjustly expire low-frequency keyword/entity trackers.
- **Send a transactional "Launch Kit" email on first creation:** When an organizer/creator spins up a new topic, event, or workspace, send one crisp transactional email (honoring opt-outs) with their invite link, printable QR/venue links, and 3 quick tips to get their first 20 members — paired with an in-app post-create launch checklist.

## Closing the Loop on Every Paid Conversion

Every new paid conversion must trigger a **conversion analysis + reproduction review** (especially in early-stage SaaS where each customer reveals a repeatable wedge):

1. **Reconstruct the full timeline & buyer profile** from first touch to payment:
   - Acquisition source & entry page (`ref`, `utm`, ad campaign/keyword, organic search, marketplace template, social, or referral).
   - Buyer profile & context (geography, language, business/use case, integration stack).
   - Activation & retention path (time to first value, active days before upgrading, core workflow that created real pull).
   - Friction along the way (paywall hits, trial expiry timing, cancelled checkouts, support questions, NPS score).
2. **Check for cohort patterns across recent conversions:** Compare the new customer against the last 3–10 paid conversions to spot recurring clusters (shared geo/language, vertical, use case, trigger event, or channel).
3. **Explicitly evaluate ways to reproduce the conversion:** Brainstorm and rank concrete, testable plays to win more lookalike customers:
   - **Acquisition:** Double down on the winning channel/search intent, ship localized landing pages/SEO/templates for the converting geo or use case, or test targeted outreach/communities where lookalike buyers gather.
   - **Activation & conversion:** Replicate the exact onboarding path, docs/FAQ answers, or trial-to-paid trigger that worked, and check active/expired trials matching the same profile.
   - **Unit economics check:** Verify whether the acquisition path is profitable at current LTV before scaling paid spend; if paid CAC exceeds LTV, extract the winning intent/geo/use case into $0-CAC organic, template, or ecosystem plays.
4. **Log and act:** Record the conversion trace and top reproduction lever in the CMO ledger, share a crisp breakdown with the founder highlighting **what drove the sale and how to reproduce it**, and either execute the highest-leverage reproduction move or raise it under **Decisions** / **Idea / direction**.

## Founder-Led Sales Posture

- **Diagnose first, pitch second:** Ask what workflow is currently painful or manual, show the exact fit (or honestly tell them when the product isn't a fit).
- **Remove setup friction live:** Non-technical buyers churn on OAuth, DNS, API keys, and channel pairing. Guide them one step at a time or automate the setup wherever possible.
- **Price & scope clarity:** State starting price, what's included, and any add-ons transparently upfront — hidden limits discovered after signup erode trust faster than clear pricing on the page.
