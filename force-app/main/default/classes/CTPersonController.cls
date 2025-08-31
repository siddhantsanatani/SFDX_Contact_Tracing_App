
public with sharing class CTPersonController {

    public static String getToken(String mobileNo){
        Blob value = Blob.valueOf(mobileNo);
        Blob hash = Crypto.generateDigest('MD5', value);
        // return encoded string
        return EncodingUtil.base64Encode(hash);
    }

    public static List<Person__c> getRecentHealthChanges() {
        return [SELECT Id,CreatedById,Mobile__c,Name,Status_Update_Date__c,
        Health_Status__c,IsDeleted,Token__c,OwnerId,CreatedDate FROM Person__c ORDER BY Status_Update_Date__c DESC NULLS LAST LIMIT 100] ;
    }

    public static List<Person__c> searchPeople(String searchTerm) {
        String searchKeyword = '%'+searchTerm+'%';
        return [SELECT Id,CreatedById,Mobile__c,Name,Status_Update_Date__c,
        Health_Status__c,IsDeleted,Token__c,OwnerId,CreatedDate 
        FROM Person__c 
        WHERE (Name LIKE :searchKeyword OR Mobile__c like :searchKeyword OR Token__c like :searchKeyword)
        ORDER BY Status_Update_Date__c DESC NULLS LAST] ;
    }

    public static Person__c getPersonById(String personId) {
        return [SELECT Id,CreatedById,Mobile__c,Name,Status_Update_Date__c,
        Health_Status__c,IsDeleted,Token__c,OwnerId,CreatedDate 
        FROM Person__c 
        WHERE Id = :personId]?.get(0) ;
    }

    public static Map<String, Integer> getHealthStatusCount() {
        Map<String, Integer> healthCountMap = new Map<String, Integer>();
        for(AggregateResult ar : [SELECT Health_Status__c, COUNT(Id) total 
                                    FROM Person__c 
                                    GROUP BY Health_Status__c]){
            String healthStatus = String.valueOf(ar.get('Health_Status__c'));
            Integer count = Integer.valueOf(ar.get('total'));
            healthCountMap.put(healthStatus, count);
        }
        return healthCountMap;
    }

}
