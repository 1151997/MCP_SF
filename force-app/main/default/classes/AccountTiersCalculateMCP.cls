global with sharing class AccountTiersCalculateMCP {
 
    global class Request {
        @InvocableVariable(required=true label='Account Name' description='The name of the account to calculate MCP for.')
        global String accountName;
    }

    global class Response {
        @InvocableVariable(label='Account Revenue' description='The total revenue for the account.')
        global Decimal accountRevenue;

        @InvocableVariable(label='Account Tier' description='The tier of the account based on revenue.')
        global String accountTier;
    }

    @InvocableMethod(label='Calculate Account Tier' description='Calculate the tier for a given account based on revenue.')
    global static List<Response> calculateAccountTier(List<Request> requests){
        List<Response> responses = new List<Response>();
        Map<String,Account> accountMap = new Map<String,Account>();
        List<String> accountNames = new List<String>();

        if(requests == null || requests.isEmpty()){
            Response response = new Response();
            response.accountRevenue = 0;
            response.accountTier = 'No Account Provided';
            responses.add(response);
        }
        else{
            for(Request req : requests){
                if(req != null && req.accountName != null && req.accountName.trim() != ''){
                    accountNames.add(req.accountName);
                }
            }

            if(!accountNames.isEmpty()){
                for(Account acc : [SELECT Id,Name,AnnualRevenue FROM Account WHERE Name IN :accountNames]){
                    accountMap.put(acc.Name, acc);
                }
            }

            for(Request req: requests){
                Response response = new Response();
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
                responses.add(response);
            }
        }
        return responses;
    }
}