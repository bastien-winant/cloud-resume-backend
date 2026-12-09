from typing import Generator

import pytest
from playwright.sync_api import Playwright, APIRequestContext

@pytest.fixture(scope="session")
def api_request_context(playwright: Playwright) -> Generator[APIRequestContext, None, None]:
  request_context = playwright.request.new_context(base_url="https://oyu4bh3lua.execute-api.eu-central-1.amazonaws.com")
  yield request_context
  request_context.dispose()

def test_rejects_get(api_request_context: APIRequestContext) -> None:
  response = api_request_context.get("/visit")
  assert not response.ok

# def test_allows_post(api_request_context: APIRequestContext) -> None:
#   response = api_request_context.post("/visit")
#   assert response.ok

# def test_returns_count(api_request_context: APIRequestContext) -> None:
#   response = api_request_context.post("/visit")
#   data = response.json()

#   assert "visitor_count" in data
#   assert data.get("visitor_count").isnumeric()