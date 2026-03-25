# Claude Skill: Salesforce Agentforce Object Creation

**Autonomous deployment of Einstein PromptTemplate + Apex Parser + Flow pattern for realistic Salesforce demo data generation.**

Built for Salesforce Solution Engineers to create production-quality demos in minutes.

---

## 🎯 What This Does

This Claude Code skill enables you to:
- ✅ **Generate realistic demo data** using Einstein GenAI (not "Test Account 1", "Test Account 2")
- ✅ **Deploy complete patterns** (PromptTemplate + Apex + Flow) automatically
- ✅ **Handle complex relationships** (Account → Contact → Opportunity → OpportunityLineItem)
- ✅ **Work with any objects** (standard or custom)
- ✅ **Save hours of manual data entry** for customer demos

---

## ⚡ Quick Example

```
/demo-gen-data

Objects: Account, Contact, Opportunity
Volume: 10
Context: Enterprise SaaS company selling AI analytics to Fortune 500
```

**Claude generates:**
- Einstein PromptTemplate with JSON schema
- Generic Apex Parser (handles any object dynamically)
- Autolaunched Flow orchestrator
- Deploys everything to your org
- Creates 10 realistic Accounts + Contacts + Opportunities

**Result:** Production-quality demo data with proper relationships, realistic names, industries, deal sizes, etc.

---

## 📦 Installation

### Prerequisites
- [Claude Code CLI](https://github.com/anthropics/claude-code) installed
- Salesforce CLI (`sf`) installed
- Access to a Salesforce org with Einstein GenAI enabled

### Install the Skill

```bash
# Clone into Claude skills directory
cd ~/.claude/skills/
git clone https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation.git demo-gen-data

# Verify installation
ls -la ~/.claude/skills/demo-gen-data/
```

**Full installation guide:** [INSTALLATION.md](./INSTALLATION.md)

---

## 🚀 Usage

### Basic Pattern

```
/demo-gen-data

Objects: <standard or custom objects>
Volume: <number of records>
Context: <business scenario description>
```

### Example 1: B2B SaaS Sales Pipeline

```
/demo-gen-data

Objects: Account, Contact, Opportunity, OpportunityLineItem
Volume: 25
Context: B2B SaaS company selling AI project management platform to Fortune 500.
Average deal size $500k. Sales cycle 6-9 months. Target industries: Finance, Healthcare, Technology.
```

### Example 2: Healthcare Provider Network

```
/demo-gen-data

Objects: Account, Contact, Case
Volume: 40
Rules:
- Account.Type = "Healthcare Provider"
- Case.Priority in ["High", "Medium", "Low"]
Context: Medical device company supporting cardiology equipment in major hospitals.
```

### Example 3: Custom Objects (Real Estate)

```
/demo-gen-data

Objects: Property__c, Listing__c, Client__c
Volume: 30
Context: Luxury real estate agency in Miami Beach managing waterfront properties.
```

**More examples:** [EXAMPLES.md](./EXAMPLES.md)

---

## 📚 Documentation

| File | Description |
|------|-------------|
| [INSTALLATION.md](./INSTALLATION.md) | Complete installation guide |
| [QUICKSTART.md](./QUICKSTART.md) | 5-minute tutorial |
| [EXAMPLES.md](./EXAMPLES.md) | Real-world use cases across industries |
| [SKILL.md](./SKILL.md) | Full technical documentation (Phases 0-5) |
| [CHECKLIST.md](./CHECKLIST.md) | Phase 0 discovery checklist |

---

## 🎬 How It Works

### Phase 0: Discovery (Automatic)
Claude asks 5-7 questions to understand your requirements:
- Which object contains the input data?
- What fields should be populated?
- What relationships should be created?
- What constraints apply to date/picklist fields?

### Phase 1-4: Generation & Deployment
Claude generates and deploys:
1. **Einstein PromptTemplate** - Defines JSON schema for your objects
2. **Apex Parser** - Generic parser with dynamic field mapping (85%+ test coverage)
3. **Autolaunched Flow** - Complete orchestration with loops, assignments, record creation
4. **Deployment** - Pushes everything to your org via Salesforce CLI

### Phase 5: Finalization (1 minute manual step)
Open the Flow in Flow Builder and replace the PLACEHOLDER element with the deployed PromptTemplate action. Activate the Flow.

**Why manual?** Flow metadata XML cannot contain Action references to PromptTemplates - they must be configured in the UI.

---

## 🌟 Key Features

✅ **Generic & Reusable** - Works with ANY Salesforce object (standard or custom)
✅ **Relationship-Aware** - Automatically handles lookups and master-detail relationships
✅ **Temporal Grounding** - Dates relative to current date (no 2024 dates in 2026!)
✅ **Governor-Safe** - Uses bulk DML operations
✅ **Production-Quality** - Includes test classes with 85%+ coverage
✅ **Context-Aware** - LLM understands your industry and generates realistic data
✅ **Flexible** - Supports custom fields, picklists, validation rules

---

## 🔥 Advanced Usage

### Autonomous Deployment

To have Claude deploy without interactive questions, provide all information upfront:

```
Deploy the demo-gen-data pattern for the following setup:

SOURCE:
- Object: Lead
- Field: Meeting_Notes__c

CONTEXT:
- Retrieve: Account via ConvertedAccountId

OUTPUT:
- Objects: Task, Event, Opportunity

CONSTRAINTS:
- CloseDate: Future date (+30 to +90 days)
- StageName default: "Prospecting"

Proceed with deployment.
```

### Multi-Level Hierarchies

```
Objects: Account, Contact, Opportunity, OpportunityLineItem
```

Claude automatically:
- Creates Accounts first
- Links Contacts to Accounts
- Links Opportunities to Accounts
- Links OpportunityLineItems to Opportunities

### Custom Field Mapping

The Apex parser handles ANY custom field dynamically:
- Text, Number, Date, DateTime, Picklist
- Lookups (via `Ref` pattern in JSON)
- Formula fields (skipped automatically)

---

## 🧪 Testing

After deployment, verify with SOQL:

```sql
-- Check Accounts
SELECT Id, Name, Industry, AnnualRevenue
FROM Account
ORDER BY CreatedDate DESC
LIMIT 10

-- Check Contacts linked to Accounts
SELECT Id, FirstName, LastName, Account.Name, Title
FROM Contact
WHERE AccountId != null
ORDER BY CreatedDate DESC
LIMIT 10

-- Check Opportunities linked to Accounts
SELECT Id, Name, StageName, Amount, Account.Name
FROM Opportunity
WHERE AccountId != null
ORDER BY CreatedDate DESC
LIMIT 10
```

Expected results:
- ✅ Diverse, realistic company names
- ✅ Proper job titles (VP, Director, C-level)
- ✅ Varied industries, deal sizes, stages
- ✅ All relationships correctly linked

---

## 🛠️ Architecture

```
Input Record (e.g., Lead with Meeting_Notes__c)
    ↓
Autolaunched Flow (orchestrator)
    ↓
Get Record: Retrieve source record + context (Account/Contact)
    ↓
Einstein PromptTemplate: Generate JSON with temporal grounding
    {
      "tasks": [...],
      "events": [...],
      "opportunities": [...]
    }
    ↓
Apex Parser: Parse JSON → Return SObject collections
    - Handles date formats (YYYY-MM-DD, ISO 8601)
    - Dynamic field mapping
    - Returns List<Task>, List<Event>, List<Opportunity>
    ↓
Flow Loops: Set relationships (WhoId, AccountId, OwnerId) → Create Records
```

**Key Design Principles:**
- Flow governs orchestration (not Apex)
- Apex only parses JSON and returns collections
- No DML in Apex (Flow handles all inserts)
- Generic pattern works with any objects

---

## 🐛 Troubleshooting

### "Object not found in org"
Check spelling: `Account` not `Accounts`, `Product__c` not `Product`

### "Required field missing"
Add to Rules: `Opportunity.StageName = "Prospecting"`

### "References not linking"
List objects in dependency order: `Account, Contact, Opportunity` (not `Opportunity, Contact, Account`)

### "Deployment failed"
Check validation rules in org that might block insertion

**Full troubleshooting guide:** [INSTALLATION.md](./INSTALLATION.md#-troubleshooting)

---

## 📊 Use Cases

- **Sales Demos** - Create realistic sales pipelines for prospect demos
- **Training** - Generate training data for Salesforce admin courses
- **Testing** - Build test data sets for QA environments
- **Prototyping** - Quickly populate sandboxes for feature development
- **Customer POCs** - Create industry-specific data for proof-of-concepts

---

## 🚦 Roadmap

- [ ] Support for record types
- [ ] Attachment/ContentVersion generation
- [ ] Multi-currency support
- [ ] Geolocation data (Lat/Long)
- [ ] Time series data (historical records)
- [ ] Batch mode (1000+ records via Batch Apex)

---

## 🤝 Contributing

Contributions welcome! Open an issue or submit a PR:
- **Issues:** [https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation/issues](https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation/issues)
- **Pull Requests:** Follow existing code style, include tests

---

## 📄 License

MIT License - Use for demos, learning, and experimentation.

**Important:** This is for demo/sandbox orgs only. Do not use in production.

---

## 🙏 Credits

Built by Salesforce Solution Engineers for Solution Engineers.

Powered by:
- [Claude Code CLI](https://github.com/anthropics/claude-code) by Anthropic
- [Salesforce CLI](https://developer.salesforce.com/tools/salesforcecli)
- Einstein Generative AI

---

## 📞 Support

- **Documentation:** See [INSTALLATION.md](./INSTALLATION.md) and [SKILL.md](./SKILL.md)
- **GitHub Issues:** [Report bugs or request features](https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation/issues)
- **Claude Code Help:** [https://github.com/anthropics/claude-code](https://github.com/anthropics/claude-code)

---

## 🚀 Get Started

```bash
# 1. Install the skill
cd ~/.claude/skills/
git clone https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation.git demo-gen-data

# 2. Start Claude Code
claude-code

# 3. Try it out
/demo-gen-data

Objects: Account, Contact
Volume: 5
Context: Tech startup in San Francisco
```

**Next:** Read [QUICKSTART.md](./QUICKSTART.md) for a 5-minute tutorial.

---

Made with ☁️ by Salesforce Solution Engineers
