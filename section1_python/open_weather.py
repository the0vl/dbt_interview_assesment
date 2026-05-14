import os
import yaml
import requests
import pandas as pd
import logging
from datetime import datetime
from dotenv import load_dotenv

logger = logging.getLogger(__name__)

# I've set this up in two steps:
# First I use the geocoding endpoint to get the lat/lon for each city, 
# Then I use those coordinates to call the current weather endpoint. 
# This is because the current weather endpoint requires lat/lon rather than city name.

def load_config(section='weather_data', config_path="config.yml"):
    with open(config_path, "r") as f:
        full_config = yaml.safe_load(f)
        return full_config.get(section, {})

def get_uk_weather():
    # Looks for .env in the current directory (section1_python)
    load_dotenv() 
    API_KEY = os.getenv('OPENWEATHER_API_KEY')
    config = load_config()
    
    if not API_KEY:
        logger.error("API Key missing! Ensure .env is in this folder.")
        return

    all_weather_data = []
    current_time = datetime.now().strftime("%Y-%m-%d %H:%M:%S")

    for city in config['locations']:
        try:
            # Geocoding (to get lat/lon for the required endpoint)
            geo_params = {
                'q': f"{city},{config['api']['country_code']}",
                'limit': 1,
                'appid': API_KEY
            }
            geo_data = requests.get(config['api']['geo_url'], params=geo_params).json()
            
            if not geo_data:
                continue
            lat, lon = geo_data[0]['lat'], geo_data[0]['lon']

            # Get Current Weather API based on the lat/lon from geocoding
            weather_params = {
                'lat': lat, 
                'lon': lon, 
                'appid': API_KEY, 
                'units': config['api']['units']
            }
            w_data = requests.get(config['api']['weather_url'], params=weather_params).json()

            # Mapping fields specified in the questions to our output structure
            all_weather_data.append({
                "timestamp": current_time,
                "city": city,
                "temperature": w_data['main'].get('temp'),
                "feels_like": w_data['main'].get('feels_like'),
                "pressure": w_data['main'].get('pressure'),
                "humidity": w_data['main'].get('humidity'),
                "wind_speed": w_data['wind'].get('speed')
            })
            logger.info(f"Fetched data for {city}")

        except Exception as e:
            logger.error(f"Error for {city}: {e}")

    if all_weather_data:
        df = pd.DataFrame(all_weather_data)
        output_file = config['output']['filename']
        os.makedirs(os.path.dirname(output_file), exist_ok=True)
        # Append mode with header only if file doesn't exist
        file_exists = os.path.isfile(output_file)
        df.to_csv(output_file, mode='a', index=False, header=not file_exists)
        logger.info(f"Appended results to {output_file}")