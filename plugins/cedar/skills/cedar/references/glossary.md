# Glossary: the Cedar app's names

Everything you say to the user uses the name the Cedar app shows. The left column is what you see in
tool results and must never be shown to the user. If the user says another word ("beneficiary",
"wire", "payee", "remittance"), understand it, and answer with the app's term.

Source: the Cedar app's English labels. Refresh this file when the app's labels change.

## Things

| In the API (never shown) | Say this |
|---|---|
| BusinessRequest, request, transfer | **Transaction** (the list is **Transactions**) |
| `ONRAMP_OFFRAMP`, OnRampOffRampRequest | **Send** |
| `RECEIVE`, ReceiveRequest | **Collect** (the screen is **Collect Payment**; "Collect From", "Collect Amount") |
| `BALANCE_DEPOSIT`, BalanceDepositRequest | **Add to Balance** (the transaction type label is "Add / Balance") |
| `BALANCE_PAYOUT`, BalancePayoutRequest | **Send from Balance** (the transaction type label is "Send / Balance") |
| BusinessBalance | **Balance**. Balances are currently only supported in USD |
| pricing, quote calculator, `get_quote` | **FX Calculator**; a result is a **quote** |
| BusinessContact | **Contact** / **Contacts** |
| BusinessExternalAccount | **Payout Account** / **Payout Accounts** (the user's own, or a contact's) |
| BusinessInvoice | **Invoice** ("Invoice Number", "Invoice Amount") |
| `purpose` | **Purpose of Transaction** |
| `toAmount` on a Send | **Recipient Receives** (or "Recipient gets") |
| `serviceAmount`, the amount the sender pays | **Sender Sends**; on Add to Balance, **Total to Deposit** |
| `serviceRate` | **Service Rate** |
| approving the quote (`USER_APPROVE_QUOTE`) | **Confirm Transaction** |
| confirming the deposit (`CLIENT_APPROVE_DEPOSIT`) | **Confirm Deposit** |
| DepositConfirmation | **proof of deposit**, with a **Confirmation Code** |
| `cancel` | **Cancel Transaction**, with a **Cancellation Reason** |
| making a new transaction from an old one | **Resend Transaction**, **Ask for New Quote**, **Add Additional Funds** |
| `customerApproval` (the payer of a Collect approves) | **Approve Payment Request** ("Review & Approve") |
| `PAYOUT_CONFIRMATION` document | **Payment Confirmation** ("Request / Download / Share Payment Confirmation") |
| `DEPOSIT_CONFIRMATION` document | **Deposit Confirmation** |
| the Collect deeplink | the **payment link** ("Share this link with {business} to initiate payment") |
| RateAlert | **Rate Alert** / **Rate Alerts** |
| the transaction id shown in the app | **Cedar ID** |
| Business, merchant | **your business** (never "merchant") |
| `kycStatus`, verification | "your business is approved" / "your business isn't approved yet" |
| restrictions (`BLOCK_*`) | "this action is restricted on your account" |
| feature flags, grants, roles | plain words: "your role in this business doesn't allow this" |
| working hours (`WorkHours`) | **business hours**, **business day**, **non-working day** |

## Transaction types (the app's type labels)

| Type | Label in lists | Name of the flow |
|---|---|---|
| `ONRAMP_OFFRAMP` | Send | Send |
| `RECEIVE` | Collect | Collect Payment |
| `BALANCE_DEPOSIT` | Add / Balance | Add to Balance |
| `BALANCE_PAYOUT` | Send / Balance | Send from Balance |

## Purpose of Transaction

| Value | Label |
|---|---|
| `GOODS_PURCHASED` | Goods Purchased |
| `PAYMENT_OF_GOODS` | Payment Of Goods |
| `PAYMENT_OF_SERVICES` | Payment Of Services |
| `OTHER_SERVICES` | Other Services |


## Contact status

Draft, Active, Pending, Rejected, Action Needed, In Review. Only an **Active** contact can be used
for a Send or a Collect.

## Payout Account status

Pending, Active, Frozen, Closed. Only a Pending account can be edited. Closed and Frozen accounts
can't be used.

## Rate Alerts

| Value | Label |
|---|---|
| type `RATE` | $ Value |
| type `PERCENTAGE` | % Percentage |
| operation `UP` | or above |
| operation `DOWN` | or below |

## Cancellation Reason

Send, Collect and Send from Balance:

| Value | Label |
|---|---|
| `WRONG_PAYMENT_AMOUNT` | Wrong Payment Amount |
| `WRONG_RECIPIENT` | Wrong Recipient |
| `INCORRECT_INVOICE_DETAILS` | Invoice - Incorrect Details |
| `RATE_TOO_HIGH` | Rate Too High |
| `OTHER` | Other |

Add to Balance:

| Value | Label |
|---|---|
| `WRONG_PAYMENT_AMOUNT` | Wrong Funding Amount |
| `RATE_TOO_HIGH` | Rate Too High |
| `OTHER` | Other |

The invoice reason can be more specific. Offer these when the user says what's wrong with the
invoice (value → label):

| Value | Label |
|---|---|
| `INCORRECT_INVOICE_UNIT_PRICE` | Invoice - Incorrect unit price: Price per item/service does not match |
| `INCORRECT_INVOICE_QUANTITY` | Invoice - Incorrect quantity: Billed quantity differs from delivered/approved quantity |
| `INCORRECT_INVOICE_DUPLICATE_CHARGES` | Invoice - Duplicate charges: Same item or service billed more than once |
| `INCORRECT_INVOICE_DISCOUNTS` | Invoice - Missing or incorrect discounts: Contract or promotional discounts not applied |
| `INCORRECT_INVOICE_CURRENCY_MISMATCH` | Invoice - Currency mismatch: Invoiced in the wrong currency or incorrect exchange rate applied |
| `INCORRECT_INVOICE_ROUNDING_ERRORS` | Invoice - Rounding errors: Rounding leads to an incorrect total |
| `INCORRECT_INVOICE_PAYMENT_TERMS_NOT_APPLIED` | Invoice - Payment terms not applied: Prior payment or advance note not applied |
| `INCORRECT_INVOICE_DATE_FORMAT` | Invoice - Wrong date format: Date formatting error |
| `INCORRECT_INVOICE_DATE` | Invoice - Wrong date: Invoice is older than 180 days |
| `INCORRECT_INVOICE_SWIFT_BIC_CODE` | Invoice - Incorrect SWIFT/BIC code: Banking details error |
| `INCORRECT_INVOICE_IBAN_ACCOUNT_NUMBER` | Invoice - Incorrect IBAN / account number: Payment details error |
| `INCORRECT_INVOICE_MISSING_INVOICE_NUMBER` | Invoice - Missing invoice number: Mandatory field missing |
| `INCORRECT_INVOICE_SUPPLIER_NAME_MISMATCH` | Invoice - Supplier name mismatch: Beneficiary data issue |
| `INCORRECT_INVOICE_BENEFICIARY` | Invoice - Incorrect beneficiary: Invoice does not match the contact or the Payout Account |

"Other" needs a short reason, 20 characters or less.

## Verification documents

From Cedar MCP 1.36.0 (the `cedar-documents` skill). The app's page is **Documents**.

| In the API (never shown) | Say this |
|---|---|
| KycDocumentRequest | a **document** Cedar needs (a document request) |
| BusinessMember | a **director** or **beneficial owner**, by name |
| `DIRECTOR`, `BENEFICIAL_OWNER` | **Director**, **Beneficial Owner** |

Document request status:

| `status` | Say |
|---|---|
| `NEW` | **Missing** |
| `PENDING_REVIEW` | **Submitted** |
| `ACTION_NEEDED` | **Action Needed** |
| `APPROVED` | **Approved** |
| `REJECTED` | **Rejected** |
| `EXPIRED` | **Expired** |

Document types:

| `type` | Say |
|---|---|
| `LEGAL_FORMATION_DOCUMENTS` | Certificate of Incorporation |
| `PROOF_OF_COMPANY_ADDRESS` | Proof Of Company Address |
| `PASSPORT_OF_BENEFICIAL_OWNERS` | National ID / Passport |
| `MEMORANDUM_AND_ARTICLES_OF_ASSOCIATION` | Memorandum of Association |
| `SHAREHOLDING_CHART` | Shareholding Chart |
| `SOURCE_OF_FUNDS` | Source Of Funds |
| `BUSINESS_LICENSES_AND_PERMITS` | Business Licenses And Permits |
| `PROOF_OF_ADDRESS` | Proof Of Address |
| `CORPORATE_CHARTER_AND_BYLAWS` | Corporate Charter And Bylaws |
| `DIRECTORS_CAC` | Directors CAC |
| `DRIVERS_LICENSE_PASSPORT` | Driver's License / Passport |
| `NATIONAL_ID` | National ID |
| `SELFIE` | Selfie |
| `SELFIE_VIDEO` | Selfie Video |
| `INVOICE_SAMPLE` | Invoice Sample |
| `SERVICE_AGREEMENT_BILL_OF_LADING` | Service Agreement / Bill of Lading |
| `DIRECTORS_RESOLUTION` | Directors Resolution |
| `MEETING_NOTES` | Meeting Notes |
| `OFFICE_SPACE_PHOTOS` | Office Space Photos |
| `RISK_ASSESSMENT` | Risk Assessment |
| `AIPRISE_REPORT` | Company Report |
| `PERIODIC_REVIEW` | Periodic Review |
| `RFI` | Request For Information |
| `SUPPORTING_DOCUMENTS` | Supporting Documents |
| `OTHER` | Other (use `subType` if set) |

## Why a document was sent back

The reason (`kycStatusReasonType`) and what to upload instead, as the app shows them. For `OTHER`,
the document's `kycStatusReason` says it.

| `kycStatusReasonType` | Reason | What to upload instead |
|---|---|---|
| `BLACK_AND_WHITE_COPY` | The document is a black and white copy. | Please upload a clear colour copy of the original document. |
| `INCOMPLETE` | The document is incomplete or cropped. | Please upload the full document: all pages, all four corners visible. |
| `NAME_MISMATCH` | The name on the document doesn't match. | Please upload a document showing the exact legal name. |
| `NAME_MISSING` | The document doesn't show the name. | Please upload a document from the last three months showing the legal name and address. |
| `OUTDATED` | The document is outdated. | Please upload a utility bill, bank statement or lease agreement from the last three months showing the legal name and address. |
| `DOCUMENT_EXPIRED` | The document has expired. | Please upload a valid, unexpired document. |
| `NOT_DATED` | The document is not dated. | Please upload a signed copy showing the date of signing. |
| `NOT_SIGNED` | The document is not signed. | Please upload a copy signed by an authorised signatory. |
| `NO_OPERATIONAL_ACTIVITY` | The document doesn't show operational activity. | Please upload a bank statement showing transactions from the last three months. |
| `OTHER` | `kycStatusReason`, in plain sentences | |

## Identifiers

- Never show internal ids, entity names or field names.
- Name a transaction by its type, contact, amount and date, plus its **Cedar ID** when the user needs
  to quote it (for example to support).
- Name a Payout Account by bank name and the last 4 digits of the account number ("Barclays ••4821").
- Name a contact by its business name.
