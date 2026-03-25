# demo-gen-data

**Deploy Generative Data Factory Pattern** — Scaffold and deploy the PromptTemplate + Apex Parser + Flow pattern for demo data generation.

**⚠️ READ CHECKLIST.md FIRST ⚠️** - Do NOT generate anything until you complete Phase 0 Discovery.

## Trigger

- User says "deploy data factory pattern", "scaffold demo data generator", "set up generative data pattern"
- User mentions "PromptTemplate + JSON + Apex parser + Flow"
- User wants to deploy the infrastructure (not generate data directly)

## ⚠️ CRITICAL RULE - READ THIS FIRST ⚠️

**🛑 STOP - DO NOT GENERATE ANYTHING UNTIL YOU HAVE ALL ANSWERS 🛑**

When this skill is triggered, you MUST:

1. **IMMEDIATELY pause and ask the Phase 0 Discovery Questions**
2. **DO NOT write any code, DO NOT create any files, DO NOT deploy anything**
3. **WAIT for the user to answer ALL questions**
4. **ONLY AFTER all answers are provided, proceed to Phase 1**

**Why this is critical:**
- Without knowing where the input data is, the Flow will fail
- Without knowing the context object, relationships will be broken
- Assumptions lead to deployment failures and wasted time

**If the user says "just generate it" or "use defaults":**
- Push back and insist on getting the answers first
- Explain that the pattern CANNOT work without this information

## What this skill does

**This skill DEPLOYS THE PATTERN, it does NOT generate data.**

Given a list of Salesforce objects, this skill creates and deploys:

1. **PromptTemplate** (GenAiPromptTemplate-meta.xml) with JSON schema for specified objects
2. **Apex Parser** (DataFactoryParser.cls + test class) - parses JSON and creates records
3. **Flow Orchestrator** (DataFactory_Orchestrator.flow-meta.xml) - Screen Flow UI
4. **Deployment** - Pushes all components to the org

**After deployment**, you manually launch the Flow and enter different prompts to generate data on-demand.

## Pattern

```
Record ID (e.g., Lead, Opportunity, Account)
    ↓
AUTOLAUNCHED FLOW (orchestrator)
    ↓
Get Record: Retrieve source record with meeting notes field
    ↓
Assignment: Extract meeting notes + context record ID (e.g., AccountId)
    ↓
Decision: Has context record?
    ├─ Yes → Get Record: Retrieve Account/Contact for enrichment
    └─ No  → Continue
    ↓
Action: Call PromptTemplate (with meeting notes + context) → JSON output
    ↓
Action: Call Apex Parser → Parse JSON → Return SObject collections to Flow
    ↓
Loop: Create Task records (with WhatId = AccountId for relationship)
Loop: Create Event records (with WhoId/WhatId = AccountId)
Loop: Create Opportunity records (with AccountId = context Account)
Loop: Create OpportunityLineItem records
    ↓
Output: Summary (tasksCreated, eventsCreated, etc.)
```

**Key points:**
- Flow governs everything. Apex only parses JSON and returns collections.
- **Context linking:** Tasks/Events/Opportunities are automatically linked to the Account/Contact via WhatId/WhoId/AccountId
- **Enrichment:** Retrieved Account/Contact data can be included in PromptTemplate for better context
- **Flexibility:** Works with any source object (Lead, Opportunity, Custom__c) as long as it has the notes field

## Input format

The user provides:
- **Objects**: List of Salesforce objects (standard or custom)
- **CustomFields**: (Optional) Specific custom fields to include

Example:
```
Objects: Task, Event, Opportunity, Property__c, Listing__c

CustomFields:
- Property__c: Address__c, City__c, Price__c, Bedrooms__c
- Listing__c: Status__c, ListDate__c, AgentNotes__c
- Opportunity: Industry__c, Budget__c
```

If `CustomFields` not specified, the skill auto-detects all custom fields from the org.

## Workflow

### Phase 0: Discovery & Validation

