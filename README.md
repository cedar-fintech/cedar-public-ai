# Cedar for AI assistants

Connect an AI assistant, such as Claude, to your Cedar account and work with your business by
chatting with it: check your transactions and balance, get a quote, confirm a transaction, find a
payment confirmation, manage your contacts, payout accounts and rate alerts, and more.

This repo holds two things:

- **The Cedar connector**: the address your assistant connects to. You sign in with your own Cedar
  login, and the assistant can only do what your role in the business allows.
- **The Cedar skills**: instructions that teach the assistant how Cedar works, so it uses the same
  names as the Cedar app, asks you before it moves money, and explains problems in plain words.

## Connect Cedar

**Connector URL**

```
https://fe-server.service.cedar.money/mcp/api/v2/User
```

You also find it in the Cedar app, under **AI Assistant**.

1. In your AI assistant, open its settings and add a custom connector (sometimes called an MCP
   server or integration).
2. Paste the connector URL above and save.
3. When asked, sign in to Cedar, choose the business to connect and click **Allow**.

One connection works with one business. To work with another business, add the connector again and
choose that business.

**Claude (claude.ai, desktop and mobile apps):** Settings → Connectors → Add custom connector →
paste the URL → Connect.

**Claude Code:** the install script below adds the connector and the skills together. Or add only
the connector:

```bash
claude mcp add --transport http cedar https://fe-server.service.cedar.money/mcp/api/v2/User
```

Then run `/mcp` in Claude Code, choose `cedar` and sign in.

**Other assistants:** any assistant that supports remote MCP servers with sign-in (OAuth) can use
the same URL.

If you see "AI assistants are not enabled", connecting assistants isn't turned on for your business
yet. Contact Cedar support to turn it on.

## Install the skills

The skills work best with the connector, and the assistant follows them without you asking.

### Claude Code

macOS / Linux:

```bash
curl -fsSL https://raw.githubusercontent.com/cedar-fintech/cedar-public-ai/main/scripts/install.sh | bash
```

Windows (PowerShell):

```powershell
irm https://raw.githubusercontent.com/cedar-fintech/cedar-public-ai/main/scripts/install.ps1 | iex
```

This installs the `cedar` plugin, which brings both the skills and the connector. Or do it by hand:

```bash
claude plugin marketplace add cedar-fintech/cedar-public-ai
claude plugin install cedar@cedar-public-ai
```

### Claude (claude.ai, desktop)

Build a zip per skill and upload them in **Settings → Capabilities → Skills**. Upload `cedar.zip`
first: every other skill relies on it.

```bash
curl -fsSL https://raw.githubusercontent.com/cedar-fintech/cedar-public-ai/main/scripts/install.sh | bash -s -- --zip ./cedar-skills
```

### Other assistants

Copy the skills into the folder your assistant reads skills from:

```bash
curl -fsSL https://raw.githubusercontent.com/cedar-fintech/cedar-public-ai/main/scripts/install.sh | bash -s -- --skills-dir ~/path/to/skills
```

On Windows, download `scripts/install.ps1` and run `.\install.ps1 -SkillsDir <folder>` or
`.\install.ps1 -Zip <folder>`.

## What you can do

| Skill | What you can ask |
|---|---|
| `cedar` | The basics every other skill uses: your business, your role, Cedar's names, and how problems are explained |
| `cedar-transactions` | "What's waiting for me?", "Show my last Send transactions", "What's my balance?" |
| `cedar-fx-calculator` | "How much do I send for the recipient to get 10,000 EUR?", "What are the limits for Send?" |
| `cedar-send` | "Send 5,000 USD to Acme Ltd" (Send, and Send from Balance) |
| `cedar-collect` | "Collect 2,000 GBP from Acme Ltd" and get the payment link |
| `cedar-manage-transaction` | Confirm Transaction, Confirm Deposit, add proof of deposit, Cancel Transaction, Resend Transaction, Ask for New Quote |
| `cedar-approve-payment-request` | "Acme asked me to pay, approve it" |
| `cedar-add-to-balance` | "Add 10,000 USD to my balance" |
| `cedar-confirmations` | "Get me the Payment Confirmation for yesterday's transaction to Acme" |
| `cedar-rate-alerts` | "Tell me when USD/NGN goes above 1,600", list, pause or delete Rate Alerts |
| `cedar-contacts` | List, add or archive Contacts and see their Payout Accounts |
| `cedar-payout-accounts` | List, edit or archive your own Payout Accounts |
| `cedar-documents` | "What documents are missing?", "Is my passport approved?", "Why was my proof of address rejected?" |

Some things stay in the Cedar app: signing in and security, uploading verification documents (the
assistant can tell you which are missing and why), team members, and creating or switching a business. Attaching a file (the invoice for a new Send or
Collect, the sample invoice for a new bank account, a receipt as proof of deposit) works only when
your assistant can read the file and run commands, such as Claude Code; otherwise you attach it in
the app. The assistant tells you when you need the app.

## Safety

- The assistant acts as you, in the business you chose when you connected, and only within your role.
  A Viewer can look but not change anything.
- Before it creates a transaction, confirms a quote or a deposit, cancels a transaction or approves a
  payment request, the assistant restates the details and waits for your yes.
- You can remove the connector from your assistant at any time.

## For developers

```
.claude-plugin/marketplace.json          # the marketplace: one plugin, "cedar"
plugins/cedar/.claude-plugin/plugin.json
plugins/cedar/.mcp.json                  # the Cedar connector
plugins/cedar/skills/<skill>/SKILL.md    # one skill per task
plugins/cedar/skills/cedar/references/   # glossary, statuses, errors, API notes shared by every skill
scripts/install.sh, scripts/install.ps1
```

Each skill states the Cedar MCP version it needs ("Available from Cedar MCP X.Y.Z"), and
`references/api.md` gives the version of every tool, entity and action the skills use. The version
is the cedar-server release that added or last changed the item (cedar-server's
`src/test/resources/mcp/mcp-surface.txt`, the `[fe]` rows). At runtime the `cedar` skill reads the
environment's version from `whoami` (`cedarMcpVersion`) or `ping`, and treats anything newer as not
deployed there yet. When cedar-server changes an `[fe]` item, update the version here. The names in
`references/glossary.md` and `references/statuses.md` follow the Cedar app and are refreshed when the
app's labels change.

## License

MIT
