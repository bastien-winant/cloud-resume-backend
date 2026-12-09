import json
from typing import Generator

import pytest
from playwright.sync_api import Playwright, APIRequestContext


@pytest.fixture(scope="session")
def api_request_context(playwright: Playwright) -> Generator[APIRequestContext, None, None]:
  request_context = playwright.request.new_context(base_url="https://oyu4bh3lua.execute-api.eu-central-1.amazonaws.com")
  yield request_context
  request_context.dispose()


def test_get_is_rejected(api_request_context: APIRequestContext) -> None:
  response = api_request_context.get("/visit")
  assert not response.ok


def test_post_returns_visitor_count_and_submitted_event(
  api_request_context: APIRequestContext,
) -> None:
  response = api_request_context.post(
    "/visit",
    headers={"Content-Type": "application/json"},
  )

  assert response.status == 200
  assert response.headers["content-type"].startswith("application/json")

  response_body = response.json()
  assert "visitor_count" in response_body
  assert isinstance(response_body["visitor_count"], str)
  assert response_body["visitor_count"].isnumeric()