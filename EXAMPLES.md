# Examples: demo-gen-data

Real-world examples for generating demo data with `/demo-gen-data`.

---

## Example 1: B2B SaaS Sales Pipeline

**Scenario:** Tech startup selling AI project management tools to enterprise customers.

```
/demo-gen-data

Objects: Account, Contact, Opportunity, OpportunityLineItem
Volume: 25
Rules:
- Account.Industry in ["Technology", "Financial Services", "Healthcare", "Manufacturing"]
- Opportunity.StageName in ["Prospecting", "Qualification", "Proposal", "Closed Won"]
- Opportunity.Amount between $50k and $2M
- OpportunityLineItem needs Product2 (use "Project Management Platform")
Context: B2B SaaS company selling AI-powered project management platform to Fortune 500 companies. Typical deal cycle is 6-12 months. Focus on enterprise buyers (VP of Engineering, CTO, Head of PMO).
```

**Expected output:**
- 25 Accounts (mix of industries, company sizes 5000-50000 employees)
- 25 Contacts (executive-level titles, business emails)
- 25 Opportunities ($800k average deal size, various stages)
- 25+ OpportunityLineItems (multi-year contracts, multiple SKUs)

---

## Example 2: Healthcare Provider Network

**Scenario:** Medical device company managing support cases for hospital customers.

```
/demo-gen-data

Objects: Account, Contact, Case
Volume: 40
Rules:
- Account.Type = "Healthcare Provider"
- Case.Priority in ["High", "Medium", "Low"]
- Case.Status in ["New", "Working", "Escalated", "Closed"]
- Case.Origin in ["Phone", "Email", "Web"]
Context: Medical device company supporting cardiology equipment in major hospitals across the US. Cases range from routine maintenance to urgent equipment failures. Contacts are biomedical engineers, clinical staff, and procurement managers.
```

**Expected output:**
- 40 Accounts (hospitals, clinics, healthcare networks)
- 40+ Contacts (biomedical engineers, doctors, procurement)
- 80-120 Cases (realistic support scenarios, varying urgency)

---

## Example 3: Retail eCommerce

**Scenario:** Fashion brand with custom objects for products and orders.

```
/demo-gen-data

Objects: Account, Product__c, Order__c, OrderItem__c
Volume: 50
Rules:
- Product__c.Category__c in ["Dresses", "Tops", "Bottoms", "Shoes", "Accessories"]
- Product__c.Price__c between $29.99 and $299.99
- Order__c.Status__c in ["Pending", "Processing", "Shipped", "Delivered"]
- OrderItem__c.Quantity__c between 1 and 3
Context: Sustainable fashion brand targeting Gen Z customers (ages 18-28). Emphasize eco-friendly materials, ethical manufacturing, trendy designs. Average order value $120. Customers are environmentally conscious, value transparency.
```

**Expected output:**
- 50 Accounts (individual customers with Gen Z demographics)
- 100+ Product__c records (varied catalog with realistic pricing)
- 150+ Order__c records (mix of order statuses)
- 300+ OrderItem__c records (typically 2-3 items per order)

---

## Example 4: Real Estate Agency

**Scenario:** Luxury real estate agency with custom objects.

```
/demo-gen-data

Objects: Account, Contact, Property__c, Listing__c, Showing__c
Volume: 30
Rules:
- Property__c.Type__c in ["Condo", "Single Family", "Townhouse", "Penthouse"]
- Property__c.Price__c between $800k and $15M
- Property__c.Bedrooms__c between 2 and 6
- Listing__c.Status__c in ["Active", "Pending", "Sold"]
- Showing__c.Status__c in ["Scheduled", "Completed", "Cancelled"]
Context: High-end real estate agency in Miami Beach specializing in luxury waterfront properties. Clients are high net worth individuals, celebrities, international buyers. Properties feature premium amenities (pool, ocean view, smart home tech).
```

**Expected output:**
- 30 Accounts (buyers/sellers: wealthy individuals, investors)
- 30+ Contacts (real estate agents, buyers, sellers, attorneys)
- 30 Property__c records (luxury homes with realistic features)
- 30+ Listing__c records (active market inventory)
- 60+ Showing__c records (appointment history)

---

## Example 5: Financial Services

**Scenario:** Wealth management firm managing client portfolios.

```
/demo-gen-data

Objects: Account, Contact, Opportunity, Contract, Asset
Volume: 20
Rules:
- Account.Type = "Customer"
- Account.Industry = "Financial Services"
- Opportunity.Type in ["New Business", "Existing Customer - Upgrade", "Existing Customer - Replacement"]
- Opportunity.Amount between $500k and $10M
- Contract.Term__c in [12, 24, 36, 48]
- Asset.Status in ["Purchased", "Registered", "Obsolete"]
Context: Boutique wealth management firm serving ultra-high net worth individuals (UHNW clients with $10M+ investable assets). Services include portfolio management, tax planning, estate planning. Typical AUM per client is $5-20M. Compliance-heavy environment.
```

**Expected output:**
- 20 Accounts (UHNW individuals, family trusts, foundations)
- 20+ Contacts (wealth managers, attorneys, CPAs, family members)
- 20 Opportunities (new account setup, portfolio expansions)
- 20 Contracts (advisory agreements, various terms)
- 40+ Assets (managed portfolios, insurance products)

---

## Example 6: Manufacturing with Multi-Level BOM

**Scenario:** Aerospace parts manufacturer with complex product hierarchy.

```
/demo-gen-data

Objects: Account, Product__c, Component__c, BOM__c (Bill of Materials)
Volume: 15
Rules:
- Product__c.Category__c in ["Engine Parts", "Avionics", "Structural Components", "Hydraulics"]
- Component__c.Material__c in ["Titanium", "Aluminum", "Carbon Fiber", "Steel"]
- BOM__c.Quantity__c between 1 and 100
- Component__c.LeadTime__c between 30 and 180 days
Context: Tier 1 aerospace supplier manufacturing FAA-certified components for commercial aircraft (Boeing, Airbus). Strict quality standards (AS9100 certified). Complex supply chain with long lead times. Products require extensive documentation and traceability.
```

**Expected output:**
- 15 Accounts (aircraft manufacturers, tier 2 suppliers)
- 30+ Product__c records (assemblies, sub-assemblies)
- 100+ Component__c records (raw materials, parts)
- 150+ BOM__c records (parent-child relationships)

---

## Example 7: Education (Student Enrollment)

**Scenario:** University managing student enrollment and courses.

```
/demo-gen-data

Objects: Account, Contact, Course__c, Enrollment__c, Grade__c
Volume: 35
Rules:
- Contact.Type__c = "Student"
- Course__c.Department__c in ["Computer Science", "Business", "Engineering", "Arts"]
- Course__c.Credits__c in [3, 4, 6]
- Enrollment__c.Status__c in ["Enrolled", "Completed", "Dropped", "Waitlisted"]
- Grade__c.LetterGrade__c in ["A", "A-", "B+", "B", "B-", "C+", "C"]
Context: Mid-sized private university with 5000 undergrad students. Strong STEM programs. Semester-based system. Students typically take 4-5 courses per semester. Mix of freshman through seniors. Diverse student body with international students (15%).
```

**Expected output:**
- 35 Accounts (students' families/households)
- 35 Contacts (students with realistic majors/years)
- 50+ Course__c records (realistic course catalog)
- 140-175 Enrollment__c records (~4-5 per student)
- 120+ Grade__c records (completed enrollments)

---

## Example 8: Non-Profit (Donor Management)

**Scenario:** Environmental non-profit managing donors and campaigns.

```
/demo-gen-data

Objects: Account, Contact, Campaign, CampaignMember, Donation__c
Volume: 30
Rules:
- Account.Type in ["Individual", "Foundation", "Corporation"]
- Campaign.Type in ["Direct Mail", "Email", "Event", "Telemarketing"]
- Campaign.Status in ["Planned", "In Progress", "Completed"]
- CampaignMember.Status in ["Sent", "Responded", "Attended", "Donated"]
- Donation__c.Amount__c between $25 and $100,000
Context: Environmental conservation non-profit protecting endangered species and habitats. Annual budget $5M. Mix of grassroots individual donors (avg $150) and major gifts from foundations/corporations ($10k-100k). Strong digital fundraising presence. Mission: protect oceans, forests, wildlife.
```

**Expected output:**
- 30 Accounts (individuals, foundations, companies)
- 30+ Contacts (donors, board members, volunteers)
- 10 Campaigns (fundraising initiatives)
- 100+ CampaignMembers (campaign participation)
- 80+ Donation__c records (realistic giving patterns)

---

## Tips for Better Results

### 1. Be Specific with Context
❌ Bad: "Generate some retail data"
✅ Good: "Fashion brand targeting Gen Z with sustainable products, $50-200 price range, emphasis on social media presence"

### 2. Provide Realistic Constraints
```
Rules:
- Opportunity.CloseDate between today and +90 days
- Contact.Title must be VP-level or above for enterprise deals
- Product__c.Stock__c between 0 and 500 (some out of stock)
```

### 3. Use Industry-Specific Language
- Healthcare: "biomedical equipment", "clinical staff", "patient safety"
- Finance: "AUM", "fiduciary duty", "compliance", "risk assessment"
- Retail: "SKU", "inventory turnover", "COGS", "conversion rate"

### 4. Mix Volume Realistically
```
Objects: Account, Contact, Opportunity, Case
Volume: 10 Accounts, 20 Contacts, 15 Opportunities, 50 Cases
```
(Claude will distribute volumes appropriately)

---

## Advanced: Multi-Org Demos

For demos spanning multiple orgs (e.g., partner ecosystem):

```
# Org 1: Manufacturer
/demo-gen-data
Objects: Account, Product__c, PriceBook__c
Volume: 20
Context: Manufacturer of industrial equipment

# Org 2: Distributor
/demo-gen-data
Objects: Account, Product__c, Order__c
Volume: 30
Context: Regional distributor selling manufacturer's products to end customers
```

---

## Troubleshooting Common Issues

**Issue:** "Not enough records created"
**Fix:** Increase volume or check required field validation rules

**Issue:** "References not linking correctly"
**Fix:** Ensure parent objects are listed before children in Objects list

**Issue:** "Unrealistic data"
**Fix:** Add more specific context about industry, personas, typical values

**Issue:** "Deployment failed - duplicate values"
**Fix:** Check for unique constraints on fields, adjust rules

---

## Next Steps

After generating data:
1. **Verify relationships:** Run SOQL to check parent-child links
2. **Create views:** Set up list views filtered by key fields
3. **Build reports:** Showcase data with dashboards
4. **Demo narrative:** Craft storyline around generated data
5. **Iterate:** Regenerate with adjusted context for better fit