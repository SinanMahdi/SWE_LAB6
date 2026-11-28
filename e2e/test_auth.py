"""E2E: accounts (module 1) through the real Flutter web UI, PHP API and MySQL."""
from pages import LoginPage, random_phone


def test_new_patient_can_register_and_lands_on_home(driver, base_url, shots):
    login = LoginPage(driver, shots).open(base_url)
    login.screenshot("01_login")

    home = login.register("E2E Patient", random_phone(), "e2epass123")

    assert home.has_text("Hello, E2E Patient")
    assert home.button("My Appointments").is_displayed()
    home.screenshot("02_home")


def test_wrong_password_shows_the_server_message(driver, base_url, shots):
    phone = random_phone()
    LoginPage(driver, shots).open(base_url).register("E2E Patient", phone, "e2epass123")
    LoginPage(driver).tap("Log out")

    login = LoginPage(driver, shots)
    login.wait_for_text("Log in to HealthFinder")
    login.login(phone, "wrongpass1")

    assert login.has_text("Wrong phone number or password.")
    login.screenshot("01_wrong_password")


def test_client_side_validation_blocks_a_bad_phone(driver, base_url, shots):
    login = LoginPage(driver, shots).open(base_url)
    login.login("12345", "whatever1")

    assert login.has_text("11-digit mobile number")
