import json
import logging
import boto3

logger = logging.getLogger()
logger.setLevel(logging.INFO)

stream_name = "cloud-resume-request-event-stream"
table_name = "cloud-resume-request-metrics"
region = "eu-central-1"

firehose = boto3.client("firehose", region_name=region)
dynamodb = boto3.client("dynamodb", region_name=region)

def log_event(record: dict):
  entry = {"Data": json.dumps(record)}
  response = firehose.put_record(DeliveryStreamName=stream_name, Record=entry)

  if response["ResponseMetadata"]["HTTPStatusCode"] == 200:
    logger.info(f"Sent record: {entry}")
  else:
    logger.error(f"Fail record: {entry}")
    raise Exception(response["ResponseMetadata"])  

def update_event_count() -> str:
  response = dynamodb.update_item(
    TableName=table_name,
    ExpressionAttributeNames={'#V': 'Value'},
    ExpressionAttributeValues={
      ':i': {'N': '1'},
      ':n': {'N': '0'}
    },
    Key={'Metric': { 'S': 'Count' }},
    ReturnValues='UPDATED_NEW',
    UpdateExpression='SET #V = if_not_exists(#V, :n) + :i',
  )

  return response["Attributes"]["Value"]["N"]

def lambda_handler(event, _):
  logger.info("Request: %s", event)

  headers = {
    'Content-Type': 'application/json',
  }

  try:
    log_event(event)
    count = update_event_count()

    response_code = 200
    response_body = {
      'event': event,
      'count': count
    }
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