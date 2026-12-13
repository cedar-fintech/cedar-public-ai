---
name: cedar-manage-transaction
description: Move a Cedar transaction forward or stop it - Confirm Transaction (approve the quote), Confirm Deposit (after sending the money), add proof of deposit with a Confirmation Code, Cancel Transaction with a Cancellation Reason, and Resend Transaction / Ask for New Quote / Add Additional Funds. Use for "approve the quote", "I sent the money", "here's the transfer reference", "cancel that transaction", "resend it".
---

# Manage a transaction

Cancel Transaction: available from Cedar MCP 1.8.0. Confirm Transaction, Confirm Deposit: from
Cedar MCP 1.10.0. Proof of deposit: from Cedar MCP 1.13.0, with a document from 1.26.0. Follow the
`cedar` skill first.

Needs the USER or ADMIN role.

## 0. Find the transaction and its side

1. `crud_show BusinessRequest <Cedar ID>`, or search for it from the user's description and confirm
   which one.
2. The side: **creator** if `business.id = B`; **payer of a Collect** if `targetBusiness.id = B`.
3. Offer only what `references/statuses.md` allows for that status and side. Anything else fails.
4. Check `activeRestrictions` has no `BLOCK_TRANSACTION_ACTIONS` and no block for this type.

## Confirm Transaction (Awaiting Quote Approval)

1. Show the quote from the transaction: Recipient Receives (`amount` + `currency`), Sender Sends
   (`fromAmount` + `fromCurrency`, all fees included), Service Rate (`quoteServiceRate`), and the
   expiry (`expiryDate`) if set. If paying with crypto: "Payments in crypto are final."
2. Ask for a clear yes (core rule 6).
3. Find the waiting step in `fields[]`: `type == "USER_APPROVE_QUOTE"` with `value` null.
4. `crud_action {"entityType":"BusinessRequest","action":"updateFields","id":<id>,"params":{"body":{"<field id>":"true"}}}`.
   Only ever send `"true"`: any other value **declines** the quote.
5. `crud_action {"entityType":"BusinessRequest","action":"traverse","id":<id>}`.
6. Read the status again. Usually it's now **Awaiting Deposit**: give the deposit details exactly
   (`cedar-transactions`, "One transaction"). Send from Balance goes straight to In Progress.

If `updateFields` or `traverse` fails because the step moved on (for example the quote expired),
read the status again and say what's possible; offer **Ask for New Quote**.

## Confirm Deposit (Awaiting Deposit)

1. Only once the user says they **have sent** the money. If they haven't, give the deposit details
   (exactly as returned, with the reference) and the exact amount to transfer, and stop.
2. Ask for a clear yes: "Confirm that you sent 10,850.00 USD to the deposit details above?"
3. `fields[]` entry with `type == "CLIENT_APPROVE_DEPOSIT"` → `updateFields` with `"true"` →
   `traverse`, as above.
4. The status moves to **In Progress**. Offer to add proof of deposit: it helps Cedar match the
   payment faster.

## Proof of deposit (In Progress)

The user gives the **Confirmation Code** of their bank transfer (the bank's reference for it).

1. `crud_create DepositConfirmation {confirmationNumber: "<code>", businessRequestId: <id>}`.
2. Several transfers? One proof per transfer.
3. **A document as proof** (a bank receipt): from Cedar MCP 1.26.0, when you have the file and can
   run a command, attach it to the proof's `confirmationDocument` (`references/api.md`, Attaching a
   file). Otherwise it's added in the Cedar app.

## Cancel Transaction

1. Possible while Pending, Awaiting Quote Approval, Awaiting Deposit, or (creator of a Collect)
   Awaiting Sender Approval. Otherwise explain it's too late, by status.
2. Ask for the **Cancellation Reason**, from the type's list in `references/glossary.md` (Send,
   Collect and Send from Balance share one list; Add to Balance has its own). "Other" needs a reason
   of 20 characters or less.
3. Show the app's acknowledgement and get a yes: "Canceling your transaction might result in higher
   fees / effective rate in the future. Cancel it?"
4. `crud_action {"entityType":"BusinessRequest","action":"cancel","id":<id>,"params":{"body":{"cancelReason":"<value>","reason":"<the label, or the user's text for Other>"}}}`.
5. If the reason was **Rate Too High**, offer a Rate Alert for the pair (`cedar-rate-alerts`).

## Resend Transaction / Ask for New Quote / Add Additional Funds

These make a **new** transaction from an old one's details. Nothing changes on the old one.

- Canceled or Expired Send / Send from Balance → **Resend Transaction** / **Ask for New Quote**:
  `cedar-send` with the same contact, Payout Account, amount, currencies, purpose and invoice.
- Canceled or Expired Collect → `cedar-collect`, same details and invoice.
- Add to Balance (Completed, Canceled or Expired) → **Add Additional Funds** / **Ask for New Quote**:
  `cedar-add-to-balance`.

Read the old details with `crud_show` on the type row (`targetId`). Run the full flow with a fresh
confirmation, and **never reuse the old quote**.

## Critical points

- Status and side decide what's possible.
- The quote and the deposit are confirmed only after a clear yes, and the deposit only once the money
  was actually sent.
- `"true"` approves; anything else declines.
- Deposit details exactly as returned, with the reference.
