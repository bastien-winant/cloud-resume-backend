import base64
import json
from ip_geolocation import get_ip_geolocation
import logging

logger = logging.getLogger()
logger.setLevel(logging.INFO)


def lambda_handler(event, _):
  logger.info("Received event: %s", json.dumps(event, indent=2))
  
  output = []

  for record in event['records']:
    payload = base64.b64decode(record['data']).decode('utf-8')
    data = json.loads(payload)

    try:
      source_ip = data.get("sourceIp")
      geo_location = get_ip_geolocation(source_ip)
      data.update(geo_location)
    except Exception:
      logger.exception("Unable to retrieve geolocation data.")

    data_str = json.dumps(data)

    output_record = {
      'recordId': record['recordId'],
      'result': 'Ok',
      'data': base64.b64encode(data_str.encode('utf-8')).decode('utf-8')
    }
    output.append(output_record)

  return {'records': output}