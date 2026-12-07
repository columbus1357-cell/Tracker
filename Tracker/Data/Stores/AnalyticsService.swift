//
//  AnalyticsService.swift
//  Tracker
//
//  Created by Aleksandr on 07.12.2026.
//

import AppMetricaCore
import Foundation

// MARK: - AnalyticsServiceProtocol

protocol AnalyticsServiceProtocol {
    func reportEvent(name: String, parameters: [AnyHashable: Any]?)
}

// MARK: - AnalyticsService

final class AnalyticsService: AnalyticsServiceProtocol {

    // MARK: - Static Properties

    static let shared = AnalyticsService()

    // MARK: - Initialization

    private init() {}

    // MARK: - Public Methods

    func reportEvent(name: String, parameters: [AnyHashable: Any]? = nil) {
        #if DEBUG
        print("[Analytics] event: \(name), parameters: \(parameters ?? [:])")
        #endif

        AppMetrica.reportEvent(name: name, parameters: parameters) { error in
            #if DEBUG
            print("[Analytics] Failed to report event '\(name)': \(error.localizedDescription)")
            #endif
        }
    }
}
