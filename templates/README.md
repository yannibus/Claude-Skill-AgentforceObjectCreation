# Templates Directory

This directory contains pre-built templates that Claude uses to generate Salesforce components.

## Files

### Apex Classes

- **MeetingNotesParser.cls** - Generic Apex parser that handles JSON to SObject conversion
  - Supports dynamic field mapping
  - Handles date format conversion (YYYY-MM-DD, ISO 8601)
  - Returns SObject collections to Flow (no DML)
  - Works with ANY Salesforce object (standard or custom)

- **MeetingNotesParserTest.cls** - Test class for MeetingNotesParser
  - 85%+ code coverage
  - Mock data examples
  - Tests required fields, relationships, date handling

### Metadata

- **MeetingNotes_Analyzer.genAiPromptTemplate-meta.xml** - Einstein PromptTemplate example
  - Shows correct XML structure for GenAiPromptTemplate
  - Input: taskNotes (meeting notes text)
  - Output: JSON with temporal grounding
  - Model: sfdc_ai__DefaultGPT4Omni

- **MeetingNotes_Processor.flow-meta.xml** - Autolaunched Flow example
  - Complete orchestration pattern
  - Get Records → Assignment → PromptTemplate → Apex Parser → Loops → Create Records
  - Includes PLACEHOLDER for PromptTemplate action (replaced manually in Flow Builder)

## Usage

Claude automatically uses these templates when generating components. They serve as:

1. **Reference implementations** - Show correct syntax and structure
2. **Starting points** - Claude customizes based on your objects and requirements
3. **Best practices** - Follow Salesforce governor limits and design patterns

## Customization

You can modify these templates to match your org's coding standards:

- Add custom error handling patterns
- Include your org's naming conventions
- Add specific field validation logic
- Include custom annotations or comments

**Important:** Keep the file names consistent if you modify them, as Claude references these by name.

## Technical Notes

### GenAiPromptTemplate Format

The PromptTemplate uses the **GenAiPromptTemplate** metadata type (NOT PromptTemplate):

- ✅ File extension: `.genAiPromptTemplate-meta.xml`
- ✅ Directory: `genAiPromptTemplates/`
- ✅ Root element: `<GenAiPromptTemplate>`
- ✅ Version identifier: Base64 SHA256 hash + `_1` suffix

This format is deployable via Salesforce CLI (`sf project deploy start`).

### Flow PLACEHOLDER Pattern

The Flow template includes a PLACEHOLDER element where the PromptTemplate action should be:

```xml
<assignments>
    <name>PLACEHOLDER_Replace_with_PromptTemplate</name>
    <label>PLACEHOLDER - Replace with PromptTemplate</label>
    ...
</assignments>
```

**Why?** Flow metadata XML cannot contain Action references to PromptTemplates. They must be configured in Flow Builder UI.

The user must:
1. Open Flow in Builder
2. Delete PLACEHOLDER element
3. Add Action → Prompt Template
4. Configure input/output mappings
5. Activate Flow

### Apex Parser Pattern

The parser returns SObject collections to Flow (does NOT insert records):

```apex
@InvocableMethod
public static List<Result> parseJSON(List<Request> requests) {
    // Parse JSON
    // Build SObject lists
    // Return to Flow (no DML)
}
```

Flow handles all DML operations in loops. This separates parsing logic from data insertion.

## Regeneration

If you want Claude to regenerate templates from scratch:

1. Backup this directory
2. Delete the template files
3. Invoke the skill with your requirements
4. Claude will generate fresh templates based on your objects

---

For more information, see the main [SKILL.md](../SKILL.md) documentation.
