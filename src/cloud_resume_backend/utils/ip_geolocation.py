import requests

def get_geolocation(ip_address: str) -> dict:
  base_url = "http://ip-api.com/json"
  response = requests.get(f"{base_url}/{ip_address}")

  if not response.ok:
    return {}

  data = response.json()

  if data.get("status") != "success":
    return {}

  geolocation = {
    "country": data.get("country", ""),
    "countryCode": data.get("countryCode", ""),
    "region": data.get("region", ""),
    "regionName": data.get("regionName", ""),
    "city": data.get("city", ""),
    "zip": data.get("zip", ""),
    "lat": data.get("lat"),
    "lon": data.get("lon"),
    "timezone": data.get("timezone", "")
  }

  return geolocation