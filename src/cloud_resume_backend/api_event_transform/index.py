import json
import logging
import base64
from ip_geolocation import get_geolocation

logger = logging.getLogger()
logger.setLevel(logging.INFO)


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
    geolocation = get_geolocation(ip_address)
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
