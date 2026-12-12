import XCTest
@testable import Photostrip

final class PhotoboothSessionTests: XCTestCase {

    func testInitialState() {
        let session = PhotoboothSession(configuration: .three, stripText: "")
        XCTAssertEqual(session.totalShots, 3)
        XCTAssertEqual(session.shotsTaken, 0)
        XCTAssertEqual(session.remainingShots, 3)
        XCTAssertFalse(session.isComplete)
        XCTAssertEqual(session.stripBackgroundStyle, .classicWhite)
        XCTAssertEqual(session.photoFilter, .original)
        XCTAssertEqual(session.photoFrameStyle, .none)
    }

    func testAddPhoto() {
        let session = PhotoboothSession(configuration: .two, stripText: "")
        let image = UIImage()
        session.addPhoto(image)
        XCTAssertEqual(session.shotsTaken, 1)
        XCTAssertEqual(session.remainingShots, 1)
        XCTAssertFalse(session.isComplete)
    }

    func testIsCompleteAfterAllShots() {
        let session = PhotoboothSession(configuration: .one, stripText: "")
        session.addPhoto(UIImage())
        XCTAssertTrue(session.isComplete)
        XCTAssertEqual(session.remainingShots, 0)
    }

    func testCannotAddMoreThanAllowed() {
        let session = PhotoboothSession(configuration: .one, stripText: "")
        session.addPhoto(UIImage())
        session.addPhoto(UIImage()) // moet genegeerd worden
        XCTAssertEqual(session.shotsTaken, 1)
    }

    func testReset() {
        let session = PhotoboothSession(configuration: .three, stripText: "")
        session.addPhoto(UIImage())
        session.addPhoto(UIImage())
        session.reset()
        XCTAssertEqual(session.shotsTaken, 0)
        XCTAssertFalse(session.isComplete)
    }

    func testCanStoreSelectedStripStyles() {
        let session = PhotoboothSession(
            configuration: .two,
            stripText: "Lois 13",
            stripBackgroundStyle: .purpleStars,
            photoFilter: .sepia,
            photoFrameStyle: .confetti
        )

        XCTAssertEqual(session.stripText, "Lois 13")
        XCTAssertEqual(session.stripBackgroundStyle, .purpleStars)
        XCTAssertEqual(session.photoFilter, .sepia)
        XCTAssertEqual(session.photoFrameStyle, .confetti)
    }
}

final class ShotConfigurationTests: XCTestCase {

    func testRawValues() {
        XCTAssertEqual(ShotConfiguration.one.rawValue,   1)
        XCTAssertEqual(ShotConfiguration.two.rawValue,   2)
        XCTAssertEqual(ShotConfiguration.three.rawValue, 3)
    }

    func testDisplayNames() {
        XCTAssertEqual(ShotConfiguration.one.displayName,   "1 foto")
        XCTAssertEqual(ShotConfiguration.two.displayName,   "2 foto's")
        XCTAssertEqual(ShotConfiguration.three.displayName, "3 foto's")
    }

    func testAllCasesCount() {
        XCTAssertEqual(ShotConfiguration.allCases.count, 3)
    }
}

final class PhotoFilterServiceTests: XCTestCase {

    func testOriginalFilterReturnsInputImage() {
        let service = PhotoFilterService()
        let image = makeTestImage()

        let result = service.applyFilter(.original, to: image)

        XCTAssertEqual(result.pngData(), image.pngData())
    }

    func testStyledFiltersPreserveImageSize() {
        let service = PhotoFilterService()
        let image = makeTestImage()

        for option in PhotoFilterOption.allCases where option != .original {
            let result = service.applyFilter(option, to: image)

            XCTAssertEqual(result.size.width, image.size.width, accuracy: 0.001)
            XCTAssertEqual(result.size.height, image.size.height, accuracy: 0.001)
            XCTAssertNotNil(result.cgImage)
        }
    }

    func testServiceFallsBackToOriginalImageWhenInputCannotBeProcessed() {
        let service = PhotoFilterService()
        let image = UIImage()

        let result = service.applyFilter(.sepia, to: image)

        XCTAssertEqual(result.pngData(), image.pngData())
    }

    private func makeTestImage() -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 40))
        return renderer.image { context in
            UIColor.systemPink.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 20, height: 40))
            UIColor.systemBlue.setFill()
            context.fill(CGRect(x: 20, y: 0, width: 20, height: 20))
            UIColor.systemYellow.setFill()
            context.fill(CGRect(x: 20, y: 20, width: 20, height: 20))
        }
    }
}

final class ChristmasThemeTests: XCTestCase {

