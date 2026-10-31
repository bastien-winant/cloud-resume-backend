import logging
import json
from firehose_config import get_config
from firehose_client import FirehoseClient

logger = logging.getLogger()

def lambda_handler(event, _):
	logger.info("Received event: %s", json.dumps(event, indent=2))

	headers = { "Content-Type": "application/json" }

	config = get_config()
	client = FirehoseClient(config)

	try:
		client.put_record(event)
		client.monitor_metrics()
	except Exception as err:
		logger.info(f"Put record failed after retries and backoff: {err}")
		return {
			'statusCode': 500,
			'headers': headers,
			'body': json.dumps({
				'message': err.response["Error"]["Code"],
				'error': err.response["Error"]["Message"],
			}),
		}

	client.monitor_metrics()
	
	return {
		"statusCode": 200,
		"headers": headers,
		"body": json.dumps(event)
	}