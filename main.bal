import ballerina/http;
import ballerina/lang.value;

// Configuration for OpenWeatherMap API key
configurable string openWeatherApiKey = ?;

// HTTP clients for external APIs
final http:Client geoLocationClient = check new ("http://api.openweathermap.org");
final http:Client weatherClient = check new ("https://api.openweathermap.org");

// HTTP service for weather API
service /weather on new http:Listener(8080) {

    // Get weather information by city name
    resource function get [string cityName]() returns WeatherInfo|ErrorResponse|error {
        
        // Step 1: Get geographic coordinates for the city
        GeoLocation[]|error geoResponse = getGeoLocation(cityName);
        
        if geoResponse is error {
            return {
                message: "Failed to get location data: " + geoResponse.message(),
                code: 500
            };
        }
        
        if geoResponse.length() == 0 {
            return {
                message: "City not found",
                code: 404
            };
        }
        
        // Use the first location result
        GeoLocation location = geoResponse[0];
        
        // Step 2: Get weather data using coordinates
        WeatherResponse|error weatherResponse = getWeatherData(location.lat, location.lon);
        
        if weatherResponse is error {
            return {
                message: "Failed to get weather data: " + weatherResponse.message(),
                code: 500
            };
        }
        
        // Step 3: Transform and return weather information
        WeatherInfo weatherInfo = transformWeatherData(weatherResponse, location);
        return weatherInfo;
    }
}

// Function to get geographic location data
function getGeoLocation(string cityName) returns GeoLocation[]|error {
    
    string geoPath = string `/geo/1.0/direct?q=${cityName}&limit=1&appid=${openWeatherApiKey}`;
    http:Response response = check geoLocationClient->get(path = geoPath);
    
    json responseJson = check response.getJsonPayload();
    GeoLocation[] locations = check value:fromJsonWithType(responseJson);
    
    return locations;
}

// Function to get weather data using coordinates
function getWeatherData(decimal latitude, decimal longitude) returns WeatherResponse|error {
    
    string weatherPath = string `/data/2.5/weather?lat=${latitude}&lon=${longitude}&appid=${openWeatherApiKey}`;
    http:Response response = check weatherClient->get(path = weatherPath);
    
    json responseJson = check response.getJsonPayload();
    WeatherResponse weatherData = check value:fromJsonWithType(responseJson);
    
    return weatherData;
}

// Function to transform weather data to API response format
function transformWeatherData(WeatherResponse weatherResponse, GeoLocation location) returns WeatherInfo {
    
    WeatherCondition primaryWeather = weatherResponse.weather[0];
    MainWeatherData mainData = weatherResponse.main;
    WindData? windData = weatherResponse.wind;
    CloudData? cloudData = weatherResponse.clouds;
    
    WeatherInfo weatherInfo = {
        cityName: location.name,
        country: location.country,
        latitude: location.lat,
        longitude: location.lon,
        weatherMain: primaryWeather.main,
        weatherDescription: primaryWeather.description,
        temperature: mainData.temp,
        feelsLike: mainData.feels_like,
        tempMin: mainData.temp_min,
        tempMax: mainData.temp_max,
        humidity: mainData.humidity,
        pressure: mainData.pressure,
        windSpeed: windData?.speed,
        windDirection: windData?.deg,
        cloudiness: cloudData?.all,
        visibility: weatherResponse.visibility
    };
    
    return weatherInfo;
}