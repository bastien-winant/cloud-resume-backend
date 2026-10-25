import json
import logging
import boto3
from dynamodb_config import get_config
from dynamodb_client import DynamoDBClient


# Configure logging
logging.basicConfig(level=logging.INFO, format="%(levelname)s: %(message)s")
logger = logging.getLogger(__name__)


def lambda_handler(event, context):
	logger.info(event)

	headers = { "Content-Type": "application/json" }

	config = get_config()
	client = DynamoDBClient(config)

	try:
		table_exists = client.exists()
		if not table_exists:
			raise Exception(f"Table {config.table_name} does not exist.")

		# update count in the database
		response = client.increment_metric("count")
		updated_count = response["value"]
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
			'body': json.dumps({'count': str(updated_count)}),
		}