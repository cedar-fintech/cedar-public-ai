---
name: cedar-collect
description: Ask another business to pay the user's Cedar business (Collect Payment) into one of its own Payout Accounts, and get the payment link to share. Use for "collect 2,000 GBP from Acme", "request a payment", "send Acme a payment request", "get the payment link".
---

# Collect Payment

Available from Cedar MCP 1.13.0; attaching a new invoice from Cedar MCP 1.26.0 (see "The
invoice"). Follow the `cedar` skill first.

Needs the USER or ADMIN role.

## 1. Check first

- the business is approved (`kycStatus == VALID`)
- no `BLOCK_NEW_TRANSACTIONS`, no `BLOCK_RECEIVE`

## 2. Collect the details

1. **Collect From**: the contact who pays. `crud_search BusinessContact` with `owner.id = B`,
   `archived Equal false`. It must be **Active** (otherwise "Contact Verification in Progress", as in
   `cedar-send`).
2. **Collect Amount** and the currency the user wants to receive.
3. **The user's own Payout Account** in that currency, where the money arrives:
   `crud_search BusinessExternalAccount` with `business.id = B`, `archived Equal false`, Active, in
   that currency. If there's none, adding one is done in the Cedar app for now. The currency must
   have `RECEIVE_TO`.
4. **Purpose of Transaction** (required).
5. **A message** to the payer (optional).
6. **The invoice**: Invoice Number and Invoice Amount. The Invoice Amount is the full invoice total,
   which can differ from the Collect Amount for partial or milestone payments; default it to the
   Collect Amount.

There's **no quote and no paying currency here**: the payer pays in their local currency, with the
exact amount calculated at the live exchange rate when they approve. The user receives exactly the
Collect Amount once it's approved and funded.

Then check the limits (type `RECEIVE`) and business hours (`references/api.md`).

## 3. The invoice

- **Resend Transaction** of a Canceled or Expired Collect: reuse its invoice (`invoice.id` on the old
  Collect row). No file needed.
- **A new Collect** needs the invoice file. When the environment is Cedar MCP 1.26.0 or later, you
  have the file and you can run a command (`references/api.md`, Attaching a file), create the
  invoice (`crud_create BusinessInvoice {businessExternalAccountId: <your account>, amount: "<Invoice Amount>", invoiceNumber}`),
  attach the file to its `attachments` and check it arrived. Otherwise: "To collect, Cedar needs the
  invoice, and I can't upload it from here. You can submit it in the Cedar app under Collect — here
  are the details:" and list them.

## 4. Confirm

> **Collect** from **Acme Ltd** · **2,000.00 GBP** into your Payout Account **HSBC ••1190** (GBP)
> Purpose of Transaction: **Payment Of Goods** · Invoice **INV-204** · Message: "October order"
> Acme will pay in their local currency at the live rate when they approve. Shall I send the request?

## 5. Create, start, share the link

1. `crud_create ReceiveRequest {toBusinessContactId, toBusinessExternalAccountId: <your account>, toAmount: "2000.00", toCurrencyId, purpose, invoiceId, message}`.
   Don't send the business: Cedar uses the connected one.
2. `crud_action {"entityType":"BusinessRequest","action":"init","id":<businessRequest.id>}`.
3. Give the **payment link** (`deeplink.linkUrl` on the Collect row; `crud_show ReceiveRequest` if it
   wasn't in the result): "Share this link with Acme Ltd to initiate payment." Cedar also notifies
   them.
4. The status is **Awaiting Sender Approval** until they approve. "If the sender does not approve the
   payment, it will not go through. You can follow it under Transactions."

## Critical points

- **The user's own account**, not the contact's.
- **Never create twice** (as in `cedar-send`).
- **Reminders aren't sent by the assistant.** To remind the payer, use Resend Request in the Cedar
  app.
