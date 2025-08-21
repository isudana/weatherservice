// Geographic location data structure
public type GeoLocation record {
    string name;
    record {} local_names?;
    decimal lat;
    decimal lon;
    string country;
    string state?;
};

// Weather data structures
public type Coordinates record {
    decimal lon;
    decimal lat;
};

public type WeatherCondition record {
    int id;
    string main;
    string description;
    string icon;
};

public type MainWeatherData record {
    decimal temp;
    decimal feels_like;
    decimal temp_min;
    decimal temp_max;
    int pressure;
    int humidity;
};

public type WindData record {
    decimal speed;
    int deg;
};

public type CloudData record {
    int all;
};

public type SystemData record {
    int 'type?;
    int id?;
    string country;
    int sunrise;
    int sunset;
};

public type WeatherResponse record {
    Coordinates coord;
    WeatherCondition[] weather;
    string base;
    MainWeatherData main;
    int visibility;
    WindData wind?;
    CloudData clouds?;
    int dt;
    SystemData sys;
    int timezone;
    int id;
    string name;
    int cod;
};

// API response structure
public type WeatherInfo record {
    string cityName;
    string country;
    decimal latitude;
    decimal longitude;
    string weatherMain;
    string weatherDescription;
    decimal temperature;
    decimal feelsLike;
    decimal tempMin;
    decimal tempMax;
    int humidity;
    int pressure;
    decimal? windSpeed;
    int? windDirection;
    int? cloudiness;
    int visibility;
};

public type ErrorResponse record {
    string message;
    int code;
};