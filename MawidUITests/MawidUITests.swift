import XCTest

/// End-to-end checks of every screen and button, plus App Store screenshots.
/// Screenshots are also written to the folder in the SCREENSHOT_DIR environment
/// variable (set by CI through TEST_RUNNER_SCREENSHOT_DIR).
final class MawidUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    /// Language arguments come first and the app's own flag last, so the
    /// flag is never read as the value of another argument.
    private func launch(_ flag: String, language: String = "en", locale: String = "en_US") -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(\(language))", "-AppleLocale", locale, flag]
        app.launch()
        return app
    }

    /// Event rows in the list. (Section headers are cells too on iOS 26,
    /// so rows are found by their identifier, not by app.cells.)
    private func eventRows(in app: XCUIApplication) -> XCUIElementQuery {
        let buttons = app.buttons.matching(identifier: "eventRow")
        return buttons.count > 0 ? buttons : app.descendants(matching: .any).matching(identifier: "eventRow")
    }

    private func element(in app: XCUIApplication, containing text: String) -> XCUIElement {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", text))
            .firstMatch
    }

    // MARK: Functional flow

    func testCreateEditAndDeleteEvent() {
        let app = launch("-uiTestEmpty")

        // The empty-state button opens the editor; Save stays disabled until there is a title.
        app.buttons["emptyAddButton"].tap()
        let title = app.textFields["titleField"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["saveButton"].isEnabled, "Save must be disabled with an empty title")
        title.tap()
        title.typeText("Road trip")
        XCTAssertTrue(app.buttons["saveButton"].isEnabled)
        app.buttons["saveButton"].tap()

        // The new event appears in the list.
        let row = element(in: app, containing: "Road trip")
        XCTAssertTrue(row.waitForExistence(timeout: 5))

        // Detail screen shows the count.
        row.tap()
        XCTAssertTrue(app.staticTexts["days left"].waitForExistence(timeout: 5))

        // Edit the title.
        app.buttons["editButton"].tap()
        let editField = app.textFields["titleField"]
        XCTAssertTrue(editField.waitForExistence(timeout: 5))
        editField.coordinate(withNormalizedOffset: CGVector(dx: 0.97, dy: 0.5)).tap()
        editField.typeText(" 2")
        app.buttons["saveButton"].tap()
        XCTAssertTrue(element(in: app, containing: "Road trip 2").waitForExistence(timeout: 5))

        // Delete it, confirming in the dialog; the list returns to its empty state.
        app.buttons["deleteButton"].tap()
        let confirm = app.buttons["Delete"].firstMatch
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        confirm.tap()
        XCTAssertTrue(app.buttons["emptyAddButton"].waitForExistence(timeout: 5))
    }

    func testCancelDoesNotCreateEvent() {
        let app = launch("-uiTestEmpty")
        app.buttons["addButton"].tap()
        let title = app.textFields["titleField"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        title.tap()
        title.typeText("Not saved")
        app.buttons["cancelButton"].tap()
        XCTAssertTrue(app.buttons["emptyAddButton"].waitForExistence(timeout: 5))
        XCTAssertFalse(element(in: app, containing: "Not saved").exists)
    }

    func testSettingsOpensAndCloses() {
        let app = launch("-uiTestSeed")
        app.buttons["settingsButton"].tap()
        XCTAssertTrue(app.buttons["doneButton"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Version"].exists)
        app.buttons["doneButton"].tap()
        XCTAssertTrue(app.buttons["addButton"].waitForExistence(timeout: 5))
    }

    func testSeededListShowsAllEvents() {
        let app = launch("-uiTestSeed")
        XCTAssertTrue(app.descendants(matching: .any).matching(identifier: "eventRow").firstMatch.waitForExistence(timeout: 5))
        let buttons = app.buttons.matching(identifier: "eventRow")
        if buttons.count > 0 {
            XCTAssertEqual(buttons.count, 5)
        } else {
            XCTAssertGreaterThanOrEqual(eventRows(in: app).count, 5)
        }
    }

    // MARK: Screenshots (iPhone 6.9-inch in CI)

    func testScreenshotsEnglish() {
        captureScreenshots(language: "en", locale: "en_US")
    }

    func testScreenshotsArabic() {
        captureScreenshots(language: "ar", locale: "ar_SA")
    }

    private func captureScreenshots(language: String, locale: String) {
        let app = launch("-uiTestSeed", language: language, locale: locale)
        XCTAssertTrue(app.buttons["addButton"].waitForExistence(timeout: 5))
        sleep(1)
        save("\(language)-1-list")

        XCTAssertTrue(app.descendants(matching: .any).matching(identifier: "eventRow").firstMatch.waitForExistence(timeout: 5))
        eventRows(in: app).firstMatch.tap()
        XCTAssertTrue(app.buttons["editButton"].waitForExistence(timeout: 5))
        sleep(1)
        save("\(language)-2-detail")

        app.buttons["editButton"].tap()
        XCTAssertTrue(app.buttons["cancelButton"].waitForExistence(timeout: 5))
        sleep(1)
        save("\(language)-3-edit")
        app.buttons["cancelButton"].tap()
    }

    private func save(_ name: String) {
        let shot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        if let dir = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"], !dir.isEmpty {
            let url = URL(fileURLWithPath: dir).appendingPathComponent("\(name).png")
            try? shot.pngRepresentation.write(to: url)
        }
    }
}
