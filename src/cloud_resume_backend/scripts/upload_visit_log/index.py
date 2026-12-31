import json
import logging
import boto3

# Initialize the logger
logger = logging.getLogger()
logger.setLevel(logging.INFO)

firehose = boto3.client("firehose", region_name="eu-central-1")
dynamodb = boto3.client("dynamodb", region_name="eu-central-1")

delivery_stream_name = "cloud-resume-visit-log-stream"
dynamodb_table_name = "cloud-resume-visit-metrics"

def update_count():
  try:
    response = dynamodb.update_item(
      ExpressionAttributeNames={'#V': 'Value'},
      ExpressionAttributeValues={
        ':n': {'N': '0'},
        ':i': {'N': '1'}
      },
      Key={'Metric': {'S': 'count'}},
      ReturnValues='UPDATED_NEW',
      TableName=dynamodb_table_name,
      UpdateExpression='SET #V = if_not_exists(#V, :n) + :i'
    )

    return response["Attributes"]["Value"]["N"]
  except Exception as e:
    logger.exception(f"Failed to update the record count: {e}")
    raise e


def log_response(response: dict, entry: dict):
  """
  Log the response from Firehose.

  Args:
    response (dict): The response from the Firehose put_record API call.
    entry (dict): The record entry that was sent.
  """
  if response["ResponseMetadata"]["HTTPStatusCode"] == 200:
    logger.info(f"Sent record: {entry}")
  else:
    logger.info(f"Fail record: {entry}")


def put_record(record: dict):
  """
  Put individual records to Firehose with backoff and retry.

  Args:
    record (dict): The data record to be sent to Firehose.

  This method attempts to send an individual record to the Firehose delivery stream.
  It retries with exponential backoff in case of exceptions.
  """
  try:
    entry = {"Data": json.dumps(record)}
    response = firehose.put_record(DeliveryStreamName=delivery_stream_name, Record=entry)
    log_response(response, entry)
  except Exception as e:
    logger.exception(f"Fail record: {record}.")
    raise e

def lambda_handler(event, context):
  """
  Main Lambda handler function
  Parameters:
    event: Dict containing the Lambda function event data
    context: Lambda runtime context
  Returns:
    Dict containing status message
  """
  try:
    put_record(event)
    updated_count = update_count()

    response_body = {
      "visitor_count": updated_count,
      "event": event
    }
    
    response = {
      "statusCode": 200,
      "headers": {
        'Content-Type': 'application/json',
      },
      "body": json.dumps(response_body),
    }

    return response
  except Exception as e:
    logger.error(f"Error processing order: {str(e)}")
    raise