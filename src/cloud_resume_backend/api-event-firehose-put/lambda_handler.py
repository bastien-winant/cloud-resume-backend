import logging
import json
from firehose_client import FirehoseClient
from firehose_config import get_config

logger = logging.getLogger()
logger.setLevel(logging.INFO)


def lambda_handler(event, _):
  config = get_config()
  client = FirehoseClient(config)

  headers = {
    'Content-Type': 'application/json',
  }

  try:
    client.put_record(event)

    response_code = 200
    response_body = event.copy()
  except Exception as e:
    logger.exception(f"Put record failed after retries and backoff: {e}")

    response_code = 500
    response_body = {"message": str(e)}

  response = {
    "statusCode": response_code,
    "headers": headers,
    "body": json.dumps(response_body)
  }

  logger.info("Response: %s", response)
  return response