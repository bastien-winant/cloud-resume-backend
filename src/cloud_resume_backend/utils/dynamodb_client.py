from decimal import Decimal
import json
import logging
import backoff
import boto3
from boto3.dynamodb.conditions import Key
from botocore.exceptions import ClientError

logger = logging.getLogger()

class DynamoDBClient:
  """
  AWS Firehose client to send records and monitor metrics.

    Attributes:
		config (object): Configuration object with table name and region.
		table_name (str): Name of the Firehose delivery stream.
		region (str): AWS region for Firehose and CloudWatch clients.
		dynamodb (boto3.client): Boto3 DynamoDB client.
  """
  def __init__(self, config):
    """
    Initialize the FirehoseClient.

		Args:
				config (object): Configuration object with delivery stream name and region.
    """
    self.config = config
    self.delivery_stream_name = config.delivery_stream_name
    self.region = config.region
    self.dynamodb = boto3.client("dynamodb", region_name=self.region)