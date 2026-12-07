import json
import logging
import base64
import requests
from datetime import datetime

# Initialize the logger
logger = logging.getLogger()
logger.setLevel(logging.INFO)

def _get_ip_geolocation(ip_address: str):
  try:
    r = requests.get(f'http://ip-api.com/json/{ip_address}')
    r.raise_for_status()
    data = r.json()

    return {
      "country": data.get("country"),
      "countryCode": data.get("countryCode"),
      "region": data.get("region"),
      "regionName": data.get("regionName"),
      "city": data.get("city"),
      "zip": data.get("zip"),
      "lat": data.get("lat"),
      "lon": data.get("lon"),
      "timezone": data.get("timezone"),
    }
  except:
    return {}

def _format_record(record: dict) -> dict:
  try:
    request_context = record.get('requestContext', {})
    http = request_context.get("http", {})

    request_id = request_context.get('requestId')
    request_time = request_context.get('time')
    request_datetime = datetime.strptime(request_time, "%d/%b/%Y:%H:%M:%S %z")
    request_epoch = request_context.get('timeEpoch')
    
    source_ip = http.get('sourceIp')
    user_agent = http.get('userAgent')

    return {
      "requestId": request_id,
      "time": request_datetime.isoformat(),
      "epoch": request_epoch,
      "sourceIp": source_ip,
      "userAgent": user_agent
    }

  except Exception as e:
    logger.exception(f"Error formatting record: {e}")
    raise e

def lambda_handler(event, context):
  output = []

  for record in event['records']:
    payload = json.loads(base64.b64decode(record['data']).decode('utf-8'))

    formatted_payload = _format_record(payload)

    ip_address = formatted_payload.get("sourceIp")
    geolocation_data = _get_ip_geolocation(ip_address)
    formatted_payload.update(geolocation_data)

    output_record = {
      'recordId': record['recordId'],
      'result': 'Ok',
      'data': base64.b64encode(json.dumps(formatted_payload).encode('utf-8')).decode('utf-8')
    }
    output.append(output_record)

  print('Successfully processed {} records.'.format(len(event['records'])))
  return {'records': output}