from typing import Generator

import pytest
from playwright.sync_api import Playwright, APIRequestContext

@pytest.fixture(scope="session")
def api_request_context(playwright: Playwright) -> Generator[APIRequestContext, None, None]:
  request_context = playwright.request.new_context(base_url="https://e58bgws9r3.execute-api.eu-central-1.amazonaws.com/visitor-event/count")
  yield request_context
  request_context.dispose()

@pytest.fixture(scope="class")
def put_api_event(api_request_context: APIRequestContext):
  return api_request_context.put("")

@pytest.fixture(scope="class")
def get_api_event(api_request_context: APIRequestContext):
  return api_request_context.get("")

@pytest.fixture(scope="class")
def post_api_event(api_request_context: APIRequestContext):
  return api_request_context.post("")


class TestAPIVisitorEventCountEndpoint:
  def test_should_accept_get_request(self, get_api_event) -> None:
    assert get_api_event.ok

  def test_get_request_should_return_count(self, get_api_event) -> None:
    response_body = get_api_event.json()
    assert 'count' in response_body

  def test_get_request_should_return_number(self, get_api_event) -> None:
    response_body = get_api_event.json()
    count = response_body.get('count', '')
    assert count.isnumeric()

  def test_should_accept_put_request(self, put_api_event) -> None:
    assert put_api_event.ok

  def test_put_request_should_return_count(self, put_api_event) -> None:
    response_body = put_api_event.json()
    assert 'count' in response_body

  def test_put_request_should_return_number(self, put_api_event) -> None:
    response_body = put_api_event.json()
    count = response_body.get('count', '')
    assert count.isnumeric()

  def test_put_request_should_increase_count(self, get_api_event, put_api_event) -> None:
    get_response_body = get_api_event.json()
    get_count = int(get_response_body.get('count', ''))

    put_response_body = put_api_event.json()
    put_count = int(put_response_body.get('count', ''))

    assert put_count == (get_count + 1)



  def test_should_refuse_post_request(self, post_api_event) -> None:
    assert not post_api_event.ok