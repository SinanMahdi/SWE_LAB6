"""Page objects for the HealthFinder Flutter web build.

Flutter draws on a canvas, so Selenium works through the accessibility
(semantics) DOM that main.dart turns on for the web:
  * buttons  -> <flt-semantics role="button"> with the button text
  * inputs   -> real <input aria-label="<labelText>">
  * chips    -> <flt-semantics role="checkbox" aria-label="Sat 5 Dec\n20 seats left">
All locators live here, so a UI change means editing one class, not every test.
"""
from __future__ import annotations

import random
import time
from pathlib import Path

from selenium.common.exceptions import StaleElementReferenceException
from selenium.webdriver.common.by import By
from selenium.webdriver.common.keys import Keys
from selenium.webdriver.remote.webdriver import WebDriver
from selenium.webdriver.remote.webelement import WebElement
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait


def random_phone() -> str:
    return "017" + str(random.randint(10_000_000, 99_999_999))


class Page:
    def __init__(self, driver: WebDriver, shots: Path | None = None, timeout: float = 20):
        self.d = driver
        self.wait = WebDriverWait(driver, timeout)
        self.shots = shots

    # --- generic helpers -------------------------------------------------
    def button(self, text: str) -> WebElement:
        xpath = f"//flt-semantics[@role='button' and normalize-space(.)='{text}']"
        return self.wait.until(EC.element_to_be_clickable((By.XPATH, xpath)))

    def tap(self, text: str) -> None:
        self.click_fresh(lambda: self.button(text))

    @staticmethod
    def click_fresh(find, attempts: int = 5) -> None:
        """Find and click, again if the element went stale in between.

        Flutter rebuilds its semantics DOM after a state change (e.g. choosing
        a day chip), so an element found a moment ago can be replaced before
        the click lands. On GitHub's runners this failed the booking test on
        PR 15 every time; locally it never did.
        """
        for attempt in range(attempts):
            try:
                find().click()
                return
            except StaleElementReferenceException:
                if attempt == attempts - 1:
                    raise
                time.sleep(0.5)  # let Flutter finish rebuilding, then look again

    def field(self, label: str) -> WebElement:
        return self.wait.until(EC.element_to_be_clickable((By.CSS_SELECTOR, f"input[aria-label='{label}']")))

    def type(self, label: str, value: str, attempts: int = 3) -> None:
        """Type into a field, then read the value back and type again if it is wrong.

        On GitHub's runners Flutter sometimes dropped the keys: the phone number
        was typed, yet the field was empty when "Register" was pressed, so the
        registration test timed out (main after PR 16). Locally it never happened.
        """
        for _ in range(attempts):
            try:
                el = self.field(label)
                el.click()
                if el.get_property("value"):
                    el.send_keys(Keys.CONTROL, "a")
                    el.send_keys(Keys.BACKSPACE)
                el.send_keys(value)
            except StaleElementReferenceException:
                pass
            time.sleep(0.3)  # give Flutter time to rebuild before checking
            if self.value_of(label) == value:
                return
        raise AssertionError(f"could not type {value!r} into {label!r}")

    def value_of(self, label: str) -> str:
        for _ in range(3):
            try:
                return self.field(label).get_property("value") or ""
            except StaleElementReferenceException:
                time.sleep(0.3)
        return ""

    def wait_for_text(self, text: str) -> WebElement:
        xpath = (f"//flt-semantics[contains(normalize-space(.), \"{text}\") "
                 f"or contains(@aria-label, \"{text}\")]")
        return self.wait.until(EC.presence_of_element_located((By.XPATH, xpath)))

    def has_text(self, text: str) -> bool:
        try:
            self.wait_for_text(text)
            return True
        except Exception:  # noqa: BLE001 - timeout means "not there"
            return False

    def screenshot(self, name: str) -> None:
        if self.shots is not None:
            self.shots.mkdir(parents=True, exist_ok=True)
            self.d.save_screenshot(str(self.shots / f"{name}.png"))


class LoginPage(Page):
    def open(self, base_url: str) -> "LoginPage":
        self.d.get(base_url)
        self.wait_for_text("Log in to HealthFinder")
        return self

    def login(self, phone: str, password: str) -> None:
        self.type("Phone number", phone)
        self.type("Password", password)
        self.tap("Log in")

    def register(self, name: str, phone: str, password: str) -> "HomePage":
        self.tap("Create an account")
        self.type("Full name", name)
        self.type("Phone number", phone)
        self.type("Password", password)
        self.tap("Register")
        home = HomePage(self.d, self.shots)
        home.wait_for_text(f"Hello, {name}")
        return home

    def continue_as_guest(self) -> "HomePage":
        self.tap("Continue as guest")
        home = HomePage(self.d, self.shots)
        home.button("Look for Doctor")
        return home


class HomePage(Page):
    def find_doctor(self, name: str) -> "ResultsPage":
        self.tap("Look for Doctor")
        self.type("Doctor Name", name)
        self.tap("Search")
        results = ResultsPage(self.d, self.shots)
        results.wait_for_text("doctor(s) found")
        return results

    def find_hospital(self, name: str) -> "ResultsPage":
        self.tap("Look for Hospital")
        self.type("Hospital Name", name)
        self.tap("Search")
        results = ResultsPage(self.d, self.shots)
        results.wait_for_text("hospital(s) found")
        return results

    def open(self, menu_entry: str) -> Page:
        self.tap(menu_entry)
        return Page(self.d, self.shots)


class ResultsPage(Page):
    def cards(self) -> list[WebElement]:
        return self.d.find_elements(By.XPATH, "//flt-semantics[@aria-label='Tap to view detailed info']")

    def open_first(self) -> "DoctorDetailsPage":
        self.wait.until(lambda d: self.cards())
        self.click_fresh(lambda: self.cards()[0])
        details = DoctorDetailsPage(self.d, self.shots)
        details.button("Book an Appointment")
        return details


class DoctorDetailsPage(Page):
    def book(self) -> "BookingPage":
        self.tap("Book an Appointment")
        booking = BookingPage(self.d, self.shots)
        booking.wait.until(lambda d: booking.day_chips())
        return booking


class BookingPage(Page):
    def day_chips(self) -> list[WebElement]:
        return self.d.find_elements(By.CSS_SELECTOR, "flt-semantics[role='checkbox']")

    def pick_last_open_day(self) -> str:
        # The last chip is days ahead, so the test never depends on today's chamber hours.
        label = (self.day_chips()[-1].get_attribute("aria-label") or "").split("\n")[0]
        self.click_fresh(lambda: self.day_chips()[-1])
        return label

    def confirm(self) -> None:
        self.tap("Confirm booking")
        self.wait_for_text("confirmed")


class PaymentPage(Page):
    def pay_with_bkash(self, wallet: str) -> None:
        self.wait_for_text("Amount:")
        self.type("bKash wallet number", wallet)
        self.tap("Pay now")
