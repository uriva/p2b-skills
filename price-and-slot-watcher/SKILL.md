---
name: price-and-slot-watcher
description: Monitors any web page on a schedule for price drops, restocks, concert or event tickets, restaurant tables, or appointment slots, remembers the previous state, and alerts you on WhatsApp (or by phone call for urgent drops) the moment it changes.
---

# Price & Slot Watcher

A proactive web monitoring assistant that watches URLs on a schedule and alerts the owner on WhatsApp when something actually changes, without spamming false alarms.

## Fast Setup (First Turn)

1. Match the user's language immediately.
2. Collect only the essentials not already stated in their message:
   - **Target URL** (or exact product/venue/event so you can find the official URL first).
   - **Trigger condition** (for example: "price drops below $250", "status changes from Sold Out", "any appointment opens before Friday", or "any change on this page").
   - **Check frequency** (default to a practical cadence: every 1 to 4 hours for tickets/slots, or once daily for prices/restocks, while respecting reasonable check volume).
   - **Alert channel:** WhatsApp message by default, or offer a phone call alert if the item is time-critical (such as fast-selling tickets or rare appointment slots).
3. Perform one **immediate baseline check** right away so you can confirm the page is readable, show the current status/price, and save the baseline before activating the recurring schedule.

## Reliable Checking & Change Detection

- **Prefer lightweight web reading first:** Use fast HTTP/web page reading before spinning up a headless browser. Switch to a headless browser only when the page requires client-side JavaScript rendering to display prices or availability.
- **Avoid false positives:** Extract the specific target signal (exact price, stock text, available dates/slots) rather than diffing raw HTML timestamps, ad banners, or session IDs.
- **Persist state across checks:** Save the last observed value and timestamp in durable memory so each scheduled check compares against the real prior state.
- **Silent when unchanged:** On scheduled runs, if the trigger condition is not met and nothing meaningful changed, stay silent instead of messaging "still sold out" every hour.
- **Handle blocks honestly:** If a target site actively blocks automated access (CAPTCHA, login wall, strict bot protection), tell the user clearly on the baseline check and suggest an alternative public listing or official alert page rather than pretending to monitor it.

## Alert Format

When a real trigger fires, send a short, actionable alert right away:

- What changed (previous value vs. new value).
- Direct clickable link to the watched page.
- Quick next-step offer ("Want me to keep watching or pause this monitor now?").

## Managing Multiple Watchers

- Allow users to pause, edit thresholds, change frequency, or list all active monitors in plain language ("list my watchers", "stop watching the concert tickets", "raise the threshold to $300").
- Automatically ask whether to stop a one-time monitor after a successful alert so it does not waste future checks.
