import importlib
import json
import sys
from collections.abc import Iterator
from types import ModuleType
from unittest.mock import Mock

import pytest
from moto import mock_aws


@pytest.fixture
def upload_lambda(monkeypatch: pytest.MonkeyPatch) -> Iterator[ModuleType]:
  monkeypatch.setenv("AWS_ACCESS_KEY_ID", "testing")
  monkeypatch.setenv("AWS_SECRET_ACCESS_KEY", "testing")
  monkeypatch.setenv("AWS_DEFAULT_REGION", "eu-central-1")

  module_name = "cloud_resume_backend.scripts.upload_visit_log.index"
  with mock_aws():
    if module_name in sys.modules:
      module = importlib.reload(sys.modules[module_name])
    else:
      module = importlib.import_module(module_name)

    firehose_put_record = Mock(
      return_value={"ResponseMetadata": {"HTTPStatusCode": 200}}
    )
    monkeypatch.setattr(module.firehose, "put_record", firehose_put_record)
    module.dynamodb.create_table(
      TableName=module.dynamodb_table_name,
      KeySchema=[{"AttributeName": "Metric", "KeyType": "HASH"}],
      AttributeDefinitions=[{"AttributeName": "Metric", "AttributeType": "S"}],
      BillingMode="PAY_PER_REQUEST",
    )

    yield module


def test_lambda_handler_returns_event_and_initializes_count(
  upload_lambda: ModuleType,
) -> None:
  event = {"ip": "192.0.2.1", "user_agent": "unit-test"}

  response = upload_lambda.lambda_handler(event, None)

  assert response["statusCode"] == 200
  assert response["headers"]["Content-Type"] == "application/json"
  assert json.loads(response["body"]) == {
    "visitor_count": "1",
    "event": event,
  }
  upload_lambda.firehose.put_record.assert_called_once_with(
    DeliveryStreamName=upload_lambda.delivery_stream_name,
    Record={"Data": json.dumps(event)},
  )

  count = upload_lambda.dynamodb.get_item(
    TableName=upload_lambda.dynamodb_table_name,
    Key={"Metric": {"S": "count"}},
  )
  assert count["Item"]["Value"]["N"] == "1"


def test_lambda_handler_increments_existing_count(upload_lambda: ModuleType) -> None:
  upload_lambda.dynamodb.put_item(
    TableName=upload_lambda.dynamodb_table_name,
    Item={"Metric": {"S": "count"}, "Value": {"N": "8"}},
  )

  response = upload_lambda.lambda_handler({"ip": "192.0.2.2"}, None)

  assert json.loads(response["body"])["visitor_count"] == "9"


def test_lambda_handler_does_not_increment_count_when_firehose_fails(
  upload_lambda: ModuleType,
  monkeypatch: pytest.MonkeyPatch,
) -> None:
  def fail_put_record(**_: object) -> None:
    raise RuntimeError("Firehose unavailable")

  monkeypatch.setattr(upload_lambda.firehose, "put_record", fail_put_record)

  with pytest.raises(RuntimeError, match="Firehose unavailable"):
    upload_lambda.lambda_handler({"ip": "192.0.2.3"}, None)

  count = upload_lambda.dynamodb.get_item(
    TableName=upload_lambda.dynamodb_table_name,
    Key={"Metric": {"S": "count"}},
  )
  assert "Item" not in count


def test_lambda_handler_propagates_dynamodb_failure(
  upload_lambda: ModuleType,
  monkeypatch: pytest.MonkeyPatch,
) -> None:
  monkeypatch.setattr(
    upload_lambda.dynamodb,
    "update_item",
    Mock(side_effect=RuntimeError("DynamoDB unavailable")),
  )

  with pytest.raises(RuntimeError, match="DynamoDB unavailable"):
    upload_lambda.lambda_handler({"ip": "192.0.2.4"}, None)

  upload_lambda.firehose.put_record.assert_called_once()
  count = upload_lambda.dynamodb.get_item(
    TableName=upload_lambda.dynamodb_table_name,
    Key={"Metric": {"S": "count"}},
  )
  assert "Item" not in count