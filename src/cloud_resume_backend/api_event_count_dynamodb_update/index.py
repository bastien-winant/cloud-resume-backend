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
    response = dynamodb.update_item(
      ExpressionAttributeNames={'#V': 'Value'},
      ExpressionAttributeValues={
        ':n': {'N': '0'},
        ':i': {'N': '1'}
      },
      UpdateExpression="SET #V = if_not_exists(#V, :n) + :i",
      Key={'Metric': {'S': 'Count'}},
      TableName=table_name,
      ReturnValues='UPDATED_NEW'
    )

    response_code = 200
    count = response['Attributes']['Value']['N']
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