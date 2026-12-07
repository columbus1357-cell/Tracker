//
//  AppDelegate.swift
//  Tracker
//
//  Created by Aleksandr on 23.11.2026.
//

import AppMetricaCore
import CoreData
import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        if let configuration = AppMetricaConfiguration(apiKey: "ff2dae30-fa90-4a58-95e5-f7f005e4bd8c") {
            AppMetrica.activate(with: configuration)
        }
        return true
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        DataBaseStore.shared.saveContext()
    }
    
    // MARK: UISceneSession Lifecycle
    
    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
}
