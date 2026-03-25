# Reference Documentation

This directory contains critical reference documentation that Claude uses when generating Salesforce components.

## Files

### prompt-templates.md

**Complete guide to PromptTemplate metadata for Salesforce Einstein and Agentforce.**

This file contains:
- ✅ Correct PromptTemplate XML structure and format
- ✅ Variable types (freeText, recordField, relatedList, resource)
- ✅ Complete working examples for all template types
- ✅ Best practices for prompt design
- ✅ Deployment instructions
- ✅ Agent Script integration patterns (generatePromptResponse://)

**Why This Matters:**

When you invoke the demo-gen-data skill, Claude reads this file FIRST before generating any PromptTemplate metadata. This ensures:

1. **Correct XML Format** - Uses proper GenAiPromptTemplate structure (not the older PromptTemplate format)
2. **Deployable Components** - Generated templates deploy successfully via Salesforce CLI
3. **Best Practices** - Follows Salesforce's recommended patterns for Einstein GenAI
4. **Self-Contained** - The skill doesn't depend on external documentation or internet access

**Referenced By:**
- `SKILL.md` (Phase 1: Generate PromptTemplate)
- `CHECKLIST.md` (Phase 0: GenAiPromptTemplate Format section)

## Source

This documentation is derived from Salesforce's internal documentation for Solution Engineers. It contains patterns and examples for:

- Einstein Prompt Builder
- Agentforce Agent Actions
- Flow Prompt Template Actions
- Apex ConnectApi.Einstein integration

## Usage

Claude automatically reads these files when:
1. You invoke `/demo-gen-data`
2. The skill reaches Phase 1 (Generate PromptTemplate)
3. Claude needs to understand correct metadata format

You don't need to reference these files manually - Claude handles this automatically as part of the skill workflow.

## Updates

If Salesforce releases new PromptTemplate features or changes the metadata format, update `prompt-templates.md` to reflect the latest standards. The skill will automatically use the updated patterns.

---

For more information, see the main [SKILL.md](../SKILL.md) documentation.
