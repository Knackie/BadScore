import XCTest

@MainActor
final class ScoreUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-uitest", "-reset", "-playTo21", "NO"]
        app.launch()
    }

    private func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    private func tap(_ identifier: String, times: Int = 1) {
        let target = element(identifier)
        XCTAssertTrue(target.waitForExistence(timeout: 10), "\(identifier) introuvable")
        for _ in 0..<times { target.tap() }
    }

    private func assertScore(_ side: String, _ expected: String, line: UInt = #line) {
        XCTAssertEqual(element("plus-\(side)").value as? String, expected, line: line)
    }

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testPointsEtMoinsUn() {
        capture("1-accueil")
        tap("serve-me")
        tap("plus-me", times: 3)
        tap("plus-opponent", times: 2)
        assertScore("me", "3")
        assertScore("opponent", "2")

        tap("minus-me")
        assertScore("me", "2")
        assertScore("opponent", "2")

        tap("minus-opponent", times: 3)
        assertScore("opponent", "0")
        capture("2-score")
    }

    func testAppuiLongNeChangePasLeScore() {
        tap("serve-me")
        tap("plus-me")
        element("plus-opponent").press(forDuration: 1)
        assertScore("me", "1")
        assertScore("opponent", "0")
        capture("3-service-adversaire")
    }

    func testMoinsUnRouvreLeSet() {
        tap("serve-me")
        tap("plus-opponent", times: 9)
        tap("plus-me", times: 15)
        XCTAssertTrue(element("next").waitForExistence(timeout: 5))
        capture("4-fin-de-set")

        tap("minus-me")
        assertScore("me", "14")
        assertScore("opponent", "9")
        capture("5-set-rouvert")

        tap("plus-me")
        tap("next")
        assertScore("me", "0")
    }

    /// Fermer l'app en plein match ne perd rien.
    func testLeMatchReprendApresFermeture() {
        tap("serve-opponent")
        tap("plus-me", times: 3)
        tap("plus-opponent", times: 2)
        app.terminate()

        app.launchArguments = ["-uitest", "-playTo21", "NO"]
        app.launch()
        XCTAssertTrue(element("plus-me").waitForExistence(timeout: 10))
        assertScore("me", "3")
        assertScore("opponent", "2")
    }

    func testArreterRangeLeMatchDansLHistorique() {
        tap("serve-me")
        tap("plus-me", times: 15)
        tap("next")
        tap("plus-opponent", times: 4)
        tap("menu")
        XCTAssertTrue(element("stop").waitForExistence(timeout: 5))
        sleep(1)
        capture("6-menu")
        tap("stop")
        XCTAssertTrue(element("serve-me").waitForExistence(timeout: 10))
        app.swipeUp()
        capture("7-accueil-bas")
        app.buttons["Historique"].tap()
        XCTAssertTrue(app.staticTexts["15-0  (0-4)"].waitForExistence(timeout: 5))
        capture("8-historique")
    }

    /// La zone -1 occupe environ 20 % du bas de l'écran.
    func testHauteurDeLaZoneMoinsUn() {
        tap("serve-me")
        let button = element("minus-me")
        XCTAssertTrue(button.waitForExistence(timeout: 10))
        let ratio = button.frame.height / app.frame.height
        XCTAssertEqual(ratio, 0.2, accuracy: 0.03)
        XCTAssertEqual(button.frame.maxY, app.frame.maxY, accuracy: 2)
    }
}
