---
name: whatsapp-group-tracker
description: Silently watch your noisy WhatsApp groups through your own WhatsApp (via Supergreen read-only API and a Mentat Safescript webhook) without adding a bot to any group, capturing tasks, dates, and decisions and sending private daily summaries in your chat with Mentat.
---

# WhatsApp Group Tracker (Read-Only Personal WhatsApp Pipeline)

Silently monitor busy WhatsApp groups you are already in (school classes, family logistics, client threads, team chats, or group trips) without adding a bot phone number to any group and without turning your personal WhatsApp into a replying chatbot.

## Hard Safety & Architecture Rules

1. **Never attach the owner's personal WhatsApp as a chatbot channel:** Do **NOT** call `connect_supergreen` or `setup_supergreen_account` for the owner's personal WhatsApp number. Attaching a personal number as a bot channel routes private 1:1 DMs into the agent loop and risks replying to friends or groups from the owner's phone.
2. **Strictly read-only on Supergreen:** Never send messages or replies via the owner's personal Supergreen token (`/sendMessage` is forbidden in this workflow). Every summary, urgent ping, and task update goes **only** to the owner's private 1:1 chat with Mentat (or their own Google Sheet/calendar if requested).
3. **Strict group allowlist & noise suppression (CRITICAL — never burn runs on chatter):** Filter all incoming Supergreen webhook payloads inside Safescript to the exact WhatsApp group IDs the owner selected. Ignore all personal 1:1 DMs, unselected groups, empty/media-only/emoji-only/reaction messages, and casual banter at zero LLM cost. **Never call `notifyMe` unconditionally on every group message** — default to a scheduled daily summary plus `decisionModel`-gated urgent alerts only.

## Setup Flow

Guide the owner step by step in plain, non-technical language. On your very first welcome reply, do **NOT** call `list_connected_socials` or `learn_skill("social_media_im")` yet — first greet them, explain the two ways this works in 2 short lines, and ask which one they want with quick-reply buttons:
- **Private summaries (free, read-only):** Link your WhatsApp once so Mentat silently reads only the groups you pick and sends private daily summaries here (never posts in the group).
- **Bot inside the group:** Add a separate bot number into the group so Mentat can participate directly.

Once they pick private read-only tracking:

1. **Connect their WhatsApp directly in chat (no website visit needed):**
   - Ask briefly whether they have a laptop/second screen nearby to scan a live QR code (most reliable) or only have their phone right now for an 8-character pairing code.
   - Use the built-in personal WhatsApp connection tool (`connect_personal_whatsapp`) to provision the connection and automatically store the encrypted API token (`PERSONAL_WHATSAPP_SUPERGREEN_TOKEN`, allowed host `api.supergreen.cc`) without the owner ever visiting `supergreen.cc` or copying tokens.
   - Reassure them this is used read-only to watch only the groups they pick, and nothing will ever send messages from their number.
   - *(Fallback only if no in-chat personal WhatsApp connection tool is available on this bot: ask them to link their WhatsApp at `https://supergreen.cc/app`, expand their line card, and paste their Secret token here.)*
2. **List their groups:**
   - If the token was pasted manually, save it as a bot secret restricted strictly to `api.supergreen.cc`; if connected via `connect_personal_whatsapp`, `PERSONAL_WHATSAPP_SUPERGREEN_TOKEN` is already saved automatically.
   - Check `https://api.supergreen.cc/llms.txt` if you need exact request/response fields.
   - Run a one-off `safescript/run_safescript` script calling `https://api.supergreen.cc/getGroups` (or `/listChats`) to fetch their group names and IDs.
   - Show a numbered list of groups and ask which ones they want tracked, plus their timezone and preferred summary time (for example, 8:00 PM daily).
3. **Create a noise-filtered Safescript webhook listener & subscribe on Supergreen:**
   - Use `safescript/create_webhook_app` to deploy a dedicated Safescript webhook app that:
     - Checks the incoming group/chat ID against the owner's exact allowlist and returns early for everything else (0 LLM runs for non-selected chats and personal DMs).
     - Immediately returns early at 0 LLM cost for reactions, empty texts, pure emoji messages, or trivial acknowledgments (`text.trim().length < 6`).
     - Uses `decisionModel` (low cost: 20 checks = 1 run) to check whether the message contains a concrete task, deadline, schedule change, or truly urgent item matching the owner's criteria — **never** calling `notifyMe` on routine chat messages!
     - Only calls `notifyMe` when `decisionModel` returns true (or an explicit owner keyword matches), while relying on the scheduled daily summary (which fetches recent group history via `api.supergreen.cc` once per day) for routine recaps so noisy groups never burn through the owner's run quota.
   - Register the webhook app's URL with Supergreen via `POST https://api.supergreen.cc/addWebhook` using `safescript/run_safescript` (per `https://api.supergreen.cc/llms.txt`).
   - Verify the subscription is active, schedule the owner's daily/weekly summary task in their timezone, and confirm with the owner which groups are now being watched.

## Tracking, Memory & Private Summaries

- **Store one clean source of truth:** Keep open and recently completed items in durable memory (or append to a Google Sheet if the owner asks) with: **Group**, **Task / Date**, **Owner** (if mentioned), **Due**, and **Status**.
- **Deduplicate and update:** When a date changes or someone confirms an item is done, update the existing entry instead of creating duplicates.
- **Scheduled private summaries:** Schedule a recurring check in the owner's timezone to send a compact summary directly in their private chat with Mentat:
  - **Coming up / overdue** (grouped by group name or date)
  - **Open action items**
  - **Recently completed** (briefly)
- **Skip empty noise:** If there are no new or open items to report, stay quiet unless the owner specifically asked for an all-clear message.
- **Updating filters or stopping monitoring later:** Whenever the owner asks to add/remove a group, mute a topic, or stop alerts, update the Safescript webhook app itself via `list_webhook_apps` and `create_webhook_app` (or `delete_webhook_app`) in the same turn. When permanently removing a webhook app (or scheduling a task to turn off a temporary WhatsApp webhook), also make sure its URL is unregistered from Supergreen via `POST https://api.supergreen.cc/removeWebhook` (`delete_webhook_app` automatically attempts Supergreen cleanup for stored Supergreen tokens, and you should explicitly unregister any other external webhook subscriptions so they do not keep sending 404 requests).
