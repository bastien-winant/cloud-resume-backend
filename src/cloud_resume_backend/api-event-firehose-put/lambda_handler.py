import logging
import json
from firehose_client import FirehoseClient

logger = logging.getLogger()
logger.setLevel(logging.INFO)


def lambda_handler(event, _):
  stream_name = "cloud-resume-api-event-stream"
  region = "eu-central-1"
  client = FirehoseClient(stream_name=stream_name, region=region)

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