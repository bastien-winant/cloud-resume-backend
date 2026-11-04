import logging
import urllib.parse
import boto3
import json
from dynamodb_config import get_config
from dynamodb_client import DynamoDBClient


logger = logging.getLogger()
logger.setLevel(logging.INFO)

s3 = boto3.client('s3')

def get_logs_data(bucket, key):
  response = s3.get_object(Bucket=bucket, Key=key)
  body = response['Body'].read().decode()
  data = map(json.loads, body.split("\n"))
  return data

def format_put_requests(records):
  return [
    {
      'PutRequest': {
        'Item': {
          'requestId': {'S': record["requestId"]},
          'epoch': {'N': str(record["epoch"])},
          'time': {'S': record.get("time", "")},
          'sourceIp': {'S': record.get("sourceIp", "")},
          'userAgent': {'S': record.get("userAgent", "")},
          'referer': {'S': record.get("referer", "")},
          'country': {'S': record.get("country", "")},
          'countryCode': {'S': record.get("countryCode", "")},
          'region': {'S': record.get("region", "")},
          'regionName': {'S': record.get("regionName", "")},
          'city': {'S': record.get("city", "")},
          'zip': {'S': record.get("zip", "")},
          'lat': {'N': str(record.get("lat", ""))},
          'lon': {'N': str(record.get("lon", ""))},
          'timezone': {'S': record.get("timezone", "")}
        }
      }
    } for record in records
  ]

def lambda_handler(event, _):
  config = get_config()
  client = DynamoDBClient(config)

  headers = {
    'Content-Type': 'application/json',
  }

  # Get the object from the event
  bucket = event['Records'][0]['s3']['bucket']['name']
  key = urllib.parse.unquote_plus(event['Records'][0]['s3']['object']['key'], encoding='utf-8')

  try:
    request_logs = get_logs_data(bucket=bucket, key=key)
    put_requests = format_put_requests(request_logs)
    client.write_record_batch(put_requests)

    response_code = 200
    response_body = {"items_uploaded": str(len(put_requests))}
  except Exception as e:
    logger.exception(f'Error getting object {key} from bucket {bucket}. Make sure they exist and your bucket is in the same region as this function.')
    
    response_code = 500
    response_body = {"message": str(e)}

  response = {
    "statusCode": response_code,
    "headers": headers,
    "body": json.dumps(response_body)
  }

  logger.info("Response: %s", response)
  return response

  