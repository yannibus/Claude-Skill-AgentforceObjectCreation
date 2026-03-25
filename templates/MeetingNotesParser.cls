public with sharing class MeetingNotesParser {

    @InvocableMethod(
        label='Parse Meeting Notes JSON'
        description='Parse JSON from PromptTemplate and return SObject collections to Flow'
        category='Meeting Notes'
    )
    public static List<Result> parseJSON(List<Request> requests) {
        Request req = requests[0];
        Result result = new Result();

        // Initialize collections
        result.tasksList = new List<Task>();
        result.eventsList = new List<Event>();
        result.opportunitiesList = new List<Opportunity>();
        result.opportunityLineItemsList = new List<OpportunityLineItem>();

        try {
            // Parse JSON
            Map<String, Object> jsonMap = (Map<String, Object>) JSON.deserializeUntyped(req.jsonData);

            // Get Standard Pricebook ID (needed for Opportunities and OpportunityLineItems)
            Id standardPricebookId = getStandardPricebookId();

            // Parse Tasks
            if (jsonMap.containsKey('tasks')) {
                result.tasksList = parseTasks((List<Object>) jsonMap.get('tasks'));
            }

            // Parse Events
            if (jsonMap.containsKey('events')) {
                result.eventsList = parseEvents((List<Object>) jsonMap.get('events'));
            }

            // Parse Opportunities
            if (jsonMap.containsKey('opportunities')) {
                result.opportunitiesList = parseOpportunities((List<Object>) jsonMap.get('opportunities'), standardPricebookId);
            }

            // Parse OpportunityLineItems (with ProductName resolution)
            if (jsonMap.containsKey('opportunitylineitems')) {
                result.opportunityLineItemsList = parseOpportunityLineItems(
                    (List<Object>) jsonMap.get('opportunitylineitems'),
                    standardPricebookId
                );
            }

            result.success = true;

        } catch (Exception e) {
            result.success = false;
            result.errorMessage = e.getMessage() + '\n' + e.getStackTraceString();
            System.debug('MeetingNotesParser Error: ' + result.errorMessage);
        }

        return new List<Result>{ result };
    }

    // Get Standard Pricebook ID
    private static Id getStandardPricebookId() {
        List<Pricebook2> pbs = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1];
        if (pbs.isEmpty()) {
            throw new MeetingNotesException('Standard Pricebook not found in org');
        }
        return pbs[0].Id;
    }

    // Parse Tasks from JSON
    private static List<Task> parseTasks(List<Object> tasksList) {
        List<Task> tasks = new List<Task>();
        for (Object taskObj : tasksList) {
            Map<String, Object> taskMap = (Map<String, Object>) taskObj;
            Task t = new Task();

            // Map fields dynamically
            for (String fieldName : taskMap.keySet()) {
                Object fieldValue = taskMap.get(fieldName);
                if (fieldValue != null && !fieldName.endsWith('Ref')) {
                    try {
                        t.put(fieldName, fieldValue);
                    } catch (Exception e) {
                        System.debug('Warning: Could not set field ' + fieldName + ' on Task: ' + e.getMessage());
                    }
                }
            }

            tasks.add(t);
        }
        return tasks;
    }

    // Parse Events from JSON
    private static List<Event> parseEvents(List<Object> eventsList) {
        List<Event> events = new List<Event>();
        for (Object eventObj : eventsList) {
            Map<String, Object> eventMap = (Map<String, Object>) eventObj;
            Event evt = new Event();

            // Map fields dynamically
            for (String fieldName : eventMap.keySet()) {
                Object fieldValue = eventMap.get(fieldName);
                if (fieldValue != null && !fieldName.endsWith('Ref')) {
                    try {
                        // Map StartDateTime to ActivityDateTime (required field for Event)
                        if (fieldName == 'StartDateTime') {
                            evt.ActivityDateTime = (DateTime) fieldValue;
                        } else if (fieldName == 'EndDateTime') {
                            evt.EndDateTime = (DateTime) fieldValue;
                        } else {
                            evt.put(fieldName, fieldValue);
                        }
                    } catch (Exception e) {
                        System.debug('Warning: Could not set field ' + fieldName + ' on Event: ' + e.getMessage());
                    }
                }
            }

            // Ensure ActivityDateTime is set (required field)
            if (evt.ActivityDateTime == null && eventMap.containsKey('StartDateTime')) {
                String startStr = (String) eventMap.get('StartDateTime');
                try {
                    evt.ActivityDateTime = DateTime.valueOf(startStr.replace('T', ' ').replace('Z', ''));
                } catch (Exception e) {
                    System.debug('Warning: Could not parse StartDateTime: ' + startStr);
                }
            }

            // Calculate EndDateTime if DurationInMinutes is provided
            if (evt.EndDateTime == null && evt.ActivityDateTime != null && eventMap.containsKey('DurationInMinutes')) {
                Integer duration = (Integer) eventMap.get('DurationInMinutes');
                evt.EndDateTime = evt.ActivityDateTime.addMinutes(duration);
            }

            events.add(evt);
        }
        return events;
    }

    // Parse Opportunities from JSON
    private static List<Opportunity> parseOpportunities(List<Object> oppsList, Id standardPricebookId) {
        List<Opportunity> opportunities = new List<Opportunity>();
        for (Object oppObj : oppsList) {
            Map<String, Object> oppMap = (Map<String, Object>) oppObj;
            Opportunity opp = new Opportunity();

            // Set Pricebook2Id to Standard Pricebook (required for OpportunityLineItems)
            opp.Pricebook2Id = standardPricebookId;

            // Map fields dynamically
            for (String fieldName : oppMap.keySet()) {
                Object fieldValue = oppMap.get(fieldName);
                if (fieldValue != null && !fieldName.endsWith('Ref')) {
                    try {
                        // Handle Date fields (CloseDate comes as String "YYYY-MM-DD")
                        if (fieldName == 'CloseDate' && fieldValue instanceof String) {
                            opp.CloseDate = Date.valueOf((String) fieldValue);
                        } else {
                            opp.put(fieldName, fieldValue);
                        }
                    } catch (Exception e) {
                        System.debug('Warning: Could not set field ' + fieldName + ' on Opportunity: ' + e.getMessage());
                    }
                }
            }

            // Ensure required fields are set
            if (opp.CloseDate == null) {
                opp.CloseDate = Date.today().addDays(30); // Default to 30 days from now
            }
            if (String.isBlank(opp.Name)) {
                opp.Name = 'Generated Opportunity';
            }
            if (String.isBlank(opp.StageName)) {
                opp.StageName = 'Prospecting';
            }

            // Set default IsPrivate if not set
            if (opp.IsPrivate == null) {
                opp.IsPrivate = false;
            }

            opportunities.add(opp);
        }
        return opportunities;
    }

    // Parse OpportunityLineItems from JSON (with ProductName resolution)
    private static List<OpportunityLineItem> parseOpportunityLineItems(List<Object> lineItemsList, Id standardPricebookId) {
        List<OpportunityLineItem> lineItems = new List<OpportunityLineItem>();

        // Collect all product names to query
        Set<String> productNames = new Set<String>();
        for (Object itemObj : lineItemsList) {
            Map<String, Object> itemMap = (Map<String, Object>) itemObj;
            if (itemMap.containsKey('ProductName')) {
                productNames.add((String) itemMap.get('ProductName'));
            }
        }

        // Query Products and PricebookEntries
        Map<String, Id> productNameToId = new Map<String, Id>();
        Map<String, Id> productNameToPricebookEntryId = new Map<String, Id>();
        Map<String, Decimal> productNameToUnitPrice = new Map<String, Decimal>();

        if (!productNames.isEmpty()) {
            // Query Product2
            List<Product2> products = [SELECT Id, Name FROM Product2 WHERE Name IN :productNames];
            Set<Id> productIds = new Set<Id>();
            for (Product2 prod : products) {
                productNameToId.put(prod.Name, prod.Id);
                productIds.add(prod.Id);
            }

            // Query PricebookEntry for Standard Pricebook
            List<PricebookEntry> pbes = [
                SELECT Id, Product2Id, Product2.Name, UnitPrice
                FROM PricebookEntry
                WHERE Product2Id IN :productIds
                AND Pricebook2Id = :standardPricebookId
                AND IsActive = true
            ];

            for (PricebookEntry pbe : pbes) {
                productNameToPricebookEntryId.put(pbe.Product2.Name, pbe.Id);
                productNameToUnitPrice.put(pbe.Product2.Name, pbe.UnitPrice);
            }
        }

        // Build OpportunityLineItems
        for (Object itemObj : lineItemsList) {
            Map<String, Object> itemMap = (Map<String, Object>) itemObj;
            OpportunityLineItem oli = new OpportunityLineItem();

            String productName = (String) itemMap.get('ProductName');

            // Set Product2Id and PricebookEntryId based on ProductName
            if (productName != null && productNameToId.containsKey(productName)) {
                oli.Product2Id = productNameToId.get(productName);
                oli.PricebookEntryId = productNameToPricebookEntryId.get(productName);

                // Set UnitPrice from PricebookEntry if not provided in JSON
                if (!itemMap.containsKey('UnitPrice') || itemMap.get('UnitPrice') == null) {
                    oli.UnitPrice = productNameToUnitPrice.get(productName);
                }
            } else {
                System.debug('Warning: Product not found for ProductName: ' + productName);
                continue; // Skip this line item
            }

            // Map other fields dynamically
            for (String fieldName : itemMap.keySet()) {
                Object fieldValue = itemMap.get(fieldName);
                if (fieldValue != null && !fieldName.equals('ProductName') && !fieldName.endsWith('Ref')) {
                    try {
                        oli.put(fieldName, fieldValue);
                    } catch (Exception e) {
                        System.debug('Warning: Could not set field ' + fieldName + ' on OpportunityLineItem: ' + e.getMessage());
                    }
                }
            }

            lineItems.add(oli);
        }

        return lineItems;
    }

    // Input wrapper
    public class Request {
        @InvocableVariable(required=true label='JSON Data' description='JSON output from PromptTemplate')
        public String jsonData;
    }

    // Output wrapper - Returns SObject collections to Flow
    public class Result {
        @InvocableVariable(label='Success' description='Whether parsing succeeded')
        public Boolean success;

        @InvocableVariable(label='Tasks List' description='List of Task records to create in Flow')
        public List<Task> tasksList;

        @InvocableVariable(label='Events List' description='List of Event records to create in Flow')
        public List<Event> eventsList;

        @InvocableVariable(label='Opportunities List' description='List of Opportunity records to create in Flow')
        public List<Opportunity> opportunitiesList;

        @InvocableVariable(label='Opportunity Line Items List' description='List of OpportunityLineItem records to create in Flow')
        public List<OpportunityLineItem> opportunityLineItemsList;

        @InvocableVariable(label='Error Message' description='Error details if parsing failed')
        public String errorMessage;
    }

    // Custom exception
    public class MeetingNotesException extends Exception {}
}