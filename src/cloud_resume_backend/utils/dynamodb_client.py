import logging
import boto3
import backoff
from botocore.exceptions import ClientError

logger = logging.getLogger()

class DynamoDBClient:
  """
  AWS DynamoDB client to upload metrics.

  Attributes:
    config (object): Configuration object with table name and region.
    table_name (str): Name of the DynamoDB table.
    region (str): AWS region for the DynamoDB client.
    dynamodb (boto3.client): Boto3 DynamoDB resource.
  """
  def __init__(self, config):
    self.config = config
    self.table_name = config.table_name
    self.region = config.region
    self.dynamodb = boto3.client("dynamodb", region_name=self.region)

  @backoff.on_exception(backoff.expo, Exception, max_tries=5, jitter=backoff.full_jitter)
  def write_record_batch(self, requests):
    try:
      self.dynamodb.batch_write_item(
        RequestItems={self.table_name: requests},
      )
    except ClientError as err:
      logger.exception(
        "Couldn't load data into table %s. Here's why: %s: %s",
        self.table.name,
        err.response["Error"]["Code"],
        err.response["Error"]["Message"],
      )
      raise err

  def get_record_count(self):
    try:
      response = self.dynamodb.describe_table(TableName=self.table_name)
      return response['Table']['ItemCount']
    except ClientError as err:
      if err.response["Error"]["Code"] == "ResourceNotFoundException":
        logger.exception(
          "Table %s does not exist in region %s.",
          self.table_name,
          self.region
        )
      else:
        logger.exception(
          "Could not retrieve the row count from table %s. Here's why: %s: %s",
          self.table_name,
          err.response["Error"]["Code"],
          err.response["Error"]["Message"],
        )
      raise err