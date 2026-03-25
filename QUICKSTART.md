# Quick Start: demo-gen-data

Get up and running with generative demo data in 5 minutes.

---

## ⚡ 30-Second Test

```
/demo-gen-data

Objects: Account, Contact
Volume: 5
Context: Tech startup in San Francisco
```

That's it! Claude will:
1. Validate objects exist in your org
2. Generate PromptTemplate + Apex + Flow
3. Deploy everything
4. Create 5 Accounts + 5 Contacts with realistic data

---

## 🎯 Your First Real Demo

Let's build a **B2B SaaS sales pipeline**:

### Step 1: Invoke the skill
```
/demo-gen-data

Objects: Account, Contact, Opportunity
Volume: 10
Rules:
- Opportunity.StageName in ["Prospecting", "Qualification", "Closed Won"]
- Contact.Title must be executive-level (VP, Director, C-level)
Context: Enterprise software company selling AI analytics platform to Fortune 1000 companies. Average deal size $500k. Sales cycle 6-9 months. Target industries: Finance, Healthcare, Technology.
```

### Step 2: Wait for generation (~60 seconds)
Claude will:
- ✅ Describe Account, Contact, Opportunity in your org
- ✅ Build JSON schema with relationships
- ✅ Generate PromptTemplate XML
- ✅ Copy Apex parser + test class
- ✅ Deploy to your org
- ✅ Show deployment status

### Step 3: View the Flow
Navigate to:
```
Setup → Flows → DataFactory_Orchestrator
```

### Step 4: Run the Flow
1. Click **Run**
2. Enter prompt:
   ```
   Generate 10 enterprise accounts with VPs and Directors,
   plus high-value opportunities in various sales stages.
   ```
3. Click **Next**
4. Wait for Einstein to generate JSON
5. See results: "✓ Created 10 Accounts, 10 Contacts, 10 Opportunities"

---

## 📊 Verify Your Data

### SOQL Check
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

### Expected Results
- ✅ 10 diverse company names (no "Test Account 1", "Test Account 2")
- ✅ Realistic industries (Technology, Financial Services, Healthcare...)
- ✅ Contacts have proper titles (VP of Engineering, Director of Analytics...)
- ✅ Opportunities link to correct Accounts
- ✅ Opportunity amounts vary ($300k-$800k range)

---

## 🔥 Advanced: 3-Level Hierarchy

Now let's add OpportunityLineItems:

```
/demo-gen-data

Objects: Account, Contact, Opportunity, OpportunityLineItem
Volume: 5
Rules:
- Opportunity.Pricebook2Id = "Standard Price Book"
- OpportunityLineItem needs Product2 (use "Analytics Platform - Enterprise")
- OpportunityLineItem.Quantity between 10 and 100
Context: Enterprise customers buying annual licenses for analytics platform. Pricing model: per-user licensing. Include multi-year contracts (1-3 years).
```

**What happens:**
1. Creates 5 Accounts
2. Creates 5 Contacts (linked to Accounts)
3. Creates 5 Opportunities (linked to Accounts)
4. Creates 5-15 OpportunityLineItems (linked to Opportunities)

**Relationship chain:** Account ← Opportunity ← OpportunityLineItem

---

## 🛠️ Common Patterns

### Pattern 1: Customer Support
```
Objects: Account, Contact, Case
Volume: 15
Context: SaaS company handling technical support tickets
```

### Pattern 2: Marketing Campaigns
```
Objects: Account, Contact, Campaign, CampaignMember
Volume: 20
Context: B2B marketing agency running email campaigns
```

### Pattern 3: Service Delivery
```
Objects: Account, Contact, Contract, Asset
Volume: 10
Context: MSP managing IT equipment and service contracts
```

### Pattern 4: Retail with Custom Objects
```
Objects: Account, Product__c, Order__c, OrderItem__c
Volume: 25
Context: eCommerce fashion brand selling to Gen Z customers
```

---

## ⚙️ Configuration

### Change Target Org
The skill uses your default org. To change:
```bash
sf config set target-org my-demo-org
```

### Adjust Volume
```
Volume: 50  # Creates 50 records per object
```

Default is 5 if not specified.

### Add Specific Rules
```
Rules:
- Field__c must be in ["Value1", "Value2"]
- NumericField__c between 100 and 500
- DateField__c = today + 30 days
- Related__c links to Parent__c
```

---

## 🚨 Troubleshooting

### "Object not found in org"
**Cause:** Typo or object doesn't exist
**Fix:** Check spelling: `Account` not `Accounts`, `Product__c` not `Product`

### "Required field missing"
**Cause:** Object has required fields not filled
**Fix:** Add to Rules:
```
Rules:
- RequiredField__c = "Default Value"
```

### "Deployment failed"
**Cause:** Apex test coverage < 75%
**Fix:** The included test class should provide 85%+. If not, check for custom validation rules blocking inserts.

### "No records created"
**Cause:** JSON parsing error or validation rules
**Fix:**
1. Check debug logs in org
2. Simplify context prompt
3. Check validation rules on objects

### "References not linking"
**Cause:** Parent object wasn't created first
**Fix:** List objects in dependency order:
- ✅ `Account, Contact, Opportunity`
- ❌ `Opportunity, Contact, Account`

---

## 📚 Learn More

- **Full Documentation:** See [SKILL.md](SKILL.md)
- **Real Examples:** See [EXAMPLES.md](EXAMPLES.md)
- **API Reference:** See [README.md](README.md)

---

## 🎬 Demo Script (5 min)

**Use this for customer demos:**

1. **Setup (1 min)**
   ```
   "Let me show you how we can generate realistic demo data
   in seconds using Einstein GenAI..."
   ```

2. **Invoke skill (30 sec)**
   ```
   /demo-gen-data
   Objects: Account, Contact, Opportunity
   Volume: 10
   Context: [describe customer's industry]
   ```

3. **Show deployment (1 min)**
   - Point out: "Claude generated the PromptTemplate, Apex, and Flow"
   - Emphasize: "This is production-quality code, not mock data"

4. **Run the Flow (2 min)**
   - Navigate to Flow
   - Enter contextual prompt
   - Show Einstein generating JSON in real-time
   - Display results: "✓ 30 records created"

5. **Verify data (1 min)**
   - Open Account list view
   - Show realistic company names, industries
   - Open Contact: "Look, executive titles, proper job functions"
   - Open Opportunity: "Deal sizes match industry standards"

6. **Close (30 sec)**
   ```
   "You can regenerate with different contexts in seconds.
   Perfect for creating tailored demos for each prospect."
   ```

---

## 🚀 Next Steps

Now that you've mastered basic data generation:

1. **Try custom objects** — Use your own schema
2. **Increase volume** — Generate 100+ records
3. **Add complexity** — 4-5 level hierarchies
4. **Automate** — Convert Flow to Scheduled Flow (daily refresh)
5. **Extend** — Modify Apex parser for custom logic
6. **Share** — Package and deploy to multiple orgs

---

## 💡 Pro Tips

✅ **Start small** — Test with 5 records before scaling to 100
✅ **Be specific** — More context = better data quality
✅ **Check relationships** — Verify parent-child links with SOQL
✅ **Iterate** — Regenerate with tweaked prompts until perfect
✅ **Document** — Save your best prompts for reuse

---

Ready to generate realistic demo data? Run `/demo-gen-data` now!