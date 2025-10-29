# API Aggregator - Daily Dashboard Service

A Ballerina-based API aggregator that fetches data from multiple public APIs and combines them into a single, unified dashboard response.

## Features

This service provides a `/dashboard` endpoint that aggregates:

- **Weather data** from wttr.in
- **Top news headlines** from NewsAPI.org
- **Currency exchange rates** from ExchangeRate-API

## Prerequisites

- Ballerina Swan Lake (2201.x.x)
- A valid NewsAPI key (get one free at https://newsapi.org)

## Configuration

Set your NewsAPI key in `Config.toml`:

```toml
NEWS_API_KEY='your_api_key_here'
```

## Running the Service

1. Build the project:

```bash
bal build
```

2. Run the service:

```bash
bal run
```

The service will start on port 9090.

## API Usage

### Get Dashboard Data

**Endpoint:** `GET /dashboard?city={cityName}`

**Example Request:**

```bash
curl "http://localhost:9090/dashboard?city=London"
```

**Example Response:**

```json
{
  "city": "London",
  "weather_summary": "15°C, Partly cloudy",
  "top_headline": "Breaking news headline here",
  "currency_rate_summary": "1 USD = 290.5 LKR / 0.92 EUR"
}
```

### Parameters

- `city` (required): The city name for weather data (e.g., "London", "NewYork", "Tokyo")

## Architecture

The service uses Ballerina's **worker** feature to make concurrent API calls, improving performance by fetching data from all three APIs in parallel.

### APIs Used

1. **Weather API**: https://wttr.in - Free weather data
2. **News API**: https://newsapi.org - News headlines
3. **Exchange Rate API**: https://exchangerate-api.com - Currency conversion rates

## Error Handling

The service includes comprehensive error handling:

- Returns fallback messages if any API fails
- Safely handles missing or malformed data
- Logs all requests for debugging

## Testing

Test the service with different cities:

```bash
curl "http://localhost:9090/dashboard?city=Paris"
curl "http://localhost:9090/dashboard?city=Tokyo"
curl "http://localhost:9090/dashboard?city=NewYork"
```

## Project Structure

```
api_aggregator/
├── main.bal           # Main service implementation
├── Config.toml        # Configuration file
├── Ballerina.toml     # Project metadata
└── Dependencies.toml  # Auto-generated dependencies
```

## Learn More

- [Ballerina Documentation](https://ballerina.io/learn/)
- [Ballerina HTTP Module](https://lib.ballerina.io/ballerina/http/latest)
- [Ballerina Workers](https://ballerina.io/learn/by-example/workers/)
