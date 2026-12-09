import base64
import json
from unittest.mock import Mock

import requests

from cloud_resume_backend.scripts.transform_visit_log import index as transform_lambda


def _encode_record(record_id: str, payload: dict) -> dict:
  encoded_data = base64.b64encode(json.dumps(payload).encode("utf-8")).decode("utf-8")
  return {"recordId": record_id, "data": encoded_data}


def _decode_record(record: dict) -> dict:
  decoded_data = base64.b64decode(record["data"]).decode("utf-8")
  return json.loads(decoded_data)


def test_lambda_handler_transforms_each_record_and_adds_geolocation(
  monkeypatch,
) -> None:
  records = [
    _encode_record(
      "record-1",
      {
        "requestContext": {
          "requestId": "request-1",
          "time": "09/Dec/2026:07:00:00 +0000",
          "timeEpoch": 1796809200,
          "http": {"sourceIp": "192.0.2.1", "userAgent": "test-agent-1"},
        }
      },
    ),
    _encode_record(
      "record-2",
      {
        "requestContext": {
          "requestId": "request-2",
          "time": "09/Dec/2026:07:01:00 +0000",
          "timeEpoch": 1796809260,
          "http": {"sourceIp": "192.0.2.2", "userAgent": "test-agent-2"},
        }
      },
    ),
  ]
  geolocation = Mock(
    side_effect=[
      {"country": "Luxembourg", "city": "Luxembourg"},
      {"country": "Germany", "city": "Berlin"},
    ]
  )
  monkeypatch.setattr(transform_lambda, "get_ip_geolocation", geolocation)

  response = transform_lambda.lambda_handler({"records": records}, None)

  assert len(response["records"]) == 2
  assert response["records"][0]["recordId"] == "record-1"
  assert response["records"][0]["result"] == "Ok"
  assert _decode_record(response["records"][0]) == {
    "requestId": "request-1",
    "time": "09/Dec/2026:07:00:00 +0000",
    "epoch": 1796809200,
    "sourceIp": "192.0.2.1",
    "userAgent": "test-agent-1",
    "country": "Luxembourg",
    "city": "Luxembourg",
  }
  assert response["records"][1]["recordId"] == "record-2"
  assert response["records"][1]["result"] == "Ok"
  assert _decode_record(response["records"][1]) == {
    "requestId": "request-2",
    "time": "09/Dec/2026:07:01:00 +0000",
    "epoch": 1796809260,
    "sourceIp": "192.0.2.2",
    "userAgent": "test-agent-2",
    "country": "Germany",
    "city": "Berlin",
  }
  assert [call.args[0] for call in geolocation.call_args_list] == [
    "192.0.2.1",
    "192.0.2.2",
  ]


def test_get_ip_geolocation_returns_selected_fields(monkeypatch) -> None:
  response = Mock()
  response.json.return_value = {
    "country": "Luxembourg",
    "countryCode": "LU",
    "region": "LU",
    "regionName": "Luxembourg",
    "city": "Luxembourg",
    "zip": "L-1433",
    "lat": 43.65,
    "lon": -79.38,
    "timezone": "Europe/Luxembourg",
    "status": "success",
    "extra": "ignored",
  }
  monkeypatch.setattr(transform_lambda.requests, "get", Mock(return_value=response))

  result = transform_lambda.get_ip_geolocation("192.0.2.1")

  response.raise_for_status.assert_called_once_with()
  assert result == {
    "country": "Luxembourg",
    "countryCode": "LU",
    "region": "LU",
    "regionName": "Luxembourg",
    "city": "Luxembourg",
    "zip": "L-1433",
    "lat": 43.65,
    "lon": -79.38,
    "timezone": "Europe/Luxembourg",
  }


def test_get_ip_geolocation_returns_empty_dict_on_request_failure(monkeypatch) -> None:
  monkeypatch.setattr(
    transform_lambda.requests,
    "get",
    Mock(side_effect=requests.RequestException("service unavailable")),
  )

  assert transform_lambda.get_ip_geolocation("192.0.2.1") == {}
