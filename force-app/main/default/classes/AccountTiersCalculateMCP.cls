global with sharing class AccountTiersCalculateMCP {
 
    global class Request {
        @invokeableVariable(required=true label='Account Name' description='The name of the account to calculate MCP for.')
        global String accountName;
    }

    global class Response {
        @invokeableVariable(label='Account Revenue' description='The total revenue for the account.')
        global Decimal accountRevenue;

        @invokeableVariable(label='Account Tier' description='The tier of the account based on revenue.')
        global String accountTier;
    }

    @invokeableMethod(label='Calculate Account Tier' description='Calculate the tier for a given account based on revenue.')
    global static Response calculateAccountTier(List<Request> requests){
        Response response = new Response();
        Map<String,Account> accountMap = new Map<String,Account>();
        if(requests.isEmpty()){
            response.accountRevenue = 0;
            response.accountTier = 'No Account Provided';
        }
        else{
            for(Account acc : [SELECT Id,Name,AnnualRevenue FROM Account WHERE Name IN :requests]){
                accountMap.put(acc.Name, acc);
            }
            for(Request req: requests){
                if(req.accountName == null || req.accountName.trim() ==''){
                    response.accountRevenue = 0;
                    response.accountTier = 'No Account Provided';
                }
                else{
                    Account acc = accountMap.get(req.accountName);
                    if(acc == Null){
                        response.accountRevenue = 0;
                        response.accountTier = 'No Account Provided';
                    }
                    else{
                        response.accountRevenue = acc.AnnualRevenue;
                        if(acc.AnnualRevenue >= 1000000){
                            response.accountTier = 'Platinum';
                        }
                        else if(acc.AnnualRevenue >= 500000){
                            response.accountTier = 'Gold';
                        }
                        else if(acc.AnnualRevenue >= 100000){
                            response.accountTier = 'Silver';
                        }
                        else{
                            response.accountTier = 'Bronze';
                        }
                    }
                }
            }
        }
        return response;
    }
}