---
name: cedar-contacts
description: List, look up, add or archive the Cedar business's Contacts (the businesses it sends money to or collects from) and see each contact's Payout Accounts. Use for "who are my contacts", "add Acme Ltd as a contact", "what bank accounts do we have for Acme", "archive that contact".
---

# Contacts

Available from Cedar MCP 1.8.0 (country lookup from 1.12.0). Adding a bank account to a contact
needs file upload, which the Cedar connector doesn't offer yet. Follow the `cedar` skill first.

Viewing works for every role. Adding and archiving needs the USER or ADMIN role.

## List and look up

1. `crud_search BusinessContact` with `owner.id = B`, `archived Equal false` (include archived ones
   only if asked). Search by name with `targetBusiness.name Contains "<text>"`.
2. Show each as **name · status · country**. Status labels: Draft, Active, Pending, Rejected, Action
   Needed, In Review. Only **Active** contacts can be used for a Send or a Collect.
3. **A contact's Payout Accounts:** `crud_search BusinessExternalAccount` with
   `business.id = <the contact's targetBusiness.id>`, `archived Equal false`. Show each as
   **bank ••last 4 · currency · status** (Pending, Active, Frozen, Closed).

## Add a contact

1. Search first: if a contact with that name already exists, offer it instead.
2. Ask for the company details:
   - legal name (required)
   - company registration number (required)
   - country (required): turn it into the two-letter code with `crud_search Country`. If
     `isProhibited`, stop: "According to regulations, Cedar can't work with businesses in that
     country."
   - address, city (recommended)
   - industry and website (optional)
3. Confirm the details, then:
   `crud_action {"entityType":"BusinessContact","action":"createWithExternalAccount","params":{"body":{"ownerBusinessId": B, "createBusinessRO": {"name": "...", "localRegNumber": "...", "countryIso": "GB", "address": "...", "city": "..."}, "createBusinessContactRO": {}}}}`.
4. Tell the user: the contact is **under verification**, which usually takes 30 minutes to 1 hour.
   They'll be notified once it's approved, and can then send to it or collect from it.

## Add a bank account to a contact

Cedar needs a sample invoice with every new bank account. If `whoami.tools` has a file upload tool,
use it as described there. Otherwise: "Adding a bank account needs a sample invoice, and I can't
upload files yet. You can add it in the Cedar app, under Contacts."

When it is possible, collect and read back before saving: account holder name, bank name, account
number (letters and digits only), currency, SWIFT/BIC (required), IBAN (when the bank's country uses
IBAN), routing number (digits only, US), the bank's country and address. The account type for a
contact is `DISBURSEMENT`.

## Edit a contact

Not possible: "Please contact support to update contact details."

## Archive a contact

Confirm first ("Archive Acme Ltd? You won't see it in your contacts anymore."), then
`crud_update BusinessContact <id> {"archived": true}`. Unarchiving is the same with `false`.

## Critical points

- Only contacts of the connected business (`owner.id = B`).
- A new contact can't be used until it's Active.
- You can't add your own business as a contact.
- Read bank details back character by character before saving them.
