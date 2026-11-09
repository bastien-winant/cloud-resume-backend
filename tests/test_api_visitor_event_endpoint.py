from typing import Generator

import pytest
from playwright.sync_api import Playwright, APIRequestContext

@pytest.fixture(scope="session")
def api_request_context(playwright: Playwright) -> Generator[APIRequestContext, None, None]:
  request_context = playwright.request.new_context(base_url="https://shnsvb3daj.execute-api.eu-central-1.amazonaws.com/request-event")
  yield request_context
  request_context.dispose()

@pytest.fixture(scope="class")
def post_api_event(api_request_context: APIRequestContext):
  return api_request_context.post("")

@pytest.fixture(scope="class")
def get_api_event(api_request_context: APIRequestContext):
  return api_request_context.get("")

@pytest.fixture(scope="class")
def post_response_data(post_api_event):
  return post_api_event.json()

class TestAPIVisitorEventEndpoint:
  def test_should_accept_post_request(self, post_api_event) -> None:
    assert post_api_event.ok

  def test_response_should_include_event(self, post_response_data) -> None:
    assert 'event' in post_response_data

  def test_response_should_include_count(self, post_response_data) -> None:
    assert 'count' in post_response_data

  def test_response_count_should_be_numeric(self, post_response_data) -> None:
    count = post_response_data.get('count', '')
    assert count.isnumeric()

  def test_should_include_user_agent(self, post_response_data) -> None:
    event_data = post_response_data.get('event')
    headers = event_data.get("headers", {})
    assert 'user-agent' in headers

  def test_should_include_request_context(self, post_response_data) -> None:
    event_data = post_response_data.get('event')
    assert 'requestContext' in event_data

  def test_should_include_request_id(self, post_response_data) -> None:
    event_data = post_response_data.get('event')
    request_context = event_data.get("requestContext", {})
    assert 'requestId' in request_context

  def test_should_include_time(self, post_response_data) -> None:
    event_data = post_response_data.get('event')
    request_context = event_data.get("requestContext", {})
    assert 'time' in request_context

  def test_should_include_time_epoch(self, post_response_data) -> None:
    event_data = post_response_data.get('event')
    request_context = event_data.get("requestContext", {})
    assert 'timeEpoch' in request_context

  def test_should_include_http_method(self, post_response_data) -> None:
    event_data = post_response_data.get('event')
    request_context = event_data.get("requestContext", {})
    assert 'http' in request_context

  def test_should_include_source_ip(self, post_response_data) -> None:
    event_data = post_response_data.get('event')
    request_context = event_data.get("requestContext", {})
    http_request = request_context.get("http", {})
    assert 'sourceIp' in http_request

  def test_should_refuse_get_request(self, get_api_event) -> None:
    assert not get_api_event.ok