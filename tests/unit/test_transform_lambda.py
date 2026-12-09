import base64
import json
from unittest.mock import Mock

import pytest
import requests
from faker import Faker

from cloud_resume_backend.scripts.transform_visit_log import index as transform_lambda


def encode_record(record_id: str, payload: dict) -> dict:
  encoded_data = base64.b64encode(json.dumps(payload).encode("utf-8")).decode("utf-8")
  return {"recordId": record_id, "data": encoded_data}


def decode_record(record: dict) -> dict:
  decoded_data = base64.b64decode(record["data"]).decode("utf-8")
  return json.loads(decoded_data)


def test_lambda_handler_transforms_each_record_and_adds_geolocation(
  monkeypatch: pytest.MonkeyPatch,
  faker: Faker,
) -> None:
  ip_v4 = faker.ipv4()
  ip_v6 = faker.ipv6()

  dt_1 = faker.date_time_between(start_date="-1y", end_date="now")
  epoch_1 = int(dt_1.timestamp() * 1000)
  time_1 = dt_1.strftime("%d/%b/%Y:%H:%M:%S %z")

  dt_2 = faker.date_time_between(start_date="-1y", end_date="now")
  epoch_2 = int(dt_2.timestamp() * 1000)
  time_2 = dt_2.strftime("%d/%b/%Y:%H:%M:%S %z")

  country_1 = faker.country()
  city_1 = faker.city()
  country_2 = faker.country()
  city_2 = faker.city()

  records = [
    encode_record(
      "record-1",
      {
        "requestContext": {
          "requestId": "request-1",
          "time": time_1,
          "timeEpoch": epoch_1,
          "http": {"sourceIp": ip_v4, "userAgent": "test-agent-1"},
        }
      },
    ),
    encode_record(
      "record-2",
      {
        "requestContext": {
          "requestId": "request-2",
          "time": time_2,
          "timeEpoch": epoch_2,
          "http": {"sourceIp": ip_v6, "userAgent": "test-agent-2"},
        }
      },
    ),
  ]
  geolocation = Mock(
    side_effect=[
      {"country": country_1, "city": city_1},
      {"country": country_2, "city": city_2},
    ]
  )
  monkeypatch.setattr(transform_lambda, "get_ip_geolocation", geolocation)

  response = transform_lambda.lambda_handler({"records": records}, None)

  assert len(response["records"]) == 2
  assert response["records"][0]["recordId"] == "record-1"
  assert response["records"][0]["result"] == "Ok"
  assert decode_record(response["records"][0]) == {
    "requestId": "request-1",
    "time": time_1,
    "epoch": epoch_1,
    "sourceIp": ip_v4,
    "userAgent": "test-agent-1",
    "country": country_1,
    "city": city_1,
  }
  assert response["records"][1]["recordId"] == "record-2"
  assert response["records"][1]["result"] == "Ok"
  assert decode_record(response["records"][1]) == {
    "requestId": "request-2",
    "time": time_2,
    "epoch": epoch_2,
    "sourceIp": ip_v6,
    "userAgent": "test-agent-2",
    "country": country_2,
    "city": city_2,
  }
  assert [call.args[0] for call in geolocation.call_args_list] == [ip_v4, ip_v6]


def test_lambda_handler_returns_empty_result_for_empty_batch(
  monkeypatch: pytest.MonkeyPatch,
) -> None:
  geolocation = Mock()
  monkeypatch.setattr(transform_lambda, "get_ip_geolocation", geolocation)

  assert transform_lambda.lambda_handler({"records": []}, None) == {"records": []}
  geolocation.assert_not_called()


def test_lambda_handler_handles_missing_request_context(
  monkeypatch: pytest.MonkeyPatch,
) -> None:
  geolocation = Mock(return_value={})
  monkeypatch.setattr(transform_lambda, "get_ip_geolocation", geolocation)

  response = transform_lambda.lambda_handler(
    {"records": [encode_record("record-1", {})]},
    None,
  )

  assert response["records"][0]["recordId"] == "record-1"
  assert response["records"][0]["result"] == "Ok"
  assert decode_record(response["records"][0]) == {
    "requestId": None,
    "time": None,
    "epoch": None,
    "sourceIp": None,
    "userAgent": None,
  }
  geolocation.assert_called_once_with(None)


def test_transform_output_matches_glue_schema(
  monkeypatch: pytest.MonkeyPatch,
  faker: Faker,
) -> None:
  country = faker.country()
  country_code = faker.country_code()
  region = faker.state_abbr()
  regionname = faker.state()
  city = faker.city()
  latitude = float(faker.latitude())
  longitude = float(faker.longitude())
  timestamp = faker.date_time_between(start_date="-1y", end_date="now")
  ip_address = faker.ipv4()
  postal_code = faker.postcode()
  time_zone = faker.timezone()

  geolocation = {
    "country": country,
    "countryCode": country_code,
    "region": region,
    "regionName": regionname,
    "city": city,
    "zip": postal_code,
    "lat": latitude,
    "lon": longitude,
    "timezone": time_zone,
  }
  monkeypatch.setattr(
    transform_lambda,
    "get_ip_geolocation",
    Mock(return_value=geolocation),
  )
  response = transform_lambda.lambda_handler(
    {
      "records": [
        encode_record(
          "record-1",
          {
            "requestContext": {
              "requestId": "request-1",
              "time": timestamp.strftime("%d/%b/%Y:%H:%M:%S %z"),
              "timeEpoch": int(timestamp.timestamp() * 1000),
              "http": {"sourceIp": ip_address, "userAgent": "test-agent"},
            }
          },
        )
      ]
    },
    None,
  )
  transformed_record = decode_record(response["records"][0])

  transformed_fields = {
    field.lower(): value for field, value in transformed_record.items()
  }
  transformed_types = {
    field: (
      "bigint"
      if type(value) is int
      else "double"
      if type(value) is float
      else "string"
    )
    for field, value in transformed_fields.items()
  }

  glue_schema = {
    "requestid": "string",
    "time": "string",
    "epoch": "bigint",
    "sourceip": "string",
    "useragent": "string",
    "country": "string",
    "countrycode": "string",
    "region": "string",
    "regionname": "string",
    "city": "string",
    "zip": "string",
    "lat": "double",
    "lon": "double",
    "timezone": "string"
  }

  assert transformed_types == glue_schema


def test_get_ip_geolocation_returns_selected_fields(
  monkeypatch: pytest.MonkeyPatch,
  faker: Faker,
) -> None:
  country = faker.country()
  country_code = faker.country_code()
  region = faker.state_abbr()
  regionname = faker.state()
  city = faker.city()
  postal_code = faker.postcode()
  latitude = float(faker.latitude())
  longitude = float(faker.longitude())
  time_zone = faker.timezone()
  ip_address = faker.ipv4()

  response = Mock()
  response.json.return_value = {
    "country": country,
    "countryCode": country_code,
    "region": region,
    "regionName": regionname,
    "city": city,
    "zip": postal_code,
    "lat": latitude,
    "lon": longitude,
    "timezone": time_zone,
    "status": "success",
    "extra": "ignored",
  }
  monkeypatch.setattr(transform_lambda.requests, "get", Mock(return_value=response))

  result = transform_lambda.get_ip_geolocation(ip_address)

  response.raise_for_status.assert_called_once_with()
  assert result == {
    "country": country,
    "countryCode": country_code,
    "region": region,
    "regionName": regionname,
    "city": city,
    "zip": postal_code,
    "lat": latitude,
    "lon": longitude,
    "timezone": time_zone,
  }


def test_get_ip_geolocation_returns_empty_dict_on_request_failure(
  monkeypatch: pytest.MonkeyPatch,
  faker: Faker,
) -> None:
  monkeypatch.setattr(
    transform_lambda.requests,
    "get",
    Mock(side_effect=requests.RequestException("service unavailable")),
  )

  assert transform_lambda.get_ip_geolocation(faker.ipv4()) == {}
