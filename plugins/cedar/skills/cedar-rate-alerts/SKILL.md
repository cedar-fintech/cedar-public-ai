---
name: cedar-rate-alerts
description: Create, list, edit, pause, resume or delete Cedar Rate Alerts, which notify the user by email or WhatsApp when an exchange rate goes above or below a value or moves by a percentage. Use for "tell me when USD/NGN goes above 1,600", "my rate alerts", "pause the EUR alert", "delete that alert".
---

# Rate Alerts

Available from Cedar MCP 1.8.0; the rate suggestion from Cedar MCP 1.13.1. Follow the `cedar` skill
first.

Viewing works for every role. Creating, editing and deleting needs the USER or ADMIN role.

Rate Alerts are **personal**: they belong to the user in this business, not to the whole business.
To list them, use the membership id from `whoami` (the `id` of the `businessRels[]` entry for the
connected business, here called `M`). Creating one puts it on that membership by itself.

## List

`crud_search RateAlert` with `userBusinessRel.id = M`. Show each one as:
**pair · condition · how notified · active or paused**, e.g.
"USD → NGN · $ Value 1,600 or above · email and WhatsApp · active".

- type `RATE` = "$ Value" (a rate), `PERCENTAGE` = "% Percentage" (a change in percent)
- operation `UP` = "or above", `DOWN` = "or below"
- `lastTriggerTime` if it fired

## Create

1. Ask for: the currency pair (from → to), the type ($ Value or % Percentage), the value, the
   direction (or above / or below), and how to notify (email, WhatsApp, or both).
2. Suggest a value from the current rate: `get_quote` (type `ONRAMP_OFFRAMP`, a typical amount)
   gives the Service Rate. "Today's rate is about 1,540. Alert you at 1,600 or above?"
3. Confirm, then:
   `crud_create RateAlert {fromCurrencyId, toCurrencyId, type: "RATE", operation: "UP", value: 1600, viaEmail: true, viaWhatsapp: false, active: true}`.
   Don't send the membership: Cedar uses the user's own in the connected business.
4. There can be at most 10 alerts. When the limit is reached: "Maximum alerts limit reached. If you
   want to add a new alert, please delete an existing one." Offer to list them.

## Edit, pause, resume

`crud_update RateAlert <id> {...}` with only what changes, e.g. `{"active": false}` to pause,
`{"value": 1650}` to change the value. An alert can't be moved to another member.

## Delete

Confirm which alert, then `crud_delete RateAlert <id>`.

## Critical points

- Only the user's own alerts in the connected business (`userBusinessRel.id = M`).
- Viewers can only look.
- A Rate Alert only notifies. It doesn't move money.
