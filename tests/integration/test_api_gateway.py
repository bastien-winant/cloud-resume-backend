import os
from typing import Generator

import pytest
from playwright.sync_api import Playwright, APIRequestContext


@pytest.fixture(scope="session")
def api_request_context(playwright: Playwright) -> Generator[APIRequestContext, None, None]:
  base_url = os.getenv("API_BASE_URL")
  if not base_url:
    pytest.skip("Set API_BASE_URL to run live API Gateway integration tests")

  request_context = playwright.request.new_context(base_url=base_url.rstrip("/"))
  yield request_context
  request_context.dispose()


def test_get_returns_visitor_count(api_request_context: APIRequestContext) -> None:
  response = api_request_context.get("/visit")

  assert response.status == 200
  assert response.headers["content-type"].startswith("application/json")

  response_body = response.json()
  assert "visitor_count" in response_body
  assert isinstance(response_body["visitor_count"], str)
  assert response_body["visitor_count"].isnumeric()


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