import logging
import json
import boto3


logger = logging.getLogger()
logger.setLevel(logging.INFO)

table_name = "cloud-resume-request-metrics"
region = "eu-central-1"

dynamodb = boto3.client("dynamodb", region_name=region)


def get_count():
  response = dynamodb.get_item(
    TableName=table_name,
    Key={'Metric': { 'S': 'Count' }},
    ExpressionAttributeNames={'#V': 'Value'},
    ProjectionExpression='#V'
  )

  return response["Item"]["Value"]["N"]


def lambda_handler(event, _):
  headers = {
    'Content-Type': 'application/json',
  }

  try:
    count = get_count()
    
    response_code = 200
    response_body = {'count': count}
  except Exception as err:
    response_code = 500
    response_body = {"message": str(err)}

  response = {
    "statusCode": response_code,
    "headers": headers,
    "body": json.dumps(response_body)
  }

  logger.info("Response: %s", response)
  return response