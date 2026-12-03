import json
import logging
import base64
import requests

logger = logging.getLogger()
logger.setLevel(logging.INFO)

def _get_geolocation(ip_address: str) -> dict:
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


def _format_record(record: dict) -> dict:
  headers = record.get("headers", {})
  request_context = record.get("requestContext", {})
  http_request = request_context.get("http", {})

  user_agent = headers.get("user-agent")
  request_id = request_context.get("requestId")
  request_time = request_context.get("time")
  request_epoch = request_context.get("timeEpoch")
  source_ip = http_request.get("sourceIp")

  return {
    "requestId": request_id,
    "epoch": request_epoch,
    "dateTime": request_time,
    "userAgent": user_agent,
    "sourceIp": source_ip
  }


def lambda_handler(event, _):
  logger.info("Request: %s", event)

  output = []

  for record in event['records']:
    payload = base64.b64decode(record['data']).decode('utf-8')
    payload_data = json.loads(payload)

    formatted_payload_data = _format_record(payload_data)

    ip_address = formatted_payload_data.get("sourceIp")
    geolocation = _get_geolocation(ip_address)
    formatted_payload_data.update(geolocation)

    formatted_payload = json.dumps(formatted_payload_data)

    output_record = {
      'recordId': record['recordId'],
      'result': 'Ok',
      'data': base64.b64encode(formatted_payload.encode('utf-8')).decode('utf-8')
    }
    output.append(output_record)

  logger.info('Successfully processed {} records.'.format(len(event['records'])))
  return {'records': output}