**🔴 MANDATORY - DO NOT SKIP THIS PHASE 🔴**

#### Step 1: Ask Discovery Questions (REQUIRED)

Present these questions to the user in a clear, numbered list:

```
Before I generate anything, I need this information:

📍 INPUT DATA LOCATION:
1. Which object contains the meeting notes?
   Examples: Lead, Opportunity, Account, Custom__c

2. What is the exact field API name for the notes?
   Examples: Meeting_Notes__c, Description, Comments__c

📍 CONTEXT RECORD (for relationship linking):
3. Should we retrieve a related Account or Contact?
   - Yes → Specify which one (Account or Contact)
   - No → Generated records will not be linked to any context

4. [IF YES to #3] What is the lookup field API name?
   Examples: AccountId, ConvertedAccountId, Account__c, Contact__c

📍 OUTPUT OBJECTS:
5. Which objects should be created from the notes?
   Examples: Task, Event, Opportunity, OpportunityLineItem

📍 FIELD CONSTRAINTS:
6. What are the temporal constraints for date fields?
   - CloseDate: Must be future? Range (e.g., +30-90 days)?
   - ActivityDate: Past or future? Range (e.g., ±30 days)?

7. What are the default values for required picklists?
   - StageName: Default value? (e.g., "Prospecting")
   - Priority: Default value? (e.g., "Normal")
   - Other required fields with specific constraints?
```

#### Step 2: Wait for User Response (REQUIRED)

**DO NOT PROCEED until the user provides answers to questions 1, 2, and 5 at minimum.**

Questions 3-4 are optional but recommended for relationship linking.

#### Step 3: Validate Answers

Once you have the answers:

- ✅ **Validate source object exists**: `sf sobject describe -s [SourceObject] -o [orgAlias]`
- ✅ **Validate source field exists**: Check field list from describe
- ✅ **Validate context field exists** (if applicable): Check lookup field in source object
- ✅ **Validate output objects exist**: Describe each output object
- ✅ **Identify ALL required fields**: For each output object, run:
  ```bash
  sf sobject describe -s [ObjectName] -o [orgAlias] --json | \
    jq -r '.result.fields[] | select(.createable == true and .nillable == false and .defaultedOnCreate == false) | "\(.name) (\(.type))"'
  ```
- ✅ **Get picklist values**: For required picklist fields, extract valid values
- ✅ **Check validation rules**: Identify any validation rules that might block insertion
- ✅ **Build JSON schema**: Create schema with proper types, formats, descriptions, and constraints

#### Step 4: Confirm with User

Before generating, summarize back to the user:

```
Got it! Here's what I'll create:

📥 INPUT: [SourceObject].[FieldName]
🔗 CONTEXT: Will retrieve [Account/Contact] via [LookupField]
📤 OUTPUT: [List of objects with required fields]

The Flow will:
1. Get the [SourceObject] record by ID
2. Extract the notes from [FieldName]
3. Retrieve [Context] record for enrichment
4. Call PromptTemplate with notes + context
5. Parse JSON and create [Objects] with relationships

Proceed? (yes/no)
```

**Only after user confirms "yes", proceed to Phase 1.**

#### Example Interaction:

```
Claude: "Before I generate anything, I need this information:

📍 INPUT DATA LOCATION:
1. Which object contains the meeting notes?
2. What is the exact field API name for the notes?

📍 CONTEXT RECORD:
3. Should we retrieve a related Account or Contact?
4. [IF YES] What is the lookup field API name?

📍 OUTPUT OBJECTS:
5. Which objects should be created from the notes?"

User: "1. Lead
2. Meeting_Notes__c
3. Yes, Account
4. ConvertedAccountId
5. Task, Event, Opportunity"

Claude: "Got it! Here's what I'll create:

📥 INPUT: Lead.Meeting_Notes__c
🔗 CONTEXT: Will retrieve Account via ConvertedAccountId
📤 OUTPUT: Task, Event, Opportunity (with required fields)

The Flow will:
1. Get the Lead record by ID
2. Extract the notes from Meeting_Notes__c
3. Retrieve Account record for enrichment
4. Call PromptTemplate with notes + Account context
5. Parse JSON and create Task, Event, Opportunity linked to Account

Proceed? (yes/no)"

User: "yes"

Claude: [NOW proceed to Phase 1 - Generate PromptTemplate]
```

