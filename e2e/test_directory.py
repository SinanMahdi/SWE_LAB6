"""E2E: doctor and hospital directory (modules 2 and 3), guest mode."""
from pages import LoginPage


def test_guest_finds_a_doctor_by_name_and_opens_details(driver, base_url, shots):
    home = LoginPage(driver, shots).open(base_url).continue_as_guest()

    results = home.find_doctor("Jamal")
    assert results.has_text("Dr. Jamal Uddin")
    results.screenshot("01_results")

    details = results.open_first()
    assert details.has_text("Chamber Details")
    details.screenshot("02_details")


def test_guest_must_log_in_before_booking(driver, base_url):
    home = LoginPage(driver).open(base_url).continue_as_guest()
    details = home.find_doctor("Jamal").open_first()

    details.tap("Book an Appointment")

    assert details.has_text("Please log in to book an appointment.")


def test_guest_finds_a_hospital(driver, base_url, shots):
    home = LoginPage(driver, shots).open(base_url).continue_as_guest()

    results = home.find_hospital("Barguna")

    assert results.has_text("Barguna General Hospital")
    results.screenshot("01_hospitals")
