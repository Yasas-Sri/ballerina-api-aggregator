import ballerina/http;
import ballerina/log;

// Configuration 
configurable string NEWS_API_KEY = ?;

//  Data Models 

type WeatherDesc record {
    string value;
};

type WeatherCondition record {
    string temp_C?;
    WeatherDesc[] weatherDesc?;
};

type WeatherResponse record {
    WeatherCondition[] current_condition?;
};

type NewsArticle record {
    string? title;
    string? description;
    string? url;
};

type NewsResponse record {
    NewsArticle[] articles?;
};

type RateResponse record {
    map<float>? rates;
};

type DashboardResponse record {
    string city;
    string weather_summary;
    string top_headline;
    string currency_rate_summary;
};

// Listener 
listener http:Listener dashboardListener = new (9090);

// Service 
service / on dashboardListener {

    resource function get dashboard(string city) returns DashboardResponse|error {
        log:printInfo("Received dashboard request for city: " + city);

        // Create API clients
        final http:Client weatherClient = check new ("https://wttr.in");
        final http:Client newsClient = check new ("https://newsapi.org");
        final http:Client exchangeClient = check new ("https://api.exchangerate-api.com");

        map<string> headers = {"User-Agent": "curl"};

        // Workers (run in parallel)

        worker WeatherWorker returns WeatherResponse|error {
            string path = string `/${city}?format=j1`;
            http:Response resp = check weatherClient->get(path, headers);
            json data = check resp.getJsonPayload();
            return check data.cloneWithType(WeatherResponse);
        }

        worker NewsWorker returns NewsResponse|error {
            string path = string `/v2/top-headlines?country=us&pageSize=1&apiKey=${NEWS_API_KEY}`;
            http:Response resp = check newsClient->get(path);
            json data = check resp.getJsonPayload();
            return check data.cloneWithType(NewsResponse);
        }

        worker ExchangeWorker returns RateResponse|error {
            http:Response resp = check exchangeClient->get("/v4/latest/USD");
            json data = check resp.getJsonPayload();
            return check data.cloneWithType(RateResponse);
        }

        // Await all 
        WeatherResponse|error weatherRes = wait WeatherWorker;
        NewsResponse|error newsRes = wait NewsWorker;
        RateResponse|error rateRes = wait ExchangeWorker;

        // Extract safely 
        string weatherSummary = "No weather data";
        if weatherRes is WeatherResponse {
            WeatherCondition[]? currentConditions = weatherRes.current_condition;
            if currentConditions is WeatherCondition[] && currentConditions.length() > 0 {
                string temp = currentConditions[0].temp_C ?: "N/A";
                string desc = "N/A";
                WeatherDesc[]? weatherDescList = currentConditions[0].weatherDesc;
                if weatherDescList is WeatherDesc[] && weatherDescList.length() > 0 {
                    desc = weatherDescList[0].value;
                }
                weatherSummary = string `${temp}°C, ${desc}`;
            }
        }

        string headline = "No headline available";
        if newsRes is NewsResponse {
            NewsArticle[]? articles = newsRes.articles;
            if articles is NewsArticle[] && articles.length() > 0 {
                headline = articles[0].title ?: "No headline found";
            }
        }

        string rateSummary = "No exchange data";
        if rateRes is RateResponse && rateRes.rates is map<float> {
            float lkr = rateRes.rates["LKR"] ?: 0.0;
            float eur = rateRes.rates["EUR"] ?: 0.0;
            rateSummary = string `1 USD = ${lkr} LKR / ${eur} EUR`;
        }

        // Combine 
        DashboardResponse result = {
            city: city,
            weather_summary: weatherSummary,
            top_headline: headline,
            currency_rate_summary: rateSummary
        };

        return result;
    }
}