### Phase 1: Generate PromptTemplate

**🔴 CRITICAL - GenAiPromptTemplate Format 🔴**

**Reference Documentation:** `~/.claude/skills/sf-ai-agentforce/references/prompt-templates.md`
**ALWAYS read this file FIRST** before generating GenAiPromptTemplate metadata!

**Correct Format:**
- **File Extension:** `.genAiPromptTemplate-meta.xml` (NOT .promptTemplate-meta.xml!)
- **Directory:** `force-app/main/default/genAiPromptTemplates/` (NOT promptTemplates!)
- **Root Element:** `<GenAiPromptTemplate>` (NOT `<PromptTemplate>`)
- **Version Identifier:** SHA256 base64 hash + `_1` suffix (e.g., `ZjNhY2Q4YTJmNGU5ZjU3YTZiMzEyZGM0OGU3ZjliZDI=_1`)
- **Deployable:** ✅ YES via `sf project deploy start -d genAiPromptTemplates`

**Example Structure:**
```xml
<?xml version="1.0" encoding="UTF-8"?>
<GenAiPromptTemplate xmlns="http://soap.sforce.com/2006/04/metadata">
    <activeVersionIdentifier>BASE64HASH_1</activeVersionIdentifier>
    <developerName>Template_Name</developerName>
    <masterLabel>Template Label</masterLabel>
    <templateVersions>
        <content>Your prompt content here with {!$Input:variableName}</content>
        <inputs>
            <apiName>variableName</apiName>
            <definition>primitive://String</definition>
            <masterLabel>Variable Label</masterLabel>
            <referenceName>Input:variableName</referenceName>
            <required>true</required>
        </inputs>
        <primaryModel>sfdc_ai__DefaultGPT4Omni</primaryModel>
        <responseFormat>JSON</responseFormat>
        <status>Published</status>
        <versionIdentifier>BASE64HASH_1</versionIdentifier>
    </templateVersions>
    <type>einstein_gpt__flex</type>
    <visibility>Global</visibility>
</GenAiPromptTemplate>
```

