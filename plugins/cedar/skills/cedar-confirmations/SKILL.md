---
name: cedar-confirmations
description: Request, download or share a Cedar Payment Confirmation (proof the payout was made) or Deposit Confirmation for a transaction. Use for "get me the payment confirmation for the Acme transfer", "proof of payment", "send the deposit confirmation to my accountant".
---

# Payment Confirmation and Deposit Confirmation

Available from Cedar MCP 1.13.0. Follow the `cedar` skill first.

Needs the USER or ADMIN role (the download link is an action). For transactions the connected
business created.

## Which document

- **Payment Confirmation**: proof that Cedar paid the money out. For a **Completed** Send, Collect or
  Send from Balance. It's prepared on request.
- **Deposit Confirmation**: proof that Cedar received the deposit. Created automatically once the
  deposit is received (Send, Collect).

## Steps

1. Find the transaction (`crud_show BusinessRequest`, or search and confirm which one). It must have
   been created by the connected business (`business.id = B`). For a payment request your business
   paid, the confirmation isn't available through the assistant yet; the business that requested it
   can share it.
2. Look at its `documents[]` (or `crud_search BusinessRequestDocument` with
   `businessRequest.id = <id>`). Each has `type` (`PAYOUT_CONFIRMATION` = Payment Confirmation,
   `DEPOSIT_CONFIRMATION` = Deposit Confirmation) and `status` (`REQUESTED`, `PROCESSING`,
   `COMPLETED`).
3. **Payment Confirmation, none yet:** the transaction must be Completed. Then
   `crud_action {"entityType":"BusinessRequest","action":"requestPayoutConfirmation","id":<id>}`.
   Tell the user: "Your request for the Payment Confirmation has been received and is being
   processed. We'll be able to share it as soon as it's available." Don't wait in a loop: offer to
   check again later.
4. **Requested or Processing:** "It's still being prepared." Offer to check later.
5. **Completed:** get a link:
   `crud_action {"entityType":"BusinessRequestDocument","action":"shareUrl","id":<document id>}`.
   It returns the link as text.
   - Give the link, or download the file if you can fetch URLs and the user wants it.
   - Warn: "Anyone with this link can open the document until it expires, so share it only with
     people who should see it." If it has expired, get a new one.

## Critical points

- Request a Payment Confirmation only once, and only for a Completed transaction.
- Deposit Confirmations are never requested, only shared.
- The link opens without signing in: say so before sharing it.
