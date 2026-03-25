# 🛑 MANDATORY CHECKLIST - DO NOT SKIP 🛑

**Before generating ANY code for the demo-gen-data pattern, you MUST complete this checklist:**

## Phase 0: Discovery (REQUIRED)

### ✅ Questions to Ask User

- [ ] **Q1: Source Object** - Which object contains the meeting notes?
      - Examples: Lead, Opportunity, Account, Custom__c
      - Answer: _________________

- [ ] **Q2: Source Field** - What is the exact field API name?
      - Examples: Meeting_Notes__c, Description, Comments__c
      - Answer: _________________

- [ ] **Q3: Context Record** - Should we retrieve a related Account or Contact?
      - Options: Yes (Account) / Yes (Contact) / No
      - Answer: _________________

- [ ] **Q4: Context Lookup** - [IF YES to Q3] What is the lookup field API name?
      - Examples: AccountId, ConvertedAccountId, Account__c, Contact__c
      - Answer: _________________

- [ ] **Q5: Output Objects** - Which objects should be created?
      - Examples: Task, Event, Opportunity, OpportunityLineItem
      - Answer: _________________

- [ ] **Q6: Date Constraints** - What are the temporal constraints for date fields?
      - CloseDate range (e.g., today + 30-90 days): _________________
      - ActivityDate range (e.g., today ± 30 days): _________________
      - Other date field constraints: _________________

- [ ] **Q7: Picklist Defaults** - What are the default values for required picklists?
      - StageName default (e.g., "Prospecting"): _________________
      - Priority default (e.g., "Normal"): _________________
      - Status default (e.g., "Not Started"): _________________
      - Other required picklists: _________________

### ✅ Validation Steps

- [ ] Validate source object exists in org (`sf sobject describe -s [Object]`)
- [ ] Validate source field exists in source object
- [ ] Validate context lookup field exists (if applicable)
- [ ] Validate all output objects exist in org
- [ ] **Identify ALL required fields for each output object** (nillable=false AND defaultedOnCreate=false)
- [ ] **Get valid picklist values** for required picklist fields
- [ ] **Identify date field constraints** (past/future, range)
- [ ] **Check for validation rules** that might block insertion
- [ ] Build JSON schema based on actual org metadata with proper constraints

### ✅ User Confirmation

- [ ] Summarize the plan back to the user
- [ ] Show input source (Object.Field)
- [ ] Show context retrieval (if applicable)
- [ ] Show output objects with relationships
- [ ] Wait for explicit "yes" or "proceed" from user

---

## 🚫 BLOCKERS - STOP if:

❌ User says "just use defaults" or "figure it out"
   → **RESPONSE:** "I need specific answers to ensure the pattern works correctly. Which object contains the meeting notes?"

❌ User provides incomplete information (only 3 out of 5 answers)
   → **RESPONSE:** "I still need answers to questions X and Y before I can generate the code."

❌ Validation fails (object doesn't exist, field not found)
   → **RESPONSE:** "I couldn't find [Object/Field] in the org. Can you verify the API name?"

---

## ✅ Ready to Proceed When:

✅ All required questions (1, 2, 5) answered
✅ All optional questions (3, 4, 6, 7) answered or explicitly declined
✅ All validation steps passed
✅ User confirmed "yes, proceed"

**ONLY THEN:** Proceed to Phase 1 - Generate PromptTemplate

## 📝 Important: GenAiPromptTemplate Format

**CRITICAL:** Use correct format to avoid deployment errors!

**Reference:** `~/.claude/skills/sf-ai-agentforce/references/prompt-templates.md`

**Correct Format:**
- ✅ File Extension: `[TemplateName].genAiPromptTemplate-meta.xml`
- ✅ Directory: `force-app/main/default/genAiPromptTemplates/`
- ✅ Root Element: `<GenAiPromptTemplate>`
- ✅ Version Identifier: Base64 SHA256 hash + `_1`

**Wrong Format (will fail):**
- ❌ File Extension: `.promptTemplate-meta.xml`
- ❌ Directory: `promptTemplates/`
- ❌ Root Element: `<PromptTemplate>`
- ❌ Version Identifier: Plain text like `"v1"`

This format IS deployable via Salesforce CLI when done correctly.

---

## Example Completed Checklist

```
✅ Q1: Source Object → Lead
✅ Q2: Source Field → Meeting_Notes__c
✅ Q3: Context Record → Yes, Account
✅ Q4: Context Lookup → ConvertedAccountId
✅ Q5: Output Objects → Task, Event, Opportunity
✅ Q6: Date Constraints:
   - CloseDate: Future date, +30-90 days from today
   - ActivityDate: Recent past or near future, ±30 days
✅ Q7: Picklist Defaults:
   - StageName: "Prospecting"
   - Priority: "Normal"
   - Status: "Not Started"

✅ Validated Lead exists
✅ Validated Meeting_Notes__c exists on Lead
✅ Validated ConvertedAccountId exists on Lead
✅ Validated Task, Event, Opportunity exist
✅ Identified ALL required fields:
   - Event: Subject, StartDateTime (maps to ActivityDateTime), DurationInMinutes
   - Opportunity: Name, StageName, CloseDate
   - Task: Subject (optional but recommended)
✅ Got picklist values:
   - StageName: ["Prospecting", "Qualification", "Proposal", "Negotiation", "Closed Won", "Closed Lost"]
   - Priority: ["High", "Normal", "Low"]
   - Status: ["Not Started", "In Progress", "Completed"]
✅ Checked validation rules: None blocking
✅ Built JSON schema with format, description, enum constraints
✅ User confirmed: "yes, proceed"

→ NOW SAFE TO GENERATE
```
