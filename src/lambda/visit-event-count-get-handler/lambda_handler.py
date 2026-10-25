import json
import logging
from dynamodb_client import DynamoDBClient
from dynamodb_config import get_config


# Configure logging
logging.basicConfig(level=logging.INFO, format="%(levelname)s: %(message)s")
logger = logging.getLogger(__name__)


def lambda_handler(event, _):
	logger.info(event)

	headers = { "Content-Type": "application/json" }

	config = get_config()
	client = DynamoDBClient(config)

	try:
		table_exists = client.exists()
		if not table_exists:
			raise Exception(f"Table {config.table_name} does not exist.")

		# retrieve current count from the database
		metric = client.get_metric("count")
		current_count = metric["value"]
	except Exception as err:
		logger.info(f"Put record failed: {err}")
		return {
			'statusCode': 500,
			'headers': headers,
			'body': json.dumps({'error': f"Put record failed: {err}"}),
		}
	else:
		return {
			'statusCode': 200,
			'headers': headers,
			'body': json.dumps({'count': str(current_count)}),
		}