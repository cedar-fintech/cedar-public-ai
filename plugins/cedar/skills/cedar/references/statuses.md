# Transaction statuses and what the user can do next

Use the transaction's `clientStatus`, never its raw `status`. A `clientStatus` is `<Type>_<STATE>`,
e.g. `OnOff_AWAITING_DEPOSIT`. Show the label, never the value.

## Labels

| State (any type) | Label |
|---|---|
| `PENDING` | Pending |
| `AWAITING_QUOTE_APPROVAL` | Awaiting Quote Approval |
| `AWAITING_DEPOSIT` | Awaiting Deposit |
| `IN_PROGRESS` | In Progress |
| `COMPLETED` | Completed |
| `CANCELED` | Canceled |
| `EXPIRED` | Expired |
| `Receive_AWAITING_CUSTOMER_APPROVAL` | Awaiting Sender Approval |

Type prefixes: `OnOff` = Send, `Receive` = Collect, `BalanceDeposit` = Add to Balance,
`BalancePayout` = Send from Balance. Send from Balance has no Awaiting Deposit: it is paid from the
Balance. `NONE` means no status yet: say "Pending".

## Which side is the user on

- **Creator:** the transaction's business is the connected business. The user started it.
- **Payer of a Collect:** the transaction's target business is the connected business, and its type
  is Collect. Another business asked the user's business to pay.

Always search both sides, or Collect requests the user has to pay are missed.

## What the user can do

| State | Creator | Payer of a Collect |
|---|---|---|
| Pending | Cancel Transaction | — |
| Awaiting Quote Approval | Confirm Transaction (Send, Add to Balance, Send from Balance), Cancel Transaction | Confirm Transaction |
| Awaiting Deposit | Confirm Deposit (Send, Add to Balance), Cancel Transaction | Confirm Deposit |
| In Progress | Add proof of deposit (Send, Add to Balance) | Add proof of deposit |
| Completed | Payment Confirmation (Send, Collect, Send from Balance); Add to Balance: Add Additional Funds | — (the confirmation isn't available to the payer through the assistant yet) |
| Canceled / Expired | Resend Transaction / Ask for New Quote | — |
| Awaiting Sender Approval (Collect) | Cancel Transaction; reminding the payer is done in the app (Resend Request) | Approve Payment Request |

Offer only what this table allows. Anything else fails.

Flag the ones that wait on the user: Awaiting Quote Approval, Awaiting Deposit, and, for the payer,
Awaiting Sender Approval.

## What each state means, in the app's words

- **Pending:** "Your details are received and under review. You'll get a quote by email within
  minutes."
- **Awaiting Quote Approval:** the quote is ready. Confirm it promptly: delays in approval may affect
  the rate and push back the transfer date.
- **Awaiting Deposit:** the quote is confirmed. Transfer the exact amount shown to the deposit
  details. Any deviation could result in the transaction being canceled. Then Confirm Deposit.
- **In Progress:** Cedar received the deposit (or it is on its way) and is paying it out.
- **Completed:** the money has been paid out.
- **Canceled / Expired:** nothing more happens. The user can start it again (Resend Transaction or
  Ask for New Quote).
- **Awaiting Sender Approval:** the business asked to pay hasn't approved yet. If they don't approve,
  the payment doesn't go through.
