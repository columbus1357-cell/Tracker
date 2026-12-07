//
//  SnapshotTests.swift
//  SnapshotTests
//
//  Created by Aleksandr on 07.12.2026.
//

import XCTest
import SnapshotTesting
@testable import Tracker

final class SnapshotTests: XCTestCase {

    private var retainedWindow: UIWindow?

    override func tearDown() {
        retainedWindow = nil
        super.tearDown()
    }

    @MainActor
    func testTrackersViewControllerLight() {
        let controller = makeTrackersViewController(style: .light)
        assertSnapshot(
            of: controller,
            as: .image(traits: .init(userInterfaceStyle: .light)),
            record: false
        )
    }

    @MainActor
    func testTrackersViewControllerDark() {
        let controller = makeTrackersViewController(style: .dark)
        assertSnapshot(
            of: controller,
            as: .image(traits: .init(userInterfaceStyle: .dark)),
            record: false
        )
    }

    @MainActor
    private func makeTrackersViewController(style: UIUserInterfaceStyle) -> UIViewController {
        let trackersViewController = TrackersViewController()
        let navController = UINavigationController(rootViewController: trackersViewController)
        navController.overrideUserInterfaceStyle = style

        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.overrideUserInterfaceStyle = style
        window.rootViewController = navController
        window.makeKeyAndVisible()
        retainedWindow = window

        trackersViewController.loadViewIfNeeded()
        navController.view.layoutIfNeeded()

        return navController
    }
}
