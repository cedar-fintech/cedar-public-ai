---
name: cedar-documents
description: Tell the user which verification documents Cedar still needs from their business, for whom, and why a document was sent back, from the business's real Document Requests. Use for "what is missing?", "which documents exactly?", "is my passport approved?", "why was my proof of address rejected?", "what do I still have to upload for my director?".
---

# Verification documents

Available from Cedar MCP 1.36.0. Follow the `cedar` skill first.

Read only, for every role. Uploading a document stays in the Cedar app, on the **Documents** page.

On an environment below 1.36.0, say: "I can't see your documents from here yet. You can find
what's missing on the Documents page of the Cedar app."

## What to read

1. `crud_search KycDocumentRequest`, filtered by `business.id = B`, with `limit` 100. It returns
   every request in every status, including Approved ones (the app's Documents page hides those).
   An empty result means Cedar hasn't asked for any document: say so, it isn't an error.
2. If any request has `targetType` `BusinessMember`, `crud_search BusinessMember` with
   `business.id = B` to get each member's name and role (Director, Beneficial Owner).
   `targetInfo.displayName` already has the name, so you only need this for roles.

Each request has:

- `type`: the document, in the app's words (`references/glossary.md`, Verification documents).
  `subType`, when set, narrows it (show it in plain words).
- `isRequired`: a required document blocks verification; an optional one doesn't.
- `status`: where the request stands (see the table below).
- `dueDate`: when it's due, if Cedar set one.
- who it's for: `targetType` `Business` is the business itself; `BusinessMember` is a director
  or owner, named in `targetInfo.displayName`.
- `kycDocument`: the uploaded document, null until one is. It has `kycStatus`,
  `kycStatusReasonType` and `kycStatusReason` (why it was sent back), and `kycExpire` (when an
  approved document expires).

## Status

| `status` | Say | What the user does |
|---|---|---|
| `NEW` | **Missing** | Upload it in the app |
| `PENDING_REVIEW` | **Submitted**: Cedar is reviewing it | Nothing, wait |
| `ACTION_NEEDED` | **Action Needed**, with the reason | Upload a new one in the app |
| `REJECTED` | **Rejected**, with the reason | Upload a new one in the app, or contact Cedar support |
| `APPROVED` | **Approved** (and until when, from `kycExpire`, if set) | Nothing |
| `EXPIRED` | **Expired** | Upload a current one in the app |

## The reason a document was sent back

For Action Needed and Rejected, give the reason in the app's words: `kycStatusReasonType` →
`references/glossary.md`, Why a document was sent back, with its guideline (what to upload instead).
For `OTHER`, or when there's no `kycStatusReasonType`, use `kycStatusReason`, Cedar's own words to
the user: pass it on in plain sentences. If neither is set, say Cedar needs a new copy and that the
Documents page in the app has the details.

## Answering

- **"What is missing?"**: list what isn't Approved, required first, grouped by who it's for (the
  business, then each person by name). One line each: the document and its status, plus the reason
  for Action Needed or Rejected. End with where to upload: the Documents page in the Cedar app.
  If everything is Approved or Submitted, say nothing is missing.
- **"Is my passport approved?"**: find the request by its type (National ID / Passport, Driver's
  License / Passport, National ID) and, if there are several people, by `targetInfo.displayName`.
  If you can't tell which person the user means, ask.
- Don't list internal ids, field names or enum values (the `cedar` skill, section 3).

### Example

A director's ID was sent back as incomplete, and the Proof of Company Address isn't uploaded yet:

> Two documents still need your attention:
>
> **Acme Ltd**
> - Proof Of Company Address: **Missing**
>
> **John Smith** (Director)
> - National ID / Passport: **Action Needed**. The document is incomplete or cropped. Please upload
>   the full document: all pages, all four corners visible.
>
> You can upload both on the Documents page of the Cedar app.

## Critical points

- Don't say the business is approved because no document is missing: only
  `business.kycStatus == VALID` (from `whoami`) means it is.
- Never offer to upload a verification document over the assistant: it isn't available yet.
- Name a person by the name in `targetInfo` or `BusinessMember`. Don't bring up their personal
  details (ID number, date of birth, address, email, phone) unless the user asks for them.
