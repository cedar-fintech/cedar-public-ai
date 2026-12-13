---
name: cedar-send
description: Send money from a Cedar business to one of its contacts' Payout Accounts (Send), or pay a contact out of the USD Balance (Send from Balance), including Resend Transaction. Use for "send 5,000 EUR to Acme", "pay our supplier", "send from my balance", "resend that transaction".
---

# Send and Send from Balance

Available from Cedar MCP 1.13.0; attaching a new invoice from Cedar MCP 1.26.0 (see "The
invoice"). Follow the `cedar` skill first.

Needs the USER or ADMIN role.

## 1. Check first

From `whoami` (core rule 5):
- the business is approved (`kycStatus == VALID`)
- no `BLOCK_NEW_TRANSACTIONS`, and no `BLOCK_SEND` (Send) or `BLOCK_BALANCE_PAYOUT` (Send from Balance)

If any fails, stop and explain. Don't collect details first.

## 2. Collect the details

Ask only for what's missing, one or two things at a time:

1. **The contact.** `crud_search BusinessContact` with `owner.id = B`, `archived Equal false`, matched
   by name (`targetBusiness.name Contains ...`).
   - It must be **Active**. Pending / In Review: "Contact Verification in Progress: the contact is
     under verification and will take 30 minutes to 1 hour. You'll be notified once approved." Stop
     there.
   - Rejected: it can't be used.
   - Not found: offer to add the contact (`cedar-contacts`).
2. **The contact's Payout Account.** `crud_search BusinessExternalAccount` with
   `business.id = <contact's targetBusiness.id>`, `archived Equal false`. Use only **Active** ones
   (not Pending, Frozen or Closed). The account's currency is the currency the recipient receives.
   If there are several, list them by bank + last 4 + currency. If none fits, adding a bank account
   is done in the Cedar app for now.
3. **The amount the recipient receives**, in the account's currency.
4. **The currency the user pays with.**
   - Send: a currency with `SEND_FROM`. Only `FIAT` unless the business has the `SEND_CRYPTO` flag.
   - Send from Balance: the Balance currency (USD). Check the amount against the Balance
     (`crud_search BusinessBalance`, `business.id = B`) and say if it's not enough.
5. **Purpose of Transaction**: Goods Purchased, Payment Of Goods, Payment Of Services or Other
   Services. Required.

Then:
- check the limits (`references/api.md`, Limits)
- get an estimate with `get_quote` (type `ONRAMP_OFFRAMP` or `BALANCE_PAYOUT`) if available
- check business hours (`references/api.md`, Business hours)

## 3. The invoice

Every Send needs an **invoice** for that Payout Account: Cedar reviews it before the money moves.

- **Resend Transaction** (the user is redoing a Canceled or Expired Send): reuse the old
  transaction's invoice (`invoice.id` on the old Send row). It's already attached, so no file is
  needed. It must be for the same Payout Account.
- **A new Send** needs the invoice file. You can attach it when the environment is Cedar MCP 1.26.0
  or later, you have the file, and you can run a command (`references/api.md`, Attaching a file).
  Otherwise say: "To send, Cedar needs the invoice for this payment, and I can't upload it from
  here. You can submit it in the Cedar app under Send — everything else is ready:" and list the
  details you collected, so the user can copy them.

To create a new invoice (only once you know you can attach the file), as the app does:
`crud_create BusinessInvoice {businessExternalAccountId: <account>, amount: "0", invoiceNumber: ""}`,
then attach the file to its `attachments` and check it arrived before you create the Send.

## 4. Confirm

Restate it and wait for a clear yes (core rule 6):

> **Send** to **Acme Ltd** · Payout Account **Barclays ••4821** (EUR)
> Recipient Receives **10,000.00 EUR** · Sender Sends about **10,850.00 USD** (estimate, all fees included)
> Purpose of Transaction: **Payment Of Services**
> (business-hours notice, if any)
> Shall I submit it?

If paying with crypto, add: "Payments in crypto are final and can't be reversed."

## 5. Create and start

1. Create:
   - Send: `crud_create OnRampOffRampRequest {toBusinessContactId, toBusinessExternalAccountId, toAmount: "10000.00", fromCurrencyId, toCurrencyId: <the account's currency>, purpose, invoiceId}`
   - Send from Balance: `crud_create BalancePayoutRequest {toBusinessContactId, toBusinessExternalAccountId, toAmount, fromCurrencyId: <USD>, toCurrencyId: <the account's currency>, purpose, invoiceId}`
   Always send `toCurrencyId`, equal to the account's currency. Don't send the business: Cedar uses
   the connected one.
2. Start it: `crud_action {"entityType":"BusinessRequest","action":"init","id":<businessRequest.id from the created row>}`.
3. Tell the user, in the app's words: "Almost there — we're preparing your quote. Your details are
   received and under review. You'll get a quote by email within minutes — approve it promptly and
   we'll follow up with deposit instructions." Give the Cedar ID.

Next step: when the status is Awaiting Quote Approval, the user confirms the quote
(`cedar-manage-transaction`).

## Critical points

- **Never create twice.** If the create fails or times out, search the newest Send for that contact
  before retrying. If the create worked but `init` failed, the transaction exists: show its status
  and don't create another. "Failed to init automatic business request" means Cedar's team will
  review and start it.
- **The contact's account, not the user's own.** The Payout Account belongs to the contact's
  business, in the currency the recipient receives.
- **Read back the account** (bank + last 4) before submitting.
- **Never reuse an old quote.** A resend gets a new quote.
