"""Shared Selenium fixtures.

Environment:
  E2E_BASE_URL   Flutter web build (default http://127.0.0.1:8080)
  E2E_HEADED=1   show the browser instead of running headless
"""
from __future__ import annotations

import os
from pathlib import Path

import pytest
from selenium import webdriver

SHOTS = Path(__file__).parent / "screenshots"


@pytest.fixture(scope="session")
def base_url() -> str:
    return os.environ.get("E2E_BASE_URL", "http://127.0.0.1:8080/")


@pytest.fixture
def driver(request):
    options = webdriver.ChromeOptions()
    if os.environ.get("E2E_HEADED") != "1":
        options.add_argument("--headless=new")
    options.add_argument("--window-size=430,932")   # phone-sized viewport
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    drv = webdriver.Chrome(options=options)         # Selenium Manager finds chromedriver
    yield drv
    report = getattr(request.node, "rep_call", None)
    if report is not None and report.failed:
        SHOTS.mkdir(exist_ok=True)
        drv.save_screenshot(str(SHOTS / f"FAILED_{request.node.name}.png"))
    drv.quit()


@pytest.fixture
def shots(request) -> Path:
    return SHOTS / request.node.name


@pytest.hookimpl(hookwrapper=True)
def pytest_runtest_makereport(item, call):
    outcome = yield
    report = outcome.get_result()
    setattr(item, f"rep_{report.when}", report)
