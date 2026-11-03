import logging
import urllib.parse
import boto3
import json
from dynamodb_client import DynamoDBClient


logger = logging.getLogger()
logger.setLevel(logging.INFO)

s3 = boto3.client('s3')

def get_logs_data(bucket, key):
  response = s3.get_object(Bucket=bucket, Key=key)
  body = response['Body'].read().decode()
  data = map(json.loads, body.split("\n"))
  return data


def lambda_handler(event, _):
  table_name = "CloudResumeAPIEvents"
  region = "eu-central-1"
  client = DynamoDBClient(table_name=table_name, region=region)

  # Get the object from the event
  bucket = event['Records'][0]['s3']['bucket']['name']
  key = urllib.parse.unquote_plus(event['Records'][0]['s3']['object']['key'], encoding='utf-8')

  try:
    request_logs = get_logs_data(bucket=bucket, key=key)
    client.write_record_batch(request_logs)
  except Exception as e:
    print('Error getting object {} from bucket {}. Make sure they exist and your bucket is in the same region as this function.'.format(key, bucket))