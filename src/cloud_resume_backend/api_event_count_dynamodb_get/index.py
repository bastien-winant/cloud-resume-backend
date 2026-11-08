import logging
import boto3
import json

logger = logging.getLogger()
logger.setLevel(logging.INFO)

table_name = "cloud-resume-request-metrics"
region = "eu-central-1"

dynamodb = boto3.client("dynamodb", region_name=region)

def lambda_handler(event, _):
  logger.info("Request: %s", event)
  
  headers = {
    'Content-Type': 'application/json',
  }

  try:
    response = dynamodb.get_item(
      Key={'Metric': {'S': 'Count'}},
      ExpressionAttributeNames={'#V': 'Value'},
      ProjectionExpression="#V",
      TableName=table_name
    )

    response_code = 200
    count = response['Item']['Value']['N']
    response_body = {"count": count}
  except Exception as e:
    response_code = 500
    response_body = {"message": str(e)}

  response = {
    "statusCode": response_code,
    "headers": headers,
    "body": json.dumps(response_body)
  }

  logger.info("Response: %s", response)
  return response