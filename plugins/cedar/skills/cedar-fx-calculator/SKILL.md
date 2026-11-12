---
name: cedar-fx-calculator
description: Get a Cedar quote with the FX Calculator (how much the sender pays for the recipient to receive an amount, the Service Rate, all fees included) and check the minimum and maximum amount for Send, Collect, Add to Balance or Send from Balance. Use for "how much does it cost to send 10,000 EUR", "what's the rate USD to NGN", "what's the limit for a Send".
---

# FX Calculator and limits

Quotes: available from Cedar MCP 1.13.1. Limits: available from Cedar MCP 1.13.0.
Follow the `cedar` skill first.

Works for every role, including Viewer.

## Get a quote

1. Find out:
   - the **transaction type**: Send (`ONRAMP_OFFRAMP`), Collect (`RECEIVE`), Add to Balance
     (`BALANCE_DEPOSIT`) or Send from Balance (`BALANCE_PAYOUT`). Default to Send when the user just
     asks "how much to send".
   - the currency the money comes **from** and the currency it goes **to**
   - the amount the **recipient receives**, in the "to" currency
2. Look up the two currencies (`crud_search Currency` by `symbol`) and check they're allowed for that
   type (`references/api.md`, Currencies). If not, say which ones are.
3. Check the limits for the type (below). If the amount is outside them, say so and offer a valid
   amount instead of quoting.
4. `get_quote` with `type`, `fromCurrencyId`, `toCurrencyId` and `amount` (decimal string, e.g.
   `"10000.00"`).
5. Show it in the app's words:
   - **Recipient Receives:** `requestedAmount` + to currency
   - **Sender Sends:** `serviceAmount` + from currency, **all fees included**
   - **Service Rate:** `serviceRate`
   For Add to Balance, say **Total to Deposit** instead of Sender Sends.

### Critical points

- **Direction.** The amount you ask for is what the recipient **receives**. `serviceAmount` is what
  the sender **pays**, fees included. Never swap them. If the user gives the amount they want to pay
  instead, quote an estimate, then adjust the amount and quote again until it's close, and say it's
  approximate.
- **It's an estimate.** The final quote comes after the transaction is created (status Awaiting
  Quote Approval) and can differ. Say so: "This is an estimate. Your final quote comes by email
  within minutes after you submit."
- **Hand off with the same values** when the user wants to go ahead: `cedar-send`, `cedar-collect`,
  `cedar-add-to-balance`, or a Rate Alert (`cedar-rate-alerts`) if the rate isn't good yet ("Not
  sending today but rate looks good? Secure it now" is the app's nudge for Add to Balance).

## Limits

1. `crud_search BusinessRequestTypeConfig` (filter `type Equal <type>`).
2. `usdMinAmount` and `usdMaxAmount` are in **US cents**. In a currency:
   `usdCents / 100 * currency.lastRate`.
3. Say it simply: "A Send can be from about 92 EUR up to about 4.6 million EUR." Limits apply to what
   the recipient receives, and are the same for every business.
