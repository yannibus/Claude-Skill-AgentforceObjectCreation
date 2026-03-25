#!/usr/bin/env python3
"""
Data Factory Generator
Generates PromptTemplate, Apex, and Flow for Salesforce demo data creation.
"""

import json
import subprocess
import sys
from pathlib import Path
from typing import List, Dict, Any


class DataFactoryGenerator:
    def __init__(self, target_org: str = None):
        self.target_org = target_org or self._get_default_org()
        self.skill_dir = Path(__file__).parent
        self.templates_dir = self.skill_dir / "templates"

    def _get_default_org(self) -> str:
        """Get default target org from sf CLI."""
        try:
            result = subprocess.run(
                ["sf", "config", "get", "target-org", "--json"],
                capture_output=True,
                text=True,
                check=True
            )
            data = json.loads(result.stdout)
            return data["result"][0]["value"]
        except Exception as e:
            print(f"Warning: Could not get default org: {e}", file=sys.stderr)
            return None

    def describe_object(self, obj_name: str) -> Dict[str, Any]:
        """Get object metadata from org."""
        try:
            result = subprocess.run(
                ["sf", "sobject", "describe", "--sobject", obj_name, "-o", self.target_org, "--json"],
                capture_output=True,
                text=True,
                check=True
            )
            data = json.loads(result.stdout)
            return data["result"]
        except subprocess.CalledProcessError:
            raise ValueError(f"Object '{obj_name}' not found in org")

    def get_plural_key(self, obj_name: str) -> str:
        """Generate plural key for JSON (e.g., Account → accounts)."""
        lower = obj_name.lower()

        if lower.endswith('__c'):
            return lower.replace('__c', '__cs')
        elif lower.endswith('y'):
            return lower[:-1] + 'ies'
        elif lower.endswith('s'):
            return lower + 'es'
        else:
            return lower + 's'

    def build_json_schema(self, objects: List[str]) -> Dict[str, Any]:
        """Build JSON schema for PromptTemplate based on objects."""
        schema = {
            "type": "object",
            "properties": {}
        }

        for obj in objects:
            obj_meta = self.describe_object(obj)
            plural_key = self.get_plural_key(obj)

            # Build fields schema
            field_properties = {}
            required_fields = []

            for field in obj_meta["fields"]:
                # Skip non-createable fields
                if not field["createable"]:
                    continue

                field_name = field["name"]
                field_type = field["type"]

                # Map Salesforce types to JSON schema types
                json_type = self._map_field_type(field_type)
                field_schema = {"type": json_type}

                # Add constraints (format, description, enum, etc.)
                constraints = self._get_field_constraints(field)
                field_schema.update(constraints)

                field_properties[field_name] = field_schema

                # Track required fields
                if not field["nillable"] and not field.get("defaultedOnCreate", False) and field_name not in ["Id", "OwnerId", "CreatedById", "LastModifiedById"]:
                    required_fields.append(field_name)

            # Add reference fields for relationships
            for field in obj_meta["fields"]:
                if field["type"] == "reference" and field["relationshipName"]:
                    ref_name = field["relationshipName"] + "Ref"
                    field_properties[ref_name] = {
                        "type": "integer",
                        "description": f"Index reference to {field['referenceTo'][0]} array"
                    }

            schema["properties"][plural_key] = {
                "type": "array",
                "items": {
                    "type": "object",
                    "properties": field_properties,
                    "required": required_fields
                }
            }

        return schema

    def _map_field_type(self, sf_type: str) -> str:
        """Map Salesforce field type to JSON schema type."""
        type_map = {
            "string": "string",
            "textarea": "string",
            "phone": "string",
            "email": "string",
            "url": "string",
            "picklist": "string",
            "multipicklist": "string",
            "int": "integer",
            "double": "number",
            "currency": "number",
            "percent": "number",
            "boolean": "boolean",
            "date": "string",
            "datetime": "string",
            "time": "string",
            "reference": "string",
            "id": "string"
        }
        return type_map.get(sf_type, "string")

    def _get_field_constraints(self, field: Dict[str, Any]) -> Dict[str, Any]:
        """Get additional constraints for a field based on its type and metadata."""
        constraints = {}
        field_type = field["type"]
        field_name = field["name"]

        # Date fields: add format and temporal constraints
        if field_type == "date":
            constraints["format"] = "date"
            # Common date field patterns
            if "close" in field_name.lower() or "end" in field_name.lower():
                constraints["description"] = f"Date in YYYY-MM-DD format. Should be a future date (today + 30-90 days typical for {field_name})"
            elif "start" in field_name.lower() or "activity" in field_name.lower():
                constraints["description"] = f"Date in YYYY-MM-DD format. Should be recent or upcoming (today ± 30 days typical for {field_name})"
            else:
                constraints["description"] = "Date in YYYY-MM-DD format"

        # DateTime fields: add format and timezone guidance
        elif field_type == "datetime":
            constraints["format"] = "date-time"
            constraints["description"] = "DateTime in ISO 8601 format (YYYY-MM-DDTHH:mm:ss.000Z). Use UTC timezone."

        # Picklist fields: add valid values if available
        elif field_type == "picklist" and field.get("picklistValues"):
            valid_values = [pv["value"] for pv in field["picklistValues"] if pv.get("active", True)]
            if valid_values:
                constraints["enum"] = valid_values
                constraints["description"] = f"Must be one of: {', '.join(valid_values[:5])}{'...' if len(valid_values) > 5 else ''}"

        # Number fields with length constraints
        elif field_type in ["int", "double", "currency", "percent"]:
            if field.get("precision") and field.get("scale"):
                constraints["description"] = f"Number with max {field['precision']} digits and {field['scale']} decimals"

        # Email fields
        elif field_type == "email":
            constraints["format"] = "email"
            constraints["description"] = "Valid email address"

        # URL fields
        elif field_type == "url":
            constraints["format"] = "uri"
            constraints["description"] = "Valid URL"

        return constraints

    def validate_objects(self, objects: List[str]) -> List[str]:
        """Validate objects exist in org."""
        valid = []
        for obj in objects:
            try:
                self.describe_object(obj)
                valid.append(obj)
                print(f"✓ {obj} found in org")
            except ValueError as e:
                print(f"✗ {obj} not found in org", file=sys.stderr)
        return valid

    def generate_prompttemplate(self, objects: List[str], volume: int, rules: str = "") -> str:
        """Generate PromptTemplate XML."""
        schema = self.build_json_schema(objects)
        schema_json = json.dumps(schema, indent=2)

        objects_list = ", ".join(objects)
        rules_section = f"\nRules:\n{rules}" if rules else ""

        template_path = self.templates_dir / "prompttemplate.xml"
        template_content = template_path.read_text()

        # Replace placeholders
        content = template_content.replace("{VOLUME}", str(volume))
        content = content.replace("{OBJECTS_LIST}", objects_list)
        content = content.replace("{RULES_SECTION}", rules_section)
        content = content.replace("{JSON_SCHEMA}", schema_json)

        return content

    def generate_flow(self) -> str:
        """Generate Flow XML (placeholder for now)."""
        # TODO: Implement Flow XML generation
        return """<?xml version="1.0" encoding="UTF-8"?>
<Flow xmlns="http://soap.sforce.com/2006/04/metadata">
    <apiVersion>62.0</apiVersion>
    <description>Data Factory Orchestrator</description>
    <label>Data Factory Orchestrator</label>
    <processType>Flow</processType>
    <status>Active</status>
</Flow>"""

    def deploy_to_org(self, output_dir: Path):
        """Deploy generated components to org."""
        try:
            result = subprocess.run(
                ["sf", "project", "deploy", "start", "-d", str(output_dir), "-o", self.target_org],
                capture_output=True,
                text=True,
                check=True
            )
            print("✓ Deployment successful")
            return True
        except subprocess.CalledProcessError as e:
            print(f"✗ Deployment failed: {e.stderr}", file=sys.stderr)
            return False


