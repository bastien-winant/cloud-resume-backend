import logging
import json
from firehose_config import get_config
from firehose_client import FirehoseClient

logger = logging.getLogger()
logger.setLevel(logging.INFO)


def lambda_handler(event, _):
	logger.info("Received event: %s", json.dumps(event, indent=2))

	headers = { "Content-Type": "application/json" }

	config = get_config()
	client = FirehoseClient(config)

	try:
		client.put_record(event)
	except Exception as err:
		logger.exception(f"Put record failed after retries and backoff: {err}")
		return {
			'statusCode': 500,
			'headers': headers,
			'body': json.dumps({
				'message': err.response["Error"]["Code"],
				'error': err.response["Error"]["Message"],
			}),
		}
	
	return {
		"statusCode": 200,
		"headers": headers,
		"body": json.dumps(event)
	}