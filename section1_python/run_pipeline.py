import logging
import os
import yaml
from open_weather import get_uk_weather

# I've built this file as a demonstration of I might structure a simple pipeline script that calls the function we created in open_weather.py.

log_path = "logs/pipeline.log"
os.makedirs(os.path.dirname(log_path), exist_ok=True)

logging.basicConfig(
    level=logging.INFO, 
    format='%(asctime)s - %(levelname)s - %(message)s',
    filename= log_path,
    filemode='a'
)

# Also log to console so you can see progress in the terminal
console = logging.StreamHandler()
console.setLevel(logging.INFO)
logging.getLogger('').addHandler(console)

if __name__ == "__main__":
    get_uk_weather()