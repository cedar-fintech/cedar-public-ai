---
name: cedar-payout-accounts
description: List, edit or archive the Cedar business's own Payout Accounts (the bank accounts where its Collect payments arrive). Use for "what bank accounts do we have in Cedar", "fix the account number on our pending EUR account", "archive our old GBP account".
---

# Payout Accounts (the business's own)

Available from Cedar MCP 1.8.0. Adding a new account needs a sample invoice uploaded, from Cedar
MCP 1.26.0. Follow the `cedar` skill first.

Viewing works for every role. Editing and archiving needs the USER or ADMIN role.

These are the business's **own** accounts, where money from a Collect arrives. A contact's accounts
are in `cedar-contacts`.

## List

`crud_search BusinessExternalAccount` with `business.id = B`, `archived Equal false`. Show each as
**bank ••last 4 · currency · status · account holder**. Statuses: Pending (under review), Active,
Frozen, Closed. Only Active accounts can receive a Collect.

## Edit (only while Pending)

1. Only a **Pending** account can be edited. Once reviewed: "This account has already been reviewed
   and can no longer be edited. To use different details, add a new account."
2. The currency can never change.
3. Read the change back and confirm, then `crud_update BusinessExternalAccount <id>` with only the
   changed fields (`accountNumber`, `accountHolderName`, `bankName`, `swiftCode`, `iban`,
   `routingNumber`, `countryIso`, `address`, `city`, `zipCode`, ...).

## Archive

1. Check open Collect requests that pay into it (`crud_search ReceiveRequest` with
   `fromBusiness.id = B`, `toBusinessExternalAccount.id = <id>`, then their status). Warn if any are
   still open.
2. Confirm, then `crud_update BusinessExternalAccount <id> {"archived": true}`.

## Add a new account

Cedar needs a sample invoice with every new bank account. You can add one when the environment is
Cedar MCP 1.26.0 or later, the user gave you the invoice file, and you can run a command
(`references/api.md`, Attaching a file). Otherwise: "Adding a Payout Account needs a sample
invoice, and I can't upload it from here. You can add it in the Cedar app under Payout Accounts."

When it is possible: the same details, read-back and steps as in `cedar-contacts`, but with
`accountType: "COLLECTION"` and **no** `businessContactId`, so the account goes on the connected
business. A new account is Pending until Cedar reviews it.

## Critical points

- Only the connected business's accounts (`business.id = B`).
- Edit only while Pending; never the currency.
- Bank details are read back before saving.
