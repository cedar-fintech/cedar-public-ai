---
name: cedar-approve-payment-request
description: Review and approve a payment request (Collect) that another business sent to the user's Cedar business, then take it through Confirm Transaction and Confirm Deposit as the payer. Use for "Acme asked us to pay", "approve the payment request", "do we have payment requests to review".
---

# Approve a payment request (paying a Collect)

Available from Cedar MCP 1.13.0. Follow the `cedar` skill first.

Needs the USER or ADMIN role. Viewers can see the requests but not approve them.

## 1. Find the requests to pay

`crud_search BusinessRequest` with `targetBusiness.id = B`, `type Equal RECEIVE`,
`clientStatus Equal Receive_AWAITING_CUSTOMER_APPROVAL`. In the app this is "Action Required: Review
Payment Request".

For each, `crud_show ReceiveRequest <targetId>` and show:
- who is asking (the transaction's `business.name`)
- the amount they will receive (`toAmount` + `toCurrency`)
- the Purpose of Transaction, the Invoice (number and amount) and their message
- the date

## 2. Review & Approve

1. Check the status is still **Awaiting Sender Approval** (read it again just before). Cedar doesn't
   stop a second approval, so you must.
2. Explain: "You'll pay in your local currency, with the exact amount calculated at the live exchange
   rate when you approve. You then get a quote to confirm, and deposit instructions."
   Choosing another paying currency isn't possible through the assistant yet; it's done in the Cedar
   app.
3. Ask for a clear yes: "Approve Acme Ltd's payment request for 2,000.00 GBP?"
4. `crud_action {"entityType":"ReceiveRequest","action":"customerApproval","id":<the Collect row id = targetId>}`.
   The status moves to **Pending**, and Cedar prepares the quote.

## 3. Then, like any transaction, from the payer's side

- **Awaiting Quote Approval** → Confirm Transaction
- **Awaiting Deposit** → transfer, then Confirm Deposit
- **In Progress** → proof of deposit (Confirmation Code)

All in `cedar-manage-transaction`. The payer can't cancel the request.

## Critical points

- Only requests where the connected business is the **payer** (`targetBusiness.id = B`).
- Approve only while Awaiting Sender Approval, and only after a clear yes.
- A business that isn't yet in the requester's network joins through the payment link in the Cedar
  app, not through the assistant.
- The Payment Confirmation for a request you paid isn't available through the assistant yet.
