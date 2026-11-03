import logging
import boto3
import backoff
import json

logger = logging.getLogger()

class FirehoseClient:
  """
  AWS Firehose client to send records metrics.

	Attributes:
		config (object): Configuration object with delivery stream name and region.
		delivery_stream_name (str): Name of the Firehose delivery stream.
		region (str): AWS region for the Firehose client.
		firehose (boto3.client): Boto3 Firehose client.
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
    self.firehose = boto3.client("firehose", region_name=self.region)
    
  @backoff.on_exception(backoff.expo, Exception, max_tries=5, jitter=backoff.full_jitter)
  def put_record(self, record: dict):
    try:
      entry = self._create_record_entry(record)
      response = self.firehose.put_record(DeliveryStreamName=self.delivery_stream_name, Record=entry)
      self._log_response(response, entry)
    except Exception as e:
      logger.exception(f"Fail record: {record}.")
      raise e

  def _create_record_entry(self, record: dict) -> dict:
    """
    Create a record entry for Firehose.

		Args:
			record (dict): The data record to be sent.

		Returns:
			dict: The record entry formatted for Firehose.
    """
    return {"Data": json.dumps(record)}
  
  def _log_response(self, response: dict, entry: dict) -> None:
    """
    Log the response from Firehose.

		Args:
			response (dict): The response from the Firehose put_record API call.
			entry (dict): The record entry that was sent.
    """
    if response["ResponseMetadata"]["HTTPStatusCode"] == 200:
      logger.info(f"Sent record: {entry}")
    else:
      logger.error(f"Fail record: {entry}")