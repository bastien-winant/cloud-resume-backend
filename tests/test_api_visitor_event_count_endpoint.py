from typing import Generator

import pytest
from playwright.sync_api import Playwright, APIRequestContext

@pytest.fixture(scope="session")
def api_request_context(playwright: Playwright) -> Generator[APIRequestContext, None, None]:
  request_context = playwright.request.new_context(base_url="https://shnsvb3daj.execute-api.eu-central-1.amazonaws.com/request-event/count")
  yield request_context
  request_context.dispose()

@pytest.fixture(scope="class")
def get_api_event(api_request_context: APIRequestContext):
  return api_request_context.get("")

@pytest.fixture(scope="class")
def post_api_event(api_request_context: APIRequestContext):
  return api_request_context.post("")

@pytest.fixture(scope="class")
def get_response_body(get_api_event):
  return get_api_event.json()

class TestAPIVisitorEventCountEndpoint:
  def test_should_accept_get_request(self, get_api_event) -> None:
    assert get_api_event.ok

  def test_get_request_should_return_count(self, get_response_body) -> None:
    assert 'count' in get_response_body

  def test_get_request_should_return_number(self, get_response_body) -> None:
    count = get_response_body.get('count', '')
    assert count.isnumeric()

  def test_should_refuse_post_request(self, post_api_event) -> None:
    assert not post_api_event.ok