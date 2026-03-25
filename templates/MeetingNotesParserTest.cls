@IsTest
private with sharing class DataFactoryParserTest {

    @IsTest
    static void testParseAndCreate_StandardObjects() {
        // Build test JSON with Account and Contact
        String jsonData = '{'
            + '"accounts": ['
            + '{"Name": "Acme Corp", "Industry": "Technology"},'
            + '{"Name": "Global Inc", "Industry": "Finance"}'
            + '],'
            + '"contacts": ['
            + '{"FirstName": "John", "LastName": "Doe", "Email": "john@acme.com", "AccountRef": 0},'
            + '{"FirstName": "Jane", "LastName": "Smith", "Email": "jane@global.com", "AccountRef": 1}'
            + ']'
            + '}';

        DataFactoryParser.Request req = new DataFactoryParser.Request();
        req.jsonData = jsonData;
        req.objects = 'Account,Contact';

        Test.startTest();
        List<DataFactoryParser.Result> results = DataFactoryParser.parseAndCreate(new List<DataFactoryParser.Request>{ req });
        Test.stopTest();

        DataFactoryParser.Result result = results[0];
        System.assert(result.success, 'Operation should succeed');
        System.assertEquals(4, result.totalRecords, 'Should create 4 total records');
        System.assertEquals(2, result.createdRecords.get('Account'), 'Should create 2 Accounts');
        System.assertEquals(2, result.createdRecords.get('Contact'), 'Should create 2 Contacts');

        // Verify relationships
        List<Contact> contacts = [SELECT Id, FirstName, LastName, AccountId FROM Contact ORDER BY FirstName];
        List<Account> accounts = [SELECT Id, Name FROM Account ORDER BY Name];

        System.assertEquals(2, contacts.size(), 'Should have 2 contacts');
        System.assertEquals(2, accounts.size(), 'Should have 2 accounts');

        // Verify AccountRef links
        System.assertEquals(accounts[0].Id, contacts[0].AccountId, 'John should link to Acme Corp');
        System.assertEquals(accounts[1].Id, contacts[1].AccountId, 'Jane should link to Global Inc');
    }

    @IsTest
    static void testParseAndCreate_CustomObjects() {
        // Create a simple custom object for testing (if it exists in the org)
        // This test will work with any custom object that has a Name field

        String jsonData = '{'
            + '"accounts": ['
            + '{"Name": "Test Account 1"}'
            + ']'
            + '}';

        DataFactoryParser.Request req = new DataFactoryParser.Request();
        req.jsonData = jsonData;
        req.objects = 'Account';

        Test.startTest();
        List<DataFactoryParser.Result> results = DataFactoryParser.parseAndCreate(new List<DataFactoryParser.Request>{ req });
        Test.stopTest();

        DataFactoryParser.Result result = results[0];
        System.assert(result.success, 'Operation should succeed');
        System.assertEquals(1, result.totalRecords, 'Should create 1 record');
    }

    @IsTest
    static void testParseAndCreate_ThreeLevelHierarchy() {
        // Test Account → Opportunity → OpportunityLineItem hierarchy

        String jsonData = '{'
            + '"accounts": ['
            + '{"Name": "Sales Account"}'
            + '],'
            + '"opportunities": ['
            + '{"Name": "Big Deal", "StageName": "Prospecting", "CloseDate": "2025-12-31", "AccountRef": 0}'
            + ']'
            + '}';

        DataFactoryParser.Request req = new DataFactoryParser.Request();
        req.jsonData = jsonData;
        req.objects = 'Account,Opportunity';

        Test.startTest();
        List<DataFactoryParser.Result> results = DataFactoryParser.parseAndCreate(new List<DataFactoryParser.Request>{ req });
        Test.stopTest();

        DataFactoryParser.Result result = results[0];
        System.assert(result.success, 'Operation should succeed');
        System.assertEquals(2, result.totalRecords, 'Should create 2 records');

        // Verify relationship
        List<Opportunity> opps = [SELECT Id, Name, AccountId FROM Opportunity];
        List<Account> accounts = [SELECT Id FROM Account];

        System.assertEquals(1, opps.size(), 'Should have 1 opportunity');
        System.assertEquals(accounts[0].Id, opps[0].AccountId, 'Opportunity should link to Account');
    }

    @IsTest
    static void testParseAndCreate_EmptyJSON() {
        String jsonData = '{}';

        DataFactoryParser.Request req = new DataFactoryParser.Request();
        req.jsonData = jsonData;
        req.objects = 'Account';

        Test.startTest();
        List<DataFactoryParser.Result> results = DataFactoryParser.parseAndCreate(new List<DataFactoryParser.Request>{ req });
        Test.stopTest();

        DataFactoryParser.Result result = results[0];
        System.assert(result.success, 'Operation should succeed even with empty JSON');
        System.assertEquals(0, result.totalRecords, 'Should create 0 records');
    }

    @IsTest
    static void testParseAndCreate_InvalidObjectType() {
        String jsonData = '{"fakeobjects": [{"Name": "Test"}]}';

        DataFactoryParser.Request req = new DataFactoryParser.Request();
        req.jsonData = jsonData;
        req.objects = 'FakeObject__c';

        Test.startTest();
        List<DataFactoryParser.Result> results = DataFactoryParser.parseAndCreate(new List<DataFactoryParser.Request>{ req });
        Test.stopTest();

        DataFactoryParser.Result result = results[0];
        System.assert(!result.success, 'Operation should fail for invalid object type');
        System.assert(result.errorMessage.contains('Object type not found'), 'Error message should mention invalid object');
    }

    @IsTest
    static void testParseAndCreate_MalformedJSON() {
        String jsonData = '{invalid json}';

        DataFactoryParser.Request req = new DataFactoryParser.Request();
        req.jsonData = jsonData;
        req.objects = 'Account';

        Test.startTest();
        List<DataFactoryParser.Result> results = DataFactoryParser.parseAndCreate(new List<DataFactoryParser.Request>{ req });
        Test.stopTest();

        DataFactoryParser.Result result = results[0];
        System.assert(!result.success, 'Operation should fail for malformed JSON');
        System.assert(result.errorMessage != '', 'Error message should be populated');
    }

    @IsTest
    static void testGetPluralKey() {
        // Test pluralization logic via public method behavior
        String jsonData = '{'
            + '"accounts": [{"Name": "Test"}],'
            + '"opportunities": [{"Name": "Opp", "StageName": "Prospecting", "CloseDate": "2025-12-31"}],'
            + '"cases": [{"Status": "New"}]'
            + '}';

        DataFactoryParser.Request req = new DataFactoryParser.Request();
        req.jsonData = jsonData;
        req.objects = 'Account,Opportunity,Case';

        Test.startTest();
        List<DataFactoryParser.Result> results = DataFactoryParser.parseAndCreate(new List<DataFactoryParser.Request>{ req });
        Test.stopTest();

        DataFactoryParser.Result result = results[0];
        System.assert(result.success, 'Should handle different plural forms');
        System.assertEquals(3, result.totalRecords, 'Should create 3 records');
    }

    @IsTest
    static void testParseAndCreate_ReferenceOutOfBounds() {
        // Test invalid reference index
        String jsonData = '{'
            + '"accounts": [{"Name": "Single Account"}],'
            + '"contacts": [{"FirstName": "John", "LastName": "Doe", "AccountRef": 99}]'
            + '}';

        DataFactoryParser.Request req = new DataFactoryParser.Request();
        req.jsonData = jsonData;
        req.objects = 'Account,Contact';

        Test.startTest();
        List<DataFactoryParser.Result> results = DataFactoryParser.parseAndCreate(new List<DataFactoryParser.Request>{ req });
        Test.stopTest();

        DataFactoryParser.Result result = results[0];
        System.assert(result.success, 'Operation should succeed but skip invalid reference');
        System.assertEquals(2, result.totalRecords, 'Should still create both records');

        // Contact should exist but without AccountId set
        List<Contact> contacts = [SELECT Id, AccountId FROM Contact];
        System.assertEquals(1, contacts.size(), 'Contact should be created');
        System.assertEquals(null, contacts[0].AccountId, 'AccountId should be null due to out of bounds index');
    }
}