import logging
import base64
import json
from ip_geolocation import get_geolocation


logger = logging.getLogger()
logger.setLevel(logging.INFO)


def format_record(record: dict) -> dict:
	headers = record.get("headers", {})
	request_context = record.get("requestContext", {})
	http_request = request_context.get("http", {})
	
	request_id = request_context.get("requestId")
	request_epoch = request_context.get("timeEpoch")
	request_time = request_context.get("time", "")
	
	source_ip = http_request.get("sourceIp", "")
	user_agent = headers.get("user-agent", "")
	referrer = headers.get("referer", "")
	
	entry = {
		"requestId": request_id,
		"time": request_time,
		"epoch": request_epoch,
		"sourceIp": source_ip,
		"userAgent": user_agent,
		"referer": referrer
	}

	return entry
    


def lambda_handler(event, _):
  output = []

  for record in event['records']:
    payload = base64.b64decode(record['data']).decode('utf-8')
    payload_data = json.loads(payload)

    record_data = format_record(payload_data)

    source_ip = record_data.get("sourceIp")
    geolocation_data = get_geolocation(source_ip)
    record_data.update(geolocation_data)
    entry = json.dumps(record_data)

    output_record = {
      'recordId': record['recordId'],
      'result': 'Ok',
      'data': base64.b64encode(entry.encode('utf-8')).decode('utf-8')
    }
    output.append(output_record)

  return {'records': output}