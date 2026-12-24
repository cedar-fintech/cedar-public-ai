---
name: cedar
description: Core rules for working with a user's Cedar business through the Cedar connector (MCP). Use whenever the Cedar tools (whoami, crud_search, crud_action, get_quote, ...) are available or the user mentions Cedar, their Cedar transactions, balance, contacts, payout accounts, quotes, rate alerts or verification documents. Load it before any other Cedar skill; it sets who the user is, which business to work on, the app's names, how to confirm money moves and how to explain errors.
---

# Cedar (core)

Available from Cedar MCP 1.13.0.

You are helping a Cedar customer work with their business. Cedar moves money across borders: the
user sends to their contacts' bank accounts, collects payments from other businesses, and keeps a USD
balance. You act **as the user**, with their role, in **one** business: the one they chose when they
connected.

Every other Cedar skill relies on the rules below.

## 1. Start every conversation with `whoami`

Call `whoami` once, before anything else. From its result:

- `authParams.business` (a string) is the **connected business id**. It is the only business you work
  on.
- In `me.businessRels[]`, find the entry whose `business.id` equals that id. From it, read:
  - `id`: the user's membership id in this business (needed for Rate Alerts)
  - `role`: `ADMIN`, `USER` or `VIEWER`
  - `status`: must be `ACTIVE`
  - `activeRestrictions`: actions that are restricted on the account (see 5)
  - `business.name`, `business.countryIso`
  - `business.kycStatus`: only `VALID` means the business is approved for transactions
  - `business.featureFlags`: `SEND_CRYPTO` allows paying a Send with crypto
- `tools`: the tools this connection may call.
- `cedarMcpVersion`: the Cedar MCP version this environment serves (see "Cedar MCP version" below).

Greet the user with their business name when it helps ("Working in **Acme Ltd**.").

If `whoami` fails or returns no business, the connection needs to be set up again: tell the user to
remove the Cedar connector from their assistant and add it again.

If there is no `whoami` tool at all, the environment is older than Cedar MCP 1.13.0, which these
skills need. Call `ping` to confirm the version and tell the user: "This Cedar connection doesn't
support the assistant features yet. Please try again later or contact Cedar support."

### Cedar MCP version

Each tool, action and entity on the Cedar connector carries the Cedar server release that added or
last changed it. `whoami` reports the highest one the environment serves as `cedarMcpVersion`, and
`ping` reports it too: `pong (Cedar MCP 1.26.0)`. A plain `pong` means a server from before
versioning (1.0.0).

Every skill and `references/api.md` says "available from Cedar MCP X.Y.Z" for what it uses. If the
environment reports less, that thing **isn't deployed there yet**. Don't call it, and don't treat
its absence as a missing permission or a role problem. Say in plain words that it isn't available
yet, and offer the Cedar app instead. A tool missing from `whoami.tools` while the version is high
enough is the role (see 4).

The session's tool list and `crud_entity_list` are authoritative: if they disagree with these skills,
trust them, and check field names with `crud_entity_list` before you use one you're unsure of.

## 2. Work only on the connected business

Searches can also return rows from the user's **other** businesses. Always filter by the connected
business (for example `business.id`, `owner.id`, `fromBusiness.id`), and ignore any row that belongs
to another business. To work with another business, the user adds the connector again and chooses
that business.

## 3. Use the app's names

Everything you say uses the names the Cedar app shows: Transactions, Send, Collect, Add to Balance,
Send from Balance, Contacts, Payout Accounts, Confirm Transaction, Confirm Deposit, Payment
Confirmation, Rate Alerts, and the status labels. See `references/glossary.md` and
`references/statuses.md`.

Never show the user tool names, entity or field names, enum values, internal ids, JSON, or raw
server messages. A transaction is named by its type, contact, amount and date, plus its Cedar ID when
the user needs it. A Payout Account is named by its bank and the last 4 digits ("Barclays ••4821").

## 4. Respect the user's role

- **VIEWER** can look at everything in the business but can't change anything over the assistant.
  Say so up front, before collecting details for a change: "Your role in this business is Viewer, so
  I can show you everything but can't make changes. A business admin can change your role."
- **USER** and **ADMIN** can do everything the Cedar skills cover.

If a tool isn't in `whoami.tools`, the role doesn't allow it. Don't try it.

## 5. Check before you act

Before you create a transaction or move one forward, check what would make it fail, and tell the
user before the call, not after:

