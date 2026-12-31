import json
import logging
import boto3

# Initialize the logger
logger = logging.getLogger()
logger.setLevel(logging.INFO)

dynamodb = boto3.client("dynamodb", region_name="eu-central-1")

dynamodb_table_name = "cloud-resume-visit-metrics"

def get_count():
  try:
    response = dynamodb.get_item(
      Key={'Metric': {'S': 'count'}},
      TableName=dynamodb_table_name,
    )

    item = response.get("Item")
    if not item:
      return "0"

    return item["Value"]["N"]
  except Exception as e:
    logger.exception(f"Failed to retrieve the record count: {e}")
    raise e


def lambda_handler(event, context):
  """
  Main Lambda handler function
  Parameters:
    event: Dict containing the Lambda function event data
    context: Lambda runtime context
  Returns:
    Dict containing the current visit count
  """
  try:
    visitor_count = get_count()

    response_body = {
      "visitor_count": visitor_count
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
    logger.error(f"Error retrieving visit count: {str(e)}")
    raise
