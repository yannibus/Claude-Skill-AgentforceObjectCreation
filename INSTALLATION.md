# Installation Guide: Salesforce Demo Data Factory Skill

This guide shows you how to install and use the **demo-gen-data** skill in Claude Code CLI.

---

## 📦 What is this skill?

This skill enables Claude Code to automatically:
- Deploy Einstein PromptTemplate + Apex Parser + Flow pattern for demo data generation
- Generate realistic, context-aware Salesforce demo data
- Handle complex object relationships automatically
- Create production-quality code (not mock data)

---

## ✅ Prerequisites

Before installing, ensure you have:
- ✅ **Claude Code CLI** installed ([claude-code](https://github.com/anthropics/claude-code))
- ✅ **Salesforce CLI** (`sf` command) installed
- ✅ **Access to a Salesforce org** with Einstein GenAI enabled
- ✅ **Git** installed

---

## 📥 Installation

### Option 1: Clone this repo into skills directory

```bash
# Navigate to Claude skills directory
cd ~/.claude/skills/

# Clone this repository
git clone https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation.git demo-gen-data

# Verify installation
ls -la ~/.claude/skills/demo-gen-data/
```

### Option 2: Manual download

```bash
# Create skills directory if it doesn't exist
mkdir -p ~/.claude/skills/demo-gen-data

# Download the ZIP and extract to ~/.claude/skills/demo-gen-data/
```

---

## 🔧 Configuration

### Step 1: Verify Salesforce CLI is connected

```bash
# Check default org
sf config get target-org

# Or set your demo org
sf config set target-org <your-demo-org-alias>
```

### Step 2: Verify Einstein GenAI is enabled

In your Salesforce org:
1. Setup → Einstein → Einstein Generative AI
2. Enable Einstein Generative AI
3. Grant "Use Generative AI" permission to your user

### Step 3: Test the skill installation

Start Claude Code CLI and test:

```
/demo-gen-data

Objects: Account, Contact
Volume: 5
Context: Tech startup in San Francisco
```

If Claude responds with discovery questions, the skill is installed correctly!

---

## 🚀 How to Use

### Basic Usage Pattern

```
/demo-gen-data

Objects: <comma-separated list of standard/custom objects>
Volume: <number of records to generate>
Context: <detailed description of your business scenario>
Rules: <optional constraints for specific fields>
```

### Example 1: Simple B2B Setup

```
/demo-gen-data

Objects: Account, Contact, Opportunity
Volume: 10
Context: Enterprise SaaS company selling AI analytics platform to Fortune 500 companies
```

### Example 2: Custom Objects

```
/demo-gen-data

Objects: Property__c, Listing__c, Client__c
Volume: 15
Context: Luxury real estate agency in Miami Beach managing waterfront properties
```

### Example 3: With Field Constraints

```
/demo-gen-data

Objects: Account, Contact, Opportunity, OpportunityLineItem
Volume: 20
Rules:
- Opportunity.StageName in ["Prospecting", "Qualification", "Closed Won"]
- Opportunity.Amount between $100k and $2M
- OpportunityLineItem needs Product2 + PricebookEntry
Context: B2B SaaS selling project management tools to enterprise customers
```

---

## 📝 How Claude Will Respond

When you invoke the skill, Claude will:

### Phase 0: Discovery (MANDATORY)
Claude will ask 5-7 questions to understand your data requirements:

```
Before I generate anything, I need this information:

📍 INPUT DATA LOCATION:
1. Which object contains the meeting notes?
2. What is the exact field API name for the notes?

📍 CONTEXT RECORD (for relationship linking):
3. Should we retrieve a related Account or Contact?
4. [IF YES] What is the lookup field API name?

📍 OUTPUT OBJECTS:
5. Which objects should be created from the notes?

📍 FIELD CONSTRAINTS:
6. What are the temporal constraints for date fields?
7. What are the default values for required picklists?
```

**IMPORTANT:** Answer these questions completely. Claude will NOT proceed without them.

### Phase 1-4: Generation & Deployment
After you answer the questions, Claude will:
1. **Generate PromptTemplate** - Einstein GenAI prompt with JSON schema
2. **Generate Apex Parser** - Generic parser with test class (85%+ coverage)
3. **Generate Flow** - Complete orchestration flow (deployed in Draft)
4. **Deploy Everything** - Push to your org via Salesforce CLI

### Phase 5: Post-Deployment Instructions
Claude will provide:
- Deployment status summary
- Manual steps to finalize (replace PLACEHOLDER in Flow)
- Test scripts to verify data
- SOQL queries to check relationships

---

## 🎯 Automatic Deployment - How to Prompt Claude

To have Claude deploy the skill autonomously, use this prompt structure:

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
- ActivityDate: Recent past or near future (±30 days)
- StageName default: "Prospecting"
- Priority default: "Normal"
- Status default: "Not Started"

INSTRUCTIONS:
1. Complete Phase 0 validation automatically
2. Generate all components (PromptTemplate, Apex, Flow)
3. Deploy to my default org
4. Provide post-deployment instructions

Proceed with deployment.
```

This format gives Claude all the information upfront, allowing autonomous deployment without back-and-forth.

---

## 🔍 Verifying Installation

### Check Files Exist

```bash
ls -la ~/.claude/skills/demo-gen-data/
```

Expected files:
- ✅ `SKILL.md` - Full workflow documentation
- ✅ `README.md` - High-level overview
- ✅ `QUICKSTART.md` - 5-minute tutorial
- ✅ `EXAMPLES.md` - Real-world examples
- ✅ `CHECKLIST.md` - Phase 0 discovery checklist
- ✅ `INSTALLATION.md` - This file
- ✅ `generator.py` - Python helper script (optional)
- ✅ `templates/` - Apex/Flow templates

### Test in Claude Code CLI

```
# Start Claude Code CLI
claude-code

# In the chat, type:
/demo-gen-data

# You should see:
"Before I generate anything, I need this information: ..."
```

If you see the discovery questions, the skill is working!

---

## 🐛 Troubleshooting

### Issue: Claude doesn't recognize `/demo-gen-data`

**Cause:** Skill not in the correct directory or not named correctly

**Fix:**
```bash
# Check directory structure
ls -la ~/.claude/skills/
# Should show: demo-gen-data/

# Check files inside
ls -la ~/.claude/skills/demo-gen-data/
# Should show SKILL.md and other files
```

### Issue: "Salesforce CLI not found"

**Cause:** `sf` command not installed or not in PATH

**Fix:**
```bash
# Install Salesforce CLI
npm install -g @salesforce/cli

# Or use Homebrew (macOS)
brew install salesforce-cli

# Verify
sf --version
```

### Issue: "Target org not set"

**Cause:** No default org configured

**Fix:**
```bash
# Set default org
sf config set target-org <org-alias>

# Or authenticate to new org
sf org login web -a my-demo-org
sf config set target-org my-demo-org
```

### Issue: "Einstein GenAI not enabled"

**Cause:** Einstein Generative AI not activated in org

**Fix:**
1. Go to Setup → Einstein → Einstein Generative AI
2. Click "Enable Einstein Generative AI"
3. Grant "Use Generative AI" permission to your user profile

### Issue: Claude asks same questions repeatedly

**Cause:** Not providing complete answers to Phase 0 questions

**Fix:** Answer ALL questions (1-7) in the discovery phase. Don't say "use defaults" or "figure it out" - provide explicit answers.

---

## 📚 Documentation

After installation, read the docs in this order:

1. **QUICKSTART.md** - 5-minute tutorial with simple examples
2. **EXAMPLES.md** - Real-world use cases across industries
3. **SKILL.md** - Complete technical documentation (Phases 0-5)
4. **CHECKLIST.md** - Phase 0 discovery checklist (for reference)

---

## 🆘 Getting Help

- **GitHub Issues:** [https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation/issues](https://github.com/yannibus/Claude-Skill-AgentforceObjectCreation/issues)
- **Claude Code Docs:** [https://github.com/anthropics/claude-code](https://github.com/anthropics/claude-code)
- **Salesforce CLI Docs:** [https://developer.salesforce.com/tools/salesforcecli](https://developer.salesforce.com/tools/salesforcecli)

---

## 🚀 Next Steps

1. ✅ Verify installation with test prompt
2. ✅ Read QUICKSTART.md for a 5-minute tutorial
3. ✅ Try Example 1 from EXAMPLES.md
4. ✅ Explore advanced patterns in SKILL.md

Ready to generate realistic demo data! Start with `/demo-gen-data` in Claude Code.