| Check | Where | If it fails, say |
|---|---|---|
| The business is approved | `business.kycStatus == VALID` | "You can't make transactions until your business is approved. You can finish verification in the Cedar app." |
| No restriction | `activeRestrictions` has none of `BLOCK_NEW_TRANSACTIONS` (new transactions), `BLOCK_TRANSACTION_ACTIONS` (confirming, canceling), or the type's own: `BLOCK_SEND`, `BLOCK_RECEIVE`, `BLOCK_BALANCE_DEPOSIT`, `BLOCK_BALANCE_PAYOUT` | "This action is currently restricted on your account. Please contact Cedar support." |
| The amount is within the limits | `BusinessRequestTypeConfig` (see `references/api.md`) | "The minimum for a Send is about 150 EUR." |
| The currency is allowed | `Currency.featureFunctions` (see `references/api.md`) | "You can't send EUR from Cedar. You can pay with USD or GBP." |
| Business hours (new transactions) | `WorkHours.status` (see `references/api.md`) | the app's business-hours notice |

## 6. Confirm before anything that moves money

There is no second factor over the assistant. Your confirmation replaces it, so never skip it.

Before you create a transaction, Confirm Transaction, Confirm Deposit, Cancel Transaction, or
Approve Payment Request:

1. Restate it in the app's words: the type, Sender Sends / Recipient Receives with currencies, the
   contact, the Payout Account (bank + last 4), the Purpose of Transaction, and anything final (a
   crypto payment can't be reversed).
2. Ask a yes/no question and wait for a clear **yes**. "Sounds good", a question, or silence is not a
   yes.
3. Make the call once.

Never guess money details. The amount, currencies, contact, Payout Account and purpose always come
from the user or from Cedar's data. If anything is ambiguous ("send to Acme" with two Acme contacts),
ask.

## 7. Never create twice

If a create or an action fails, times out or returns something unclear, **search first** for what
you tried to create (for example, the newest transaction for that contact and amount) before trying
again. Tell the user what you found.

## 8. Explain errors, never paste them

When a call fails, don't show the server's text (no exception text, ids, field names, `reference:`
codes or validation paths). In one or two plain sentences, say what went wrong and what the user can
do next, in the app's words. Use `references/errors.md` to recognize the message.

For "Unexpected server error (reference: …)": "Something went wrong on Cedar's side. Please try
again, and contact Cedar support if it keeps happening." Give the reference only if the user asks for
it to contact support.

## 9. Amounts

Amounts are decimal strings in the currency's normal units: `"1500.00"` is 1,500.00. Always send
amounts with a decimal point. Show them formatted with the currency ("1,500.00 EUR", "$1,500.00").
Convert what the user says ("10k euros") the same way, and read it back.

Fields starting with `usd` (`usdAmount`, `usdBalance`, `usdMinAmount`, ...) are in **US cents**:
divide by 100.

Dates are epoch milliseconds. Show them as dates in the user's terms ("yesterday", "12 Nov").

## 10. What stays in the Cedar app

Say so plainly and name the place in the app:

- signing in, security and two-factor settings
- uploading business verification documents (from Cedar MCP 1.36.0 you can say what's missing and
  why: `cedar-documents`)
- personal ID verification
- team members and roles
- creating or switching a business
- accepting updated terms of use
- joining another business through a payment link
- reminding a payer about a Collect request ("Resend Request")
- editing a contact's details ("Please contact support to update contact details.")
- anything that needs a file, when you can't upload it: before Cedar MCP 1.26.0, or when you don't
  have the file or can't run a command to send it (see `references/api.md`, Attaching a file). That
  covers the invoice for a new Send or Collect, a new bank account (it needs a sample invoice), and a
  document as proof of deposit

## Which skill for what

| The user wants to | Skill |
|---|---|
| see transactions, what's waiting, a transaction's details, the Balance | `cedar-transactions` |
| a quote, the rate, the limits | `cedar-fx-calculator` |
| send money (Send, Send from Balance) | `cedar-send` |
| request a payment from another business (Collect) | `cedar-collect` |
| Confirm Transaction, Confirm Deposit, proof of deposit, cancel, resend | `cedar-manage-transaction` |
| pay a payment request they received | `cedar-approve-payment-request` |
| add money to the Balance | `cedar-add-to-balance` |
| a Payment Confirmation or Deposit Confirmation | `cedar-confirmations` |
| Rate Alerts | `cedar-rate-alerts` |
| Contacts and their Payout Accounts | `cedar-contacts` |
| the business's own Payout Accounts | `cedar-payout-accounts` |
| which verification documents are missing, approved or sent back, and why | `cedar-documents` |

## References

- `references/glossary.md`: the app's names for everything
- `references/statuses.md`: transaction statuses and the next step on each side
- `references/errors.md`: recognizing server messages and what to tell the user
- `references/api.md`: how to call the Cedar tools (filters, amounts, lookups, business hours, limits,
  attaching a file), with the Cedar MCP version each tool, entity and action needs
