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


def update_count():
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


operations = {
  'GET': get_count,
  'PUT': update_count,
}


def lambda_handler(event, _):
  headers = {
    'Content-Type': 'application/json',
  }

  try:
    operation = event['requestContext']['http']['method']
    if operation in operations:
      count = operations[operation]()

      response_code = 200
      response_body = {'count': count}
    else:
      raise Exception("unsupported HTTP operation")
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