import importlib
import json
import sys
from collections.abc import Iterator
from types import ModuleType
from unittest.mock import Mock

import pytest
from moto import mock_aws


@pytest.fixture
def get_lambda(monkeypatch: pytest.MonkeyPatch) -> Iterator[ModuleType]:
  monkeypatch.setenv("AWS_ACCESS_KEY_ID", "testing")
  monkeypatch.setenv("AWS_SECRET_ACCESS_KEY", "testing")
  monkeypatch.setenv("AWS_DEFAULT_REGION", "eu-central-1")

  module_name = "cloud_resume_backend.scripts.get_visit_count.index"
  with mock_aws():
    if module_name in sys.modules:
      module = importlib.reload(sys.modules[module_name])
    else:
      module = importlib.import_module(module_name)

    module.dynamodb.create_table(
      TableName=module.dynamodb_table_name,
      KeySchema=[{"AttributeName": "Metric", "KeyType": "HASH"}],
      AttributeDefinitions=[{"AttributeName": "Metric", "AttributeType": "S"}],
      BillingMode="PAY_PER_REQUEST",
    )

    yield module


def test_lambda_handler_returns_zero_when_count_is_missing(
  get_lambda: ModuleType,
) -> None:
  response = get_lambda.lambda_handler({"routeKey": "GET /visit"}, None)

  assert response["statusCode"] == 200
  assert response["headers"]["Content-Type"] == "application/json"
  assert json.loads(response["body"]) == {"visitor_count": "0"}


def test_lambda_handler_returns_existing_count(get_lambda: ModuleType) -> None:
  get_lambda.dynamodb.put_item(
    TableName=get_lambda.dynamodb_table_name,
    Item={"Metric": {"S": "count"}, "Value": {"N": "8"}},
  )

  response = get_lambda.lambda_handler({"routeKey": "GET /visit"}, None)

  assert json.loads(response["body"]) == {"visitor_count": "8"}

  count = get_lambda.dynamodb.get_item(
    TableName=get_lambda.dynamodb_table_name,
    Key={"Metric": {"S": "count"}},
  )
  assert count["Item"]["Value"]["N"] == "8"


def test_lambda_handler_propagates_dynamodb_failure(
  get_lambda: ModuleType,
  monkeypatch: pytest.MonkeyPatch,
) -> None:
  monkeypatch.setattr(
    get_lambda.dynamodb,
    "get_item",
    Mock(side_effect=RuntimeError("DynamoDB unavailable")),
  )

  with pytest.raises(RuntimeError, match="DynamoDB unavailable"):
    get_lambda.lambda_handler({"routeKey": "GET /visit"}, None)
