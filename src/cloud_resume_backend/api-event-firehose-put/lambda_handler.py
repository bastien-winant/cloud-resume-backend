import logging
import json
from firehose_config import get_config
from firehose_client import FirehoseClient

logger = logging.getLogger()
logger.setLevel(logging.INFO)


def lambda_handler(event, _):
  config = get_config()
  client = FirehoseClient(config)

  try:
    client.put_record(event)

    response_code = 200
    response_body = { "event": event }
  except Exception as e:
    logger.exception(f"Put record failed after retries and backoff: {e}")

    response_code = 500
    response_body = {"message": str(e)}

  response = {
    "statusCode": response_code,
    "body": json.dumps(response_body)
  }

  logger.info("Response: %s", response)
  return response