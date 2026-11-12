---
name: cedar-transactions
description: Show a Cedar user their Transactions (Send, Collect, Add to Balance, Send from Balance), what's waiting for them, one transaction's details and deposit details, and their USD Balance with pending holds. Use for "what's waiting for me", "show my transactions", "where is my payment to X", "what's my balance", "status of Cedar ID 1234".
---

# Transactions and Balance

Available from Cedar MCP 1.8.0. Follow the `cedar` skill first (whoami, business, names, errors).

Works for every role, including Viewer.

## List transactions

1. `crud_search BusinessRequest`, newest first, on **both sides** of the connected business `B`:
   `business.id = B` OR `targetBusiness.id = B`. Without the second side you miss the Collect requests
   the user has to pay.
2. Narrow it when the user asks:
   - by type: `type In [...]` (`ONRAMP_OFFRAMP` Send, `RECEIVE` Collect, `BALANCE_DEPOSIT` Add to
     Balance, `BALANCE_PAYOUT` Send from Balance)
   - by state: `clientStatus In [...]`
   - by date: `creationTime GreaterEqual <epoch ms>`
   - by contact: search the type rows (e.g. `OnRampOffRampRequest` with `toBusinessContact.id`) and
     use their `businessRequest`
3. Show each one as one line in the app's words:
   **type · contact or other business · amount · status · date**, e.g.
   "Send · Acme Ltd · 10,000.00 EUR · Awaiting Quote Approval · 12 Nov".
   - For the contact name, use the type row (`crud_show` by `targetId`) or the other side's
     business name (`targetBusiness.name` / `business.name`).
   - The status label comes from `clientStatus` (see `references/statuses.md`), never `status`.
4. Page with `start` when the user wants more. Say how many there are with `crud_count` if useful.

## What's waiting for me

Search as above with `clientStatus In` the states that wait on the user:
- created by the business: `*_AWAITING_QUOTE_APPROVAL`, `*_AWAITING_DEPOSIT`
- Collect requests to pay (`targetBusiness.id = B`, type `RECEIVE`): `Receive_AWAITING_CUSTOMER_APPROVAL`,
  `Receive_AWAITING_QUOTE_APPROVAL`, `Receive_AWAITING_DEPOSIT`

For each, say what the next step is (`references/statuses.md`) and offer it
(`cedar-manage-transaction`, `cedar-approve-payment-request`). Quotes waiting for approval come
first: delays can change the rate.

## One transaction

1. `crud_show BusinessRequest <id>` (the Cedar ID). If the user describes it instead ("my last Send
   to Acme"), search and confirm which one if there's more than one.
2. `crud_show` the type row by `targetId` (`OnRampOffRampRequest`, `ReceiveRequest`,
   `BalanceDepositRequest`, `BalancePayoutRequest`, by `type`) for the contact, Payout Account,
   purpose and deposit details.
3. Show, in the app's words:
   - type, status, Cedar ID, date
   - Recipient Receives (`amount` / `toAmount` + currency) and, once quoted, Sender Sends
     (`fromAmount` + currency) and the Service Rate
   - the contact and the Payout Account (bank + last 4)
   - Purpose of Transaction
   - for Collect: the message, and for the creator, the payment link (`deeplink.linkUrl`)
   - what the user can do next, by side (`references/statuses.md`)
4. **Awaiting Deposit:** give the deposit details **exactly as returned**, field by field: bank
   name, account number, name on the account, bank address, and the **reference**. Tell the user to
   include the reference and to transfer the exact amount shown: any deviation could result in the
   transaction being canceled. Never reformat or shorten an account number or reference.

## Balance

1. `crud_search BusinessBalance` with `business.id = B`.
2. The Balance is in USD: show `balance` with its currency. If there are several rows, add up
   `usdBalance` (US cents, divide by 100) for the total. Say "Balances are currently only supported
   in USD" if the user asks about another currency.
3. **Pending holds:** `crud_search BusinessRequest` with `business.id = B`,
   `type In [BALANCE_DEPOSIT, BALANCE_PAYOUT]`, `status In [NEW, IN_PROGRESS]`. List them as money on
   its way in (Add to Balance) or out (Send from Balance).

## Critical points

- Both sides, always (rule above).
- Ignore rows from the user's other businesses.
- Status labels only from `clientStatus`.
- Deposit details exactly as returned.
- Amounts with their currency; `usd*` fields are cents.