def main():
    """CLI entry point."""
    if len(sys.argv) < 2:
        print("Usage: python generator.py <objects> [--volume N] [--org alias] [--rules 'text']")
        print("Example: python generator.py Account,Contact --volume 10 --org demo-org")
        sys.exit(1)

    objects = sys.argv[1].split(",")
    volume = 5
    target_org = None
    rules = ""

    # Parse optional args
    i = 2
    while i < len(sys.argv):
        if sys.argv[i] == "--volume" and i + 1 < len(sys.argv):
            volume = int(sys.argv[i + 1])
            i += 2
        elif sys.argv[i] == "--org" and i + 1 < len(sys.argv):
            target_org = sys.argv[i + 1]
            i += 2
        elif sys.argv[i] == "--rules" and i + 1 < len(sys.argv):
            rules = sys.argv[i + 1]
            i += 2
        else:
            i += 1

    gen = DataFactoryGenerator(target_org)

    print(f"Target org: {gen.target_org}")
    print(f"Objects: {', '.join(objects)}")
    print(f"Volume: {volume}")

    # Validate objects
    valid_objects = gen.validate_objects(objects)
    if not valid_objects:
        print("No valid objects found", file=sys.stderr)
        sys.exit(1)

    # Generate PromptTemplate
    print("\nGenerating PromptTemplate...")
    pt_xml = gen.generate_prompttemplate(valid_objects, volume, rules)

    output_dir = Path("force-app/main/default")
    pt_dir = output_dir / "promptTemplates"
    pt_dir.mkdir(parents=True, exist_ok=True)

    pt_file = pt_dir / "GenAI_DataFactory.promptTemplate-meta.xml"
    pt_file.write_text(pt_xml)
    print(f"✓ {pt_file}")

    # Copy Apex classes
    print("\nCopying Apex classes...")
    classes_dir = output_dir / "classes"
    classes_dir.mkdir(parents=True, exist_ok=True)

    for cls_file in ["DataFactoryParser.cls", "DataFactoryParserTest.cls"]:
        src = gen.templates_dir / cls_file
        dst = classes_dir / cls_file
        dst.write_text(src.read_text())

        # Generate meta.xml
        meta_xml = f"""<?xml version="1.0" encoding="UTF-8"?>
<ApexClass xmlns="http://soap.sforce.com/2006/04/metadata">
    <apiVersion>62.0</apiVersion>
    <status>Active</status>
</ApexClass>"""
        (classes_dir / f"{cls_file}-meta.xml").write_text(meta_xml)
        print(f"✓ {dst}")

    print("\n✓ All files generated in force-app/main/default/")
    print("\nTo deploy:")
    print(f"  sf project deploy start -d force-app/main/default -o {gen.target_org}")


if __name__ == "__main__":
    main()
