# Errors: recognize the message, explain it plainly

When a Cedar call fails, the tool returns a message (sometimes after a prefix such as "Create
failed: ", "Action failed: " or "Validation failed: "). **Never show it to the user.** Find the
pattern below, then tell the user, in one or two sentences, what went wrong and what they can do
next, in the app's words (see `glossary.md`). `{…}` in a pattern is a value that changes.

If several rows could match, use the most specific. If nothing matches, use the last section.

## Business, role and restrictions

| Message contains | Tell the user | Next step |
|---|---|---|
| `non-approved business`, `KYC not valid` | You can't make transactions until your business is approved. | Finish verification in the Cedar app |
| `are blocked:`, `Transaction actions are blocked`, `New transactions are blocked` | This action is currently restricted on your account. | Contact Cedar support |
| `Permission denied`, `insufficient grants`, `does not exist or cannot be` | Your role in this business doesn't allow this. | Ask a business admin |
| `No access to business`, `is not your own active membership` | That isn't available in the business you connected. | Offer to list what is |
| `This connection isn't bound to a business`, `connection is no longer valid` | Your Cedar connection has ended. | Remove the Cedar connector and add it again |
| `MCP is not enabled` | Connecting AI assistants isn't enabled for your business. | Contact Cedar support to turn it on |
| `Invalid or expired token`, `Missing bearer token` (or the connector says it's disconnected) | Your Cedar connection needs to sign in again. | Reconnect the Cedar connector |
| `contract agreement signed or outdated` | Cedar's terms of use were updated, and they need to be accepted before you can start a transaction. | Accept them in the Cedar app, then try again |

## Amounts and currencies

| Message contains | Tell the user | Next step |
|---|---|---|
| `under the minimum limit of {n} USD` | The amount is below the minimum for this transaction type. `{n}` is in **US cents**: the minimum is `{n}/100` USD; give it in the user's currency too. | Offer a valid amount |
| `exceeds the limit of {n} USD` | The amount is above the maximum for this transaction type (`{n}/100` USD, in **US cents**). | Offer a valid amount, or split it |
| `An amount and currency are required` | Please give an amount and a currency. | Ask for them |
| `must be greater than zero` | The amount must be more than zero. | Ask again |
| `Currency {X} is not supported here` | {X} can't be used for this kind of transaction. | Offer the currencies that can |
| `Paying with crypto currency {X} is not enabled` | Paying with {X} isn't enabled for your business. | Offer a regular currency, or contact support to enable crypto |
| `Country {XX} is prohibited` | According to regulations, this action to or from that country isn't allowed. | Contact Cedar support for more information |
| `not supported for country` | This type of transaction isn't available for that country. | — |

## Contacts and Payout Accounts

| Message contains | Tell the user | Next step |
|---|---|---|
| `toBusinessContact {…} not active`, `Business contact {…} is not active` | This contact is still being verified, so you can't send to or collect from them yet. Verification usually takes 30 minutes to 1 hour. | Check back later, or pick another contact |
| `toBusinessExternalAccount {…} not active or verified` | That Payout Account isn't active or verified yet. | Pick another account |
| `Business contact already exists` | You already have this contact. | Offer to use it |
| `cannot be connected to itself`, `same to/from business`, `cannot connect to its contact business` | You can't add or send to your own business. | — |
| `Business account already exists` | This Payout Account already exists. | Offer to use it |
| `can only be archived` | This account has already been reviewed and can no longer be edited. To use different details, add a new account. | Adding a new account is done in the Cedar app |
| `requires the following fields: {…}` | Some bank details are missing: name them in the app's words (`swiftCode` → SWIFT/BIC code). | Ask for them |
| `Fields [ {…} ] are required`, `Validation failed: {path}: {msg}` | Some details are missing or not valid. Name them in the app's words. | Ask for them |
| `does not have access to business contact`, `business does not match` | That Payout Account doesn't belong to this contact. | Offer the contact's accounts |
| `different isTest flags` | This contact can't be used with your business. | Contact Cedar support |

## Invoices

| Message contains | Tell the user | Next step |
|---|---|---|
| `Invoice does not match`, `invoice currency does not match` | The invoice doesn't match the Payout Account or the currency you chose. | Pick the matching account, or use another invoice |

## Transactions

| Message contains | Tell the user | Next step |
|---|---|---|
| `Failed to init automatic business request` | Cedar couldn't start this transaction yet. It was created, and Cedar's team will review it. | Show its status; don't create it again. If it stays Pending, contact Cedar support |
| `already started` | This transaction has already been started. | Show its status |
| `cannot be canceled` | This transaction can't be canceled at its current stage. | Show its status and what's possible |
| `quote rejected` | The quote was declined. | Offer Ask for New Quote |
| `Cannot update business request in step status`, `is not in progress` | This step isn't waiting for you anymore (for example the quote expired, or Cedar is already processing it). | Read the status again and say what's next |
| `cannot be set by` | That step is done by Cedar, not by you. | Show the status |
| `cannot be updated at` | This transaction can't be changed at its current stage. | Show its status |
| `is not completed` | That's only available once the transaction is Completed. | Show its status |
| `Payout confirmation already requested` | A Payment Confirmation was already requested for this transaction. | Check whether it's ready (`cedar-confirmations`) |
| `does not produce a` | This type of transaction doesn't have a Payment Confirmation. | — |
| `BusinessRequestDocument is not completed` | The confirmation is still being prepared. We'll be able to share it once it's ready. | Check back later |
| `does not have any attachments` | The confirmation isn't ready to download yet. | Check back later, or contact Cedar support |

## Rate Alerts

| Message contains | Tell the user | Next step |
|---|---|---|
| `Rate alert count limit reached` | Maximum alerts limit reached. If you want to add a new alert, please delete an existing one. | Offer to list them |

## Not found

| Message contains | Tell the user | Next step |
|---|---|---|
| `not found` (any entity) | I couldn't find that (transaction / contact / account / alert) in this business. | Offer to list what there is |

## Anything else

| Message | Tell the user | Next step |
|---|---|---|
| `Unexpected server error (reference: {ref})` | Something went wrong on Cedar's side. | Try again once. If it keeps happening, contact Cedar support. Give the reference only if the user asks for it for support |
| `Unknown action`, `Unknown tool`, `Cannot filter field` | (Your own mistake: don't tell the user.) | Check `crud_entity_list` and call it correctly |
| anything else | Something went wrong while doing that. | Say what you were trying to do, and offer to try again or to contact Cedar support |

After any failed create or action, check whether it happened anyway before you retry (core rule 7).
