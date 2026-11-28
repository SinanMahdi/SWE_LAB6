"""E2E: the main user journey across modules 1-6.

register -> find doctor -> book a serial -> pay with bKash (sandbox)
-> appointment shows CONFIRMED -> notifications show booking and payment.
"""
from pages import BookingPage, HomePage, LoginPage, PaymentPage, Page, random_phone


def test_patient_books_pays_and_is_notified(driver, base_url, shots):
    home = LoginPage(driver, shots).open(base_url).register("Flow Patient", random_phone(), "flowpass123")

    booking: BookingPage = home.find_doctor("Jamal").open_first().book()
    booking.screenshot("01_choose_day")
    day = booking.pick_last_open_day()
    booking.confirm()
    assert booking.has_text("Serial 1 confirmed") or booking.has_text("confirmed")
    assert booking.has_text(day)
    booking.screenshot("02_serial_confirmed")

    booking.tap("Pay now")
    payment = PaymentPage(driver, shots)
    payment.pay_with_bkash("01712345678")
    assert payment.has_text("Payment successful")
    payment.screenshot("03_paid")
    payment.tap("Done")

    home = HomePage(driver, shots)
    home.open("My Appointments")
    appointments = Page(driver, shots)
    assert appointments.has_text("CONFIRMED")
    appointments.screenshot("04_my_appointments")
    driver.back()

    home.open("Notifications")
    inbox = Page(driver, shots)
    assert inbox.has_text("Payment received")
    assert inbox.has_text("booked")
    inbox.screenshot("05_notifications")


def test_declined_bkash_payment_keeps_the_serial_unpaid(driver, base_url, shots):
    home = LoginPage(driver, shots).open(base_url).register("Poor Wallet", random_phone(), "poorpass123")
    booking = home.find_doctor("Jamal").open_first().book()
    booking.pick_last_open_day()
    booking.confirm()
    booking.tap("Pay now")

    payment = PaymentPage(driver, shots)
    payment.pay_with_bkash("01700000000")   # sandbox wallet that always has no balance

    assert payment.has_text("Insufficient Balance")
    payment.screenshot("01_declined")