- Create GenAiPromptTemplate `[TemplateName]_Analyzer`:
  - **Primary Input:** `meetingNotesEnriched` (Text, required) - Contains grounding + meeting notes
  - Output type: JSON with schema for specified objects
  - System instruction: "Analyze meeting notes and extract actionable items"
  - Response format: Strict JSON matching schema
  - **CRITICAL - Temporal Grounding:** The input MUST include current date/time context to prevent obsolete dates

  **Input Template Structure:**
  ```
  GROUNDING CONTEXT:
  - Current Date: {TODAY}
  - Fiscal Year: {FISCAL_YEAR}
  - Account: {ACCOUNT_NAME}
  - Industry: {ACCOUNT_INDUSTRY}

  MEETING NOTES:
  {RAW_MEETING_NOTES}
  ```

  **Why this matters:**
  - Without grounding, LLM generates dates from training data (e.g., 2024 when we're in 2026)
  - Providing "Today is March 25, 2026" ensures CloseDate, ActivityDate are current
  - Account context (industry, size) improves data quality

### Phase 2: Generate Apex Parser
- **MeetingNotesParser.cls**: Generic parser that:
  - Accepts JSON string
  - Parses JSON using `JSON.deserializeUntyped()`
  - Builds SObject collections (Task, Event, Opportunity, Custom__c)
  - Uses **dynamic Apex** to handle any custom field
  - **DOES NOT INSERT** - returns collections to Flow
  - Returns: `Result` with List<Task>, List<Event>, List<Opportunity>, etc.

- **MeetingNotesParserTest.cls**: Test class with 85%+ coverage

### Phase 3: Generate Autolaunched Flow

**🔴 CRITICAL: Generate COMPLETE Flow Structure 🔴**

**ALWAYS generate the full Flow with ALL elements, even if it will be in Draft mode.**
- ✅ Generate ALL Get Records, Assignments, Loops, and Create Record elements
- ✅ Include PLACEHOLDER element for PromptTemplate (Salesforce CLI cannot deploy PromptTemplate actions)
- ✅ Deploy in **Draft** mode (user will finalize manually)
- ❌ DO NOT generate a minimal skeleton - generate the COMPLETE working structure

**Why this matters:**
- User can immediately see the full orchestration logic in Flow Builder
- Only 1 element needs manual replacement (PromptTemplate placeholder)
- All loops, assignments, and record creations are already configured
- Saves significant manual configuration time

---

- **MeetingNotes_Processor** (Autolaunched Flow)

  **Input Variables:**
  - `recordId` (Text, required) - ID of the record containing meeting notes
  - `meetingNotesFieldName` (Text, optional) - Defaults to discovered field API name

  **Internal Variables:**
  - `meetingNotes` (Text) - Extracted from source record
  - `contextRecordId` (Text) - ID of related Account/Contact
  - `jsonResponse` (Text) - JSON from PromptTemplate
  - Collections: `tasksList`, `eventsList`, `opportunitiesList`, `lineItemsList`

  **Flow Elements (in order):**

  1. **Get Record: Retrieve Source Record**
     - Object: User-specified (e.g., Lead, Opportunity)
     - Record ID: `{!recordId}`
     - Store fields: Meeting notes field, lookup field (e.g., AccountId)
     - Output: `sourceRecord`

  2. **Assignment: Extract Data**
     - Set `meetingNotes` = `{!sourceRecord.MeetingNotesField__c}`
     - Set `contextRecordId` = `{!sourceRecord.LookupField__c}`

  3. **Get Record: Retrieve Context Record** (if applicable)
     - Object: Account or Contact
     - Record ID: `{!contextRecordId}`
     - Store fields: Id, AccountId (for Contact), Name, Industry, etc.
     - Output: `contextRecord`

  4. **Assignment: Extract Context IDs** (if applicable)
     - Set `contactId` = `{!contextRecord.Id}`
     - Set `accountId` = `{!contextRecord.AccountId}` (if Contact)

  5. **⚠️ PLACEHOLDER: Call PromptTemplate Action**
     - **CANNOT BE GENERATED IN FLOW XML** - Flow Builder actions cannot be deployed via Flow metadata
     - **PLACEHOLDER ELEMENT:** Assignment with mock JSON response
     - **USER MUST REPLACE** this Assignment in Flow Builder with actual PromptTemplate action
     - Input parameter: `{!meetingNotes}` → PromptTemplate input
     - Output parameter: PromptTemplate output → `{!jsonResponse}` (JSON string)

     **Why Placeholder?**
     - GenAiPromptTemplate metadata CAN be deployed ✅
     - Flow Action references to PromptTemplate CANNOT be in XML ❌
     - User must drag/drop PromptTemplate action in Flow Builder UI

  6. **Action: Call Apex Parser**
     - Action: `TaskNotesParser` (or MeetingNotesParser)
     - Input: `{!jsonResponse}`
     - Output: `tasksList`, `eventsList`, `opportunitiesList`, etc.

  7. **Loop: Create Events** (ALWAYS GENERATE THIS)
     - Collection: `{!eventsList}`
     - Loop through each Event
     - **Assignment inside loop:** Set `WhoId`, `OwnerId`, and any required relationships
     - **Create Record:** Create Event from loop variable

  8. **Loop: Create Tasks** (ALWAYS GENERATE THIS)
     - Collection: `{!tasksList}`
     - Loop through each Task
     - **Assignment inside loop:** Set `WhoId`, `OwnerId`, and any required relationships
     - **Create Record:** Create Task from loop variable

  9. **Loop/Create: Create Opportunities** (ALWAYS GENERATE THIS)
     - If single Opportunity: Direct **Create Record** with AccountId assignment
     - If multiple Opportunities: Loop with assignments + Create Record

  10. **Loop: Create Additional Objects** (if specified)
      - Generate loops for any additional output objects
      - Always include relationship assignments (AccountId, ContactId, OwnerId, etc.)

  **Output Variables (optional):**
  - `tasksCreated` (Number)
  - `eventsCreated` (Number)
  - `opportunitiesCreated` (Number)
  - `successMessage` (Text)

  **Flow Status:**
  - Deploy as **Draft** (not Active)
  - User must replace PLACEHOLDER with PromptTemplate action
  - User must activate Flow after finalizing

### Phase 4: Deploy
- Create metadata structure:
  ```
  force-app/main/default/
  ├── classes/
  │   ├── [ParserName].cls
  │   ├── [ParserName].cls-meta.xml
  │   ├── [ParserName]Test.cls
  │   └── [ParserName]Test.cls-meta.xml
  ├── flows/
  │   └── [FlowName].flow-meta.xml (with PLACEHOLDER Assignment element)
  └── genAiPromptTemplates/          ⚠️ CORRECT DIRECTORY NAME
      └── [TemplateName].genAiPromptTemplate-meta.xml (✅ DEPLOYABLE!)
  ```

- **Deploy All Components:**
  ```bash
  # Deploy Apex Classes
  sf project deploy start -d force-app/main/default/classes -o [orgAlias]

  # Deploy PromptTemplate (GenAiPromptTemplate metadata)
  sf project deploy start -d force-app/main/default/genAiPromptTemplates -o [orgAlias]

  # Deploy Flow (with PLACEHOLDER element)
  sf project deploy start -d force-app/main/default/flows -o [orgAlias]
  ```

**Expected Results:**
- ✅ Apex Classes: Should deploy successfully
- ✅ PromptTemplate: Should deploy successfully (.genAiPromptTemplate-meta.xml format)
- ✅ Flow: Should deploy successfully in Draft mode

**Important Notes:**
- PromptTemplate metadata (.genAiPromptTemplate-meta.xml) IS deployable ✅
- Flow Action reference to PromptTemplate is NOT in XML (must be added in Builder UI) ⚠️
- User must open Flow Builder and replace PLACEHOLDER Assignment with PromptTemplate Action

**Deployment Result:**
- ✅ Apex: 2 classes deployed (parser + test)
- ✅ PromptTemplate: 1 template deployed (ready to use in Flow Builder)
- ✅ Flow: 1 Flow deployed (Draft mode, PLACEHOLDER must be replaced with PromptTemplate Action)

### Phase 5: Post-deploy Summary & Instructions

**Display Deployment Status:**
```
✅ DEPLOYED:
- Apex Classes: [ClassName].cls + Test (Score: XXX/150)
- Flow: [FlowName] (Draft mode - ID: XXX)

⚠️ MANUAL STEPS REQUIRED:
1. Create PromptTemplate in Setup (5 min)
2. Replace PLACEHOLDER in Flow with PromptTemplate action (2 min)
3. Activate Flow (1 click)
```

**Provide Complete Post-Deploy Guide:**

1. **Verify PromptTemplate Deployment:**
   - ✅ PromptTemplate should be deployed automatically (.genAiPromptTemplate-meta.xml)
   - Path to verify: Setup → Einstein → Prompt Templates → [TemplateName]_Analyzer
   - Status should be: Published
   - If NOT deployed: Check deployment logs for errors

2. **Finalize Flow in Flow Builder:**
   - Path: Setup → Flows → [FlowName] → Edit
   - Identify PLACEHOLDER element (labeled "PLACEHOLDER - Replace with PromptTemplate")
   - Delete PLACEHOLDER
   - Add Action → Prompt Template → Select [PromptTemplateName]
   - Configure input mapping: taskNotes = {!variableName}
   - Configure output mapping: store in {!jsonResponse}
   - Verify connector to next element (Apex Parser)
   - Click Activate

3. **Test the Flow:**
   - Provide Apex Anonymous script for testing
   - Provide SOQL queries to verify created records
   - Include example input data

**Generate DEPLOYMENT_SUMMARY.md:**
- Create a markdown file with:
  - Deployment status checklist
  - Full PromptTemplate content
  - Step-by-step manual finalization guide
  - Test scripts
  - Validation queries
  - Architecture diagram

**Usage Examples:**
- Call from Agentforce action
- Call from Quick Action button
- Call from Apex/LWC
- Test via Developer Console

## JSON Schema generation

For objects `Account, Contact, Opportunity`, the schema looks like:

```json
{
  "type": "object",
  "properties": {
    "accounts": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "Name": {"type": "string"},
          "Industry": {"type": "string"},
          "AnnualRevenue": {"type": "number"}
        },
        "required": ["Name"]
      }
    },
    "contacts": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "FirstName": {"type": "string"},
          "LastName": {"type": "string"},
          "Email": {"type": "string"},
          "AccountRef": {"type": "integer", "description": "Index of Account in accounts array"}
        },
        "required": ["FirstName", "LastName"]
      }
    }
  }
}
```

**Relationship handling**: Use `AccountRef` (integer index) instead of `AccountId` (Salesforce ID not yet known).

## Apex Parser logic

```apex
public class DataFactoryParser {
    @InvocableMethod(label='Parse and Create Records' description='Parse JSON and create Salesforce records')
    public static List<Result> parseAndCreate(List<Request> requests) {
        Request req = requests[0];
        Map<String, Object> jsonMap = (Map<String, Object>) JSON.deserializeUntyped(req.jsonData);

        // Store temporary IDs for relationships
        Map<String, List<Id>> createdIds = new Map<String, List<Id>>();

        // Process objects in dependency order
        for (String objectName : req.objects.split(',')) {
            String pluralKey = objectName.toLowerCase() + 's'; // e.g., "accounts"
            List<Object> records = (List<Object>) jsonMap.get(pluralKey);

            if (records != null) {
                List<SObject> toInsert = new List<SObject>();
                for (Object rec : records) {
                    Map<String, Object> fieldMap = (Map<String, Object>) rec;
                    SObject sobj = Schema.getGlobalDescribe().get(objectName).newSObject();

                    for (String field : fieldMap.keySet()) {
                        if (field.endsWith('Ref')) {
                            // Handle relationship: ContactRef → AccountId
                            String refObject = field.replace('Ref', '');
                            Integer refIndex = (Integer) fieldMap.get(field);
                            String refField = refObject + 'Id';
                            sobj.put(refField, createdIds.get(refObject.toLowerCase() + 's')[refIndex]);
                        } else {
                            sobj.put(field, fieldMap.get(field));
                        }
                    }
                    toInsert.add(sobj);
                }

                insert toInsert;
                createdIds.put(pluralKey, new List<Id>(new Map<Id, SObject>(toInsert).keySet()));
            }
        }

        Result result = new Result();
        result.createdRecords = JSON.serialize(createdIds);
        return new List<Result>{result};
    }

    public class Request {
        @InvocableVariable(required=true)
        public String jsonData;

        @InvocableVariable(required=true)
        public String objects; // Comma-separated
    }

    public class Result {
        @InvocableVariable
        public String createdRecords;
    }
}
```

## Key features

- **Generic**: Works with ANY Salesforce object (standard or custom)
- **Relationship-aware**: Automatically handles lookups via `Ref` pattern
- **Governor-safe**: Bulk DML operations
- **Error handling**: Try-catch with detailed error messages
- **Testable**: Includes test class with mock data

## Usage example

```
/demo-gen-data

Objects: Account, Contact, Opportunity
Rules:
- Contact.AccountId links to Account
- Opportunity.AccountId links to Account
- Opportunity.Pricebook2Id = Standard Price Book
Volume: 10
Context: Healthcare provider managing patient referrals
```

Output:
```
✓ Generated PromptTemplate: GenAI_DataFactory
✓ Generated Apex: DataFactoryParser (215 lines)
✓ Generated Flow: DataFactory_Orchestrator (12 elements)
✓ Deployed to demo-org
✓ 30 records created (10 Account, 10 Contact, 10 Opportunity)

Launch Flow: https://demo-org.lightning.force.com/lightning/flow/DataFactory_Orchestrator
```

## Scoring

- Phase 0: Input validation (10 points)
- Phase 1: PromptTemplate generation (20 points)
- Phase 2: Apex parser generation (30 points)
- Phase 3: Flow generation (20 points)
- Phase 4: Deployment (15 points)
- Phase 5: Post-deploy instructions (5 points)
- **Total: 100 points**

## Troubleshooting Required Fields

If you encounter errors like `REQUIRED_FIELD_MISSING: Required fields are missing: [FieldName]`:

### Step 1: Identify required fields
```bash
sf sobject describe -s ObjectName -o orgAlias --json | \
  jq -r '.result.fields[] | select(.createable == true and .nillable == false and .defaultedOnCreate == false) | "\(.name) (\(.type))"'
```

### Step 2: Update PromptTemplate
Add the missing field to the JSON schema in the PromptTemplate content.

### Step 3: Update Apex Parser
If the field requires special handling (like `ActivityDateTime` for Event), add mapping logic in the `parseObjectName()` method.

### Step 4: Test
Run Flow in Debug mode to verify all required fields are populated.

## Safety

- Validates objects exist before generating code
- Uses Schema.getGlobalDescribe() for dynamic SObject creation
- Includes test class to prevent bad deployments
- Flow has fault path for error handling
- Apex parser handles field mapping with try-catch for graceful degradation

## Dependencies

- Salesforce CLI (`sf`)
- Einstein GenAI enabled in org
- User must have "Manage Prompt Templates" permission

## Required Fields Mapping

**Event Object:**
- Salesforce requires `ActivityDateTime` (not `StartDateTime`)
- The Apex parser maps `StartDateTime` from JSON to `ActivityDateTime` field
- If `DurationInMinutes` is provided, `EndDateTime` is calculated automatically
- PromptTemplate generates `StartDateTime` in ISO 8601 format (UTC)

**Opportunity Object:**
- `Name` (required) - defaults to "Generated Opportunity" if not provided
- `StageName` (required) - must be valid picklist value, defaults to "Prospecting"
- `CloseDate` (required) - format: YYYY-MM-DD (string), parsed to Date type, defaults to today+30 days
- `Pricebook2Id` (automatically set to Standard Pricebook)
- **Note:** The Apex parser converts CloseDate string "YYYY-MM-DD" to Date type automatically

**Task Object:**
- No required fields (all optional)
- Recommended: `Subject`, `ActivityDate`, `Status`, `Priority`

**OpportunityLineItem Object:**
- `OpportunityId` (set via OpportunityRef in JSON)
- `Product2Id` (resolved from ProductName via SOQL)
- `PricebookEntryId` (resolved from ProductName via SOQL)
- `Quantity` (required)
- `UnitPrice` (auto-populated from PricebookEntry if not provided)

## Known Issues

**GenAiPromptTemplate Metadata:**
- The GenAiPromptTemplate metadata type has complex XML structure
- Deployment via sf CLI may fail with parsing errors
- **Solution:** Use `primitive://String` for input definition (not `PRIMITIVE`)
- Generate proper SHA256 base64 hash for versionIdentifier
- The skill generates working Apex and Flow; PromptTemplate can be added manually via Setup if needed