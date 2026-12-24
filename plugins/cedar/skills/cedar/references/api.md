# Calling the Cedar tools

Instructions for you, the assistant. Nothing here is shown to the user.

"From" is the Cedar MCP version that added the item or last changed it (`whoami.cedarMcpVersion`,
or `ping`). On an environment that reports less, the item isn't deployed there yet: don't call it
(see the `cedar` skill, "Cedar MCP version"). Checked against cedar-server's MCP surface at Cedar MCP
1.36.0.

## The tools

| Tool | Use | Who | From |
|---|---|---|---|
| `ping` | health check, and the environment's Cedar MCP version | everyone | 1.1.0 |
| `whoami` | who the user is, the connected business, role, restrictions, `cedarMcpVersion` | everyone | 1.13.0 |
| `get_server_time` | the current time (`epochMillis`), for business hours | everyone | 1.8.0 |
| `get_quote` | a quote for an amount and a currency pair | everyone | 1.13.1 |
| `crud_entity_list` | the fields an entity has, for search, create and update, and its file fields | everyone | 1.8.0 |
| `crud_search`, `crud_show`, `crud_count` | read rows | everyone | 1.8.0 |
| `crud_aggregate` | totals and counts grouped by a field | everyone | 1.14.0 |
| `crud_create`, `crud_update`, `crud_delete` | change rows | USER, ADMIN | 1.8.0 |
| `crud_action` | run an action (confirm, cancel, start, business hours, share link, ...) | USER, ADMIN | 1.8.0 |
| `create_media_file_upload_token`, `get_media_file_upload_token_status` | attach a file (see Attaching a file) | USER, ADMIN | 1.26.0 |

1.8.0 is when the Cedar connector for businesses opened; the generic tools are older. A VIEWER has
no `crud_action`, so a VIEWER can't check business hours or get a share link either.

## Entities you use

| Entity | App name | Operations | From |
|---|---|---|---|
| `BusinessRequest` | Transaction (any type) | search, show | 1.8.0 |
| `OnRampOffRampRequest` | Send | search, show, create | 1.8.0 |
| `BalancePayoutRequest` | Send from Balance | search, show, create | 1.8.0 |
| `BalanceDepositRequest` | Add to Balance | search, show, create | 1.8.0 |
| `ReceiveRequest` | Collect | search, show, create | 1.8.0 |
| `BusinessInvoice` | Invoice | search, show, create; file field `attachments` | 1.8.0 |
| `BusinessContact` | Contact | search, show, create, update (archive only) | 1.8.0 |
| `BusinessExternalAccount` | Payout Account | search, show, create, update | 1.8.0 |
| `BusinessBalance` | Balance | search, show | 1.8.0 |
| `Currency` | currencies | search, show | 1.8.0 |
| `Business` | the user's businesses | search, show | 1.8.0 |
| `RateAlert` | Rate Alert | search, show, create, update, delete | 1.8.0 |
| `Country` | countries | search, show | 1.12.0 |
| `WorkHours` | business hours | action `status` only | 1.12.0 |
| `BusinessRequestTypeConfig` | limits | search, show | 1.13.0 |
| `DepositConfirmation` | proof of deposit | search, show, create; file field `confirmationDocument` | 1.13.0 |
| `BusinessRequestDocument` | Payment / Deposit Confirmation | search, show | 1.13.0 |
| `KycDocumentRequest` | a verification document Cedar needs (Documents page) | search, show | 1.36.0 |
| `BusinessMember` | the business's directors and beneficial owners (name, roles, ownership) | search, show | 1.36.0 |

No other entity is on the Cedar connector. Uploading to a file field needs Cedar MCP 1.26.0.

## Actions you use

| Action | Use | From |
|---|---|---|
| `BusinessRequest.updateFields` | answer a waiting step (approve the quote, confirm the deposit) | 1.8.0 |
| `BusinessRequest.cancel` | Cancel Transaction | 1.8.0 |
| `BusinessContact.createWithExternalAccount` | add a contact (and optionally its account) | 1.8.0 |
| `BusinessRequest.init` | start a new transaction | 1.10.0 |
| `BusinessRequest.traverse` | move on after `updateFields` | 1.10.0 |
| `WorkHours.status` | today's business hours | 1.12.0 |
| `BusinessRequest.requestPayoutConfirmation` | ask for the Payment Confirmation | 1.13.0 |
| `BusinessRequestDocument.shareUrl` | a download link for a confirmation | 1.13.0 |
| `ReceiveRequest.customerApproval` | approve a payment request as the payer | 1.13.0 |

## Searching

```json
{
  "entityType": "BusinessRequest",
  "filter": { "filterFields": [
    { "operation": "Or", "children": [
      { "fieldName": "business.id",       "operation": "Equal", "values": [42] },
      { "fieldName": "targetBusiness.id", "operation": "Equal", "values": [42] }
    ]},
    { "fieldName": "type", "operation": "In", "values": ["ONRAMP_OFFRAMP", "RECEIVE"] }
  ]},
  "orders": [{ "by": "id", "descending": true }],
  "limit": 25
}
```

- Top-level `filterFields` are combined with AND. `Or`, `And` and `Not` take `children`.
- Operations: `Equal`, `NotEqual`, `In`, `NotIn`, `GreaterThan`, `GreaterEqual`, `LowerThan`,
  `LowerEqual`, `Between`, `Contains`, `EqualIgnoreCase`, `IsNull`, `IsNotNull`.
- Field names are dot paths on the entity (`business.id`, `toBusinessContact.id`), not the names in
  the result. If unsure, call `crud_entity_list` for the entity.
- The result is `{returned, start, hasMore, results}`. Use `start` to page, `crud_count` for a total.
- Dates in filters are epoch milliseconds.
- Don't filter on amount fields (their stored form isn't the displayed one). Filter on `usdAmount`
  (US cents) instead, or filter after reading.

Filters for the connected business (`B` = its id):

| Entity | Filter |
|---|---|
| `BusinessRequest` | `business.id = B` OR `targetBusiness.id = B` |
| `OnRampOffRampRequest`, `BalancePayoutRequest`, `ReceiveRequest` (mine) | `fromBusiness.id = B` |
| `ReceiveRequest` (I have to pay) | `toBusiness.id = B` |
| `BalanceDepositRequest`, `BusinessBalance`, `BusinessExternalAccount` (mine) | `business.id = B` |
| `BusinessContact` | `owner.id = B` |
| `BusinessInvoice` | `creatorBusiness.id = B` |
| `RateAlert` | `userBusinessRel.id = <membership id from whoami>` |
| `DepositConfirmation`, `BusinessRequestDocument` | `businessRequest.id = <transaction>` |
| `KycDocumentRequest`, `BusinessMember` | `business.id = B` |

## Creating, updating, actions

- `crud_create {entityType, data}` returns the saved row.
- **Never send the business in a create.** Cedar always creates it in the connected business: the
  Send's or Collect's sender, the Add to Balance's business, the Invoice's creator, the Contact's
  owner, your own Payout Account's business and the Rate Alert's member. Keys such as
  `fromBusinessId`, `businessId`, `creatorBusinessId`, `ownerBusinessId` or `userBusinessRelId` are
  ignored, so don't send them. A contact's Payout Account is created with `businessContactId`
  instead (see `cedar-contacts`).
- `crud_update {entityType, id, data}` changes only the keys you send.
- `crud_action {entityType, action, id?, params?}`:
  - `id` is the row the action works on (leave it out for `WorkHours.status` and
    `createWithExternalAccount`)
  - a request body goes in `params.body`
  - other parameters go in `params` by name, e.g. `params.countryIso`

Example: `{"entityType":"BusinessRequest","action":"cancel","id":987,"params":{"body":{"cancelReason":"RATE_TOO_HIGH","reason":"Rate Too High"}}}`

## Amounts

- Amount fields (`toAmount`, `fromAmount`, `amount`, `balance`, `serviceAmount`, ...) are decimal
  strings in normal units: `"1500.5"` = 1,500.50. **Send them with a decimal point**, e.g. `"1500.00"`
  (a long number without a point can be misread).
- Round to the currency's `decimalPlaces` before you send.
- Fields starting with `usd` are integers in US cents.
- `currency.lastRate` is how many units of that currency make 1 USD.

## The Cedar ID

A transaction's `id` (on `BusinessRequest`) is what the app shows as **Cedar ID**. Each transaction
also has a type row (Send, Collect, ...): `BusinessRequest.targetId` is that row's id, and the type
row's `businessRequest` is the transaction. Use the transaction id for `init`, `updateFields`,
`traverse`, `cancel` and `requestPayoutConfirmation`; use the Collect row's id for
`customerApproval`.

## Attaching a file

From Cedar MCP 1.26.0, for USER and ADMIN. A tool call can't carry a file, so you open an upload
window and send the file with a command:

1. Only start if you **have the file** (the user gave it to you in this conversation, or it's on the
   machine you run commands on) **and can run a command** such as `curl`. Otherwise don't create
   anything for it: say the file is attached in the Cedar app, and where.
2. Create the row the file belongs to (for example the Invoice), then
   `create_media_file_upload_token {"entityType":"BusinessInvoice","id":<invoice id>,"fieldName":"attachments"}`.
   The file fields are the ones in the entity table above.
3. The result has the upload URL, the header for the token, the allowed file types, the size limit
   (10 MB a request) and a ready `curl` command. Run it with the real file path. The token stays
   open about 15 minutes, for up to 20 files.
4. `get_media_file_upload_token_status {"tokenId":<tokenId>}` lists the files that arrived. Tell the
   user the file is attached, by its name.

Never show the token to the user, never put it in a URL, and don't give the user the result's
`pageUrl`: that upload page isn't available.

## Currencies

`crud_search Currency` with no `isActive` filter: Currency has no such field, and filtering on it
fails the whole search. Each currency has `id`, `name`, `symbol`,
`decimalPlaces`, `currencyType` (`FIAT` or `CRYPTO`), `lastRate`, and `featureFunctions`, which say
where it can be used:

