import json
import logging
import boto3
import backoff


logger = logging.getLogger()


class FirehoseClient:
	"""
	AWS Firehose client to send records and monitor metrics.

	Attributes:
		config (object): Configuration object with delivery stream name and region.
		delivery_stream_name (str): Name of the Firehose delivery stream.
		region (str): AWS region for Firehose and CloudWatch clients.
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

	@backoff.on_exception(
		backoff.expo, Exception, max_tries=5, jitter=backoff.full_jitter
	)
	def put_record(self, record: dict):
		"""
		Put individual records to Firehose with backoff and retry.

		Args:
			record (dict): The data record to be sent to Firehose.

		This method attempts to send an individual record to the Firehose delivery stream.
		It retries with exponential backoff in case of exceptions.
		"""
		try:
			entry = self._create_record_entry(record)
			response = self.firehose.put_record(
				DeliveryStreamName=self.delivery_stream_name, Record=entry
			)
			self._log_response(response, entry)
		except Exception:
			logger.exception(f"Fail record: {record}.")
			raise

	def _create_record_entry(self, record: dict) -> dict:
		"""
		Create a record entry for Firehose.

		Args:
			record (dict): The data record to be sent.

		Returns:
			dict: The record entry formatted for Firehose.

		Raises:
			Exception: If a network error occurs.
		"""
		try:
			request_context = record["requestContext"]

			entry_data = {
				"requestId": request_context["requestId"],
				"userAgent": request_context["http"]["userAgent"],
				"sourceIp": request_context["http"]["sourceIp"],
				"timestamp": request_context["time"]
			}

			return {"Data": json.dumps(entry_data)}
		except KeyError as e:
			raise Exception("Wrongly formatted record: ", e)
		except Exception as e:
			raise Exception("An unexpected error occured", e)

	def _log_response(self, response: dict, entry: dict):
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