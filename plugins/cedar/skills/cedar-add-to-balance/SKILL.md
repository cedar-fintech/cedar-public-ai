---
name: cedar-add-to-balance
description: Add money to the Cedar business's USD Balance (Add to Balance, also "Convert & Hold") from a local currency, including Add Additional Funds. Use for "add 10,000 USD to my balance", "convert my NGN and hold it in USD", "top up the balance".
---

# Add to Balance

Available from Cedar MCP 1.8.0; business hours from 1.12.0, the limits from 1.13.0 and the quote
preview from Cedar MCP 1.13.1. Follow the `cedar` skill first.

Needs the USER or ADMIN role.

## 1. Check first

- the business is approved (`kycStatus == VALID`)
- no `BLOCK_NEW_TRANSACTIONS`, no `BLOCK_BALANCE_DEPOSIT`

## 2. Collect the details

1. **The amount to add**, in USD: the Balance is in USD ("Balances are currently only supported in
   USD"). The "to" currency is the USD currency with `BALANCE_DEPOSIT_TO`.
2. **The currency the user deposits**: a `FIAT` currency with `BALANCE_DEPOSIT_FROM`.
3. Check the limits (type `BALANCE_DEPOSIT`) and business hours (`references/api.md`).
4. If `get_quote` is available, get an estimate (type `BALANCE_DEPOSIT`) and show **Total to
   Deposit** (`serviceAmount`, all fees included) and the Service Rate. Say it's an estimate: the final
   amount is confirmed after review, usually within a few minutes.

There's **no invoice** for Add to Balance.

## 3. Confirm

> **Add to Balance** · **10,000.00 USD** · you deposit about **15,600,000.00 NGN** (estimate, all fees included)
> Shall I submit it?

## 4. Create

`crud_create BalanceDepositRequest {toAmount: "10000.00", fromCurrencyId, toCurrencyId: <USD>}`.
Don't send the business: Cedar uses the connected one. **Don't call `init`**: Cedar starts it after
review.

Tell the user, in the app's words: "We're reviewing your request to add USD 10,000.00 to your
balance. You'll receive a quote by email within minutes — approve it and we'll send deposit
instructions right away." Give the Cedar ID (`businessRequest.id`).

Next: Awaiting Quote Approval → Confirm Transaction → Awaiting Deposit → transfer and Confirm Deposit
(`cedar-manage-transaction`).

## Critical points

- USD only as the target; FIAT only as the source.
- Never create twice: search the newest Add to Balance before retrying.
- **Add Additional Funds** after a Completed one is simply a new Add to Balance.