| Use | Paying side | Receiving side |
|---|---|---|
| Send | `SEND_FROM` (FIAT only, unless the business has `SEND_CRYPTO`) | `SEND_TO` |
| Collect | (the payer pays in their own currency) | `RECEIVE_TO` |
| Add to Balance | `BALANCE_DEPOSIT_FROM` (FIAT only) | `BALANCE_DEPOSIT_TO` (USD) |
| Send from Balance | `BALANCE_DEPOSIT_TO` (the Balance currency, USD) | `BALANCE_PAYOUT_TO` |

Offer only currencies allowed for that use. Never show ids; show the symbol and name.

## Countries

`crud_search Country` with `name Contains "<text>"` or `iso2 Equal "XX"` gives `iso2`, `name`,
`phonePrefix` and `isProhibited`. Use it to turn a country name into its two-letter code. If
`isProhibited` is true, tell the user up front: "Regulations don't allow Cedar to work with
businesses or accounts in that country."

## Limits

`crud_search BusinessRequestTypeConfig` returns one row per transaction `type` with `usdMinAmount`
and `usdMaxAmount` in US cents (by default 10000 = $100 and 500000000 = $5,000,000). The limit
applies to what the recipient gets. To show it in a currency: `usdCents / 100 * currency.lastRate`,
rounded sensibly ("about 92 EUR"). Check the amount before you create a transaction.

## Business hours

Before you create a Send, Send from Balance, Collect or Add to Balance:

1. `crud_action {"entityType":"WorkHours","action":"status","params":{"countryIso":"<business countryIso>"}}`.
   Always pass the business's `countryIso`: without it Cedar guesses the country from the
   assistant's own location.
2. `get_server_time` → the current UTC hour, `H = floor(epochMillis / 3600000) % 24`.
3. The result has `h0` … `h23`, one per **UTC** hour, each `OPEN`, `CLOSING_SOON` or `CLOSED`.

| Situation | Tell the user (the app's words) |
|---|---|
| every hour is `CLOSED` | **Non-Working Day Notification**: "It's currently a non-working day at Cedar. Please note that transactions initiated today will be processed on the next business day." |
| `h<H>` is `CLOSED` | **Business Day Has Ended**: "Our business hours have ended for today. Any transactions you initiate now will be processed on the next business day." |
| `h<H>` is `CLOSING_SOON` | **Almost Time to Wrap Up!**: "You are about to start a transaction close to the end of the business day. Deposits received after {time} might be processed only on the following day with a new effective rate." {time} is the first `CLOSED` hour after now, shown in the user's time zone if you know it, else in UTC |
| `h<H>` is `OPEN` | nothing |

It's a notice, not a block. Mention it with the confirmation and go on if the user agrees. If the
user is a VIEWER or the call fails, skip it.

## Transactions: fields you need

`BusinessRequest` (search/show):
- `id` (Cedar ID), `type`, `targetId` (the type row), `clientStatus`, `status`
- `amount` + `currency`: what the recipient gets; `fromAmount` + `fromCurrency`: what the payer
  pays, once quoted; `quoteServiceRate`
- `business` (who created it), `targetBusiness` (the other side, for a Collect the payer)
- `creationTime`, `expiryDate`
- `fields[]`: steps waiting for the user. Each has `id`, `type` (`USER_APPROVE_QUOTE` or
  `CLIENT_APPROVE_DEPOSIT`) and `value` (null while it waits)
- `documents[]`: Payment and Deposit Confirmations, each with `id`, `type`, `status`

Type rows (`OnRampOffRampRequest`, `ReceiveRequest`, `BalanceDepositRequest`, `BalancePayoutRequest`)
add:
- `toAmount`, `fromAmount`, `toCurrency`, `fromCurrency`, `purpose`
- `toBusinessContact`, `toBusinessExternalAccount` (bank + account number)
- deposit details: `depositTargetBankName`, `depositTargetAccountNumber`,
  `depositTargetNameOnAccount`, `depositTargetBankAddress`, `depositTargetReference`
- Collect: `message`, `deeplink.linkUrl` (the payment link)

Statuses: see `statuses.md`.

## Verification documents: fields you need

From Cedar MCP 1.36.0, read only (the `cedar-documents` skill).

`KycDocumentRequest` (search/show), one row per document Cedar asks for, in every status:
- `type`, `subType`, `isRequired`, `status`, `dueDate`
- `targetType` (`Business` or `BusinessMember`), `targetId`, `targetInfo.displayName`: who the
  document is for
- `kycDocument`: null until a document is uploaded, else `kycStatus`, `kycStatusReasonType`,
  `kycStatusReason`, `kycExpire`

`BusinessMember` (search/show): `firstName`, `middleName`, `lastName`, `roles` (`DIRECTOR`,
`BENEFICIAL_OWNER`), `ownershipPercentage`, plus the member's personal details as the app holds them.
A request with `targetType` `BusinessMember` is for the member whose `id` is its `targetId`.

`kycDocument.attachments` lists the uploaded files by name, with no download link. Uploading stays in
the Cedar app.