    func testChristmasCasesAreAvailable() {
        XCTAssertEqual(StripBackgroundStyle.allCases.count, 9)
        XCTAssertEqual(PhotoFrameStyle.allCases.count, 8)
        XCTAssertEqual(PhotoBackgroundStyle.allCases.count, 9)

        XCTAssertTrue(StripBackgroundStyle.winterNight.isChristmas)
        XCTAssertTrue(StripBackgroundStyle.christmasPine.isChristmas)
        XCTAssertTrue(StripBackgroundStyle.candyCane.isChristmas)
        XCTAssertFalse(StripBackgroundStyle.classicWhite.isChristmas)

        XCTAssertTrue(PhotoFrameStyle.snowflakes.isChristmas)
        XCTAssertTrue(PhotoFrameStyle.santa.isChristmas)
        XCTAssertTrue(PhotoFrameStyle.christmasTree.isChristmas)
        XCTAssertFalse(PhotoFrameStyle.none.isChristmas)

        XCTAssertTrue(PhotoBackgroundStyle.winterWonderland.isChristmas)
        XCTAssertTrue(PhotoBackgroundStyle.santaScene.isChristmas)
        XCTAssertTrue(PhotoBackgroundStyle.christmasTree.isChristmas)
        XCTAssertFalse(PhotoBackgroundStyle.rainbow.isChristmas)
    }

    func testNeutralThenChristmasOptionsAppearFirst() {
        XCTAssertEqual(
            Array(StripBackgroundStyle.allCases.prefix(4)),
            [.classicWhite, .winterNight, .christmasPine, .candyCane]
        )
        XCTAssertEqual(
            Array(PhotoFrameStyle.allCases.prefix(4)),
            [.none, .snowflakes, .santa, .christmasTree]
        )
        XCTAssertEqual(
            Array(PhotoBackgroundStyle.allCases.prefix(4)),
            [.none, .winterWonderland, .santaScene, .christmasTree]
        )
    }

    func testChristmasDisplayNamesAreAvailable() {
        for style in StripBackgroundStyle.allCases {
            XCTAssertFalse(style.displayName.isEmpty)
        }
        for style in PhotoFrameStyle.allCases {
            XCTAssertFalse(style.displayName.isEmpty)
        }
        for style in PhotoBackgroundStyle.allCases {
            XCTAssertFalse(style.displayName.isEmpty)
        }
    }

    func testNormalizedOrientationProducesUprightImage() {
        let format = UIGraphicsImageRendererFormat.preferred()
        format.scale = 1
        let source = UIGraphicsImageRenderer(
            size: CGSize(width: 20, height: 30),
            format: format
        ).image { context in
            UIColor.systemRed.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 20, height: 30))
        }

        let rotated = UIImage(cgImage: source.cgImage!, scale: 1, orientation: .right)
        let normalized = rotated.normalizedUpOrientation()

        XCTAssertEqual(normalized.imageOrientation, .up)
        XCTAssertEqual(normalized.size.width, 30, accuracy: 0.001)
        XCTAssertEqual(normalized.size.height, 20, accuracy: 0.001)

        let downscaled = rotated.normalizedUpOrientation(maxDimension: 10)
        XCTAssertEqual(downscaled.imageOrientation, .up)
        XCTAssertEqual(max(downscaled.size.width, downscaled.size.height), 10, accuracy: 0.001)
    }

    func testSantaHatStampingKeepsImageDimensions() {
        let format = UIGraphicsImageRendererFormat.preferred()
        format.scale = 1
        let source = UIGraphicsImageRenderer(
            size: CGSize(width: 120, height: 160),
            format: format
        ).image { context in
            UIColor.systemBlue.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 120, height: 160))
        }

        let face = DetectedFace(
            boundingBox: CGRect(x: 35, y: 40, width: 50, height: 60),
            roll: 0
        )
        let stamped = SantaHatService().stampHats(on: source, faces: [face])

        XCTAssertEqual(stamped.size, source.size)
        XCTAssertEqual(stamped.scale, source.scale)
        XCTAssertNotEqual(stamped.pngData(), source.pngData())
    }

    func testSantaHatStampingWithoutFacesReturnsOriginal() {
        let format = UIGraphicsImageRendererFormat.preferred()
        format.scale = 1
        let source = UIGraphicsImageRenderer(
            size: CGSize(width: 60, height: 60),
            format: format
        ).image { context in
            UIColor.systemGreen.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 60, height: 60))
        }

        let result = SantaHatService().stampHats(on: source, faces: [])

        XCTAssertEqual(result.pngData(), source.pngData())
    }

    func testChristmasTextPresetsAreUniqueAndNonEmpty() {
        XCTAssertEqual(ChristmasTextPreset.all.count, 3)
        XCTAssertEqual(Set(ChristmasTextPreset.all.map(\.id)).count, 3)

        for preset in ChristmasTextPreset.all {
            XCTAssertFalse(preset.text.isEmpty)
        }
    }
}
