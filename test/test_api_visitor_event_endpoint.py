from typing import Generator

import pytest
from playwright.sync_api import Playwright, APIRequestContext

@pytest.fixture(scope="session")
def api_request_context(playwright: Playwright) -> Generator[APIRequestContext, None, None]:
  request_context = playwright.request.new_context(base_url="https://e58bgws9r3.execute-api.eu-central-1.amazonaws.com/visitor-event")
  yield request_context
  request_context.dispose()

@pytest.fixture(scope="class")
def post_api_event(api_request_context: APIRequestContext):
  return api_request_context.post("")

@pytest.fixture(scope="class")
def get_api_event(api_request_context: APIRequestContext):
  return api_request_context.get("")

class TestAPIVisitorEventEndpoint:
  def test_should_accept_post_request(self, post_api_event) -> None:
    assert post_api_event.ok

  def test_should_include_request_context(self, post_api_event) -> None:
    data = post_api_event.json()
    assert 'requestContext' in data

  def test_should_refuse_get_request(self, get_api_event) -> None:
    assert not get_api_event.ok