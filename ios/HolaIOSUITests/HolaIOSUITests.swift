import XCTest

final class HolaIOSUITests: XCTestCase {
    @MainActor
    func testCambiaElSaludoAlEscribirUnNombre() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()

        let greeting = app.staticTexts["greetingLabel"]
        XCTAssertTrue(greeting.waitForExistence(timeout: 30))
        XCTAssertEqual(greeting.label, "¡Hola, mundo!")

        let field = app.textFields["nameField"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText("Mundo")

        let expected = NSPredicate(format: "label == %@", "¡Hola, Mundo!")
        let updated = XCTNSPredicateExpectation(predicate: expected, object: greeting)
        XCTAssertEqual(XCTWaiter().wait(for: [updated], timeout: 10), .completed)
    }
}
