import json
import logging
import boto3
from firehose_config import get_config
from firehose_client import FirehoseClient

logger = logging.getLogger()
logger.setLevel(logging.INFO)


def lambda_handler(event, _):
  logger.info("Request: %s", event)

  headers = {
    'Content-Type': 'application/json',
  }

  try:
    config = get_config()
    client = FirehoseClient(config)
    record = client.put_record(event)

    response_code = 200
    response_body = record.copy()
  except Exception as e:
    logger.exception(f"Fail record: {event}.")

    response_code = 500
    response_body = {"message": str(e)}

  response = {
    "statusCode": response_code,
    "headers": headers,
    "body": json.dumps(response_body)
  }

  logger.info("Response: %s", response)
  return response