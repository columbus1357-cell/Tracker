//
//  StatisticsViewController.swift
//  Tracker
//
//  Created by Aleksandr on 24.11.2026.
//

import UIKit

// MARK: - StatisticsViewController

final class StatisticsViewController: UIViewController {

    // MARK: - Constants

    private enum Constants {
        static let horizontalInset: CGFloat = 16
        static let cardSpacing: CGFloat = 12
        static let stackTopOffset: CGFloat = 24
        static let emptyImageSize: CGFloat = 80
        static let emptyLabelTopSpacing: CGFloat = 8
    }

    // MARK: - Properties

    private let trackerRecordStore = TrackerRecordStore()
    private let trackerCategoryStore = TrackerCategoryStore()

    private let bestPeriodCard = StatisticsMetricCardView()
    private let perfectDaysCard = StatisticsMetricCardView()
    private let completedTrackersCard = StatisticsMetricCardView()
    private let averageValueCard = StatisticsMetricCardView()

    // MARK: - UI Elements

    private lazy var cardsStackView: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [
            bestPeriodCard,
            perfectDaysCard,
            completedTrackersCard,
            averageValueCard
        ])
        stackView.axis = .vertical
        stackView.spacing = Constants.cardSpacing
        stackView.alignment = .fill
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()

    private lazy var emptyStateImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(resource: .emptyStatisticsIcon)
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private lazy var emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = NSLocalizedString(
            "statistics.empty.title",
            comment: "Empty state title when there is no statistics data"
        )
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = UIColor(resource: .ypBlack)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(resource: .ypWhite)
        setupNavigationBar()
        setupViews()
        setupConstraints()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateStatistics()
    }

    // MARK: - Private Methods

    private func setupNavigationBar() {
        title = NSLocalizedString("tab.statistics", comment: "Statistics screen title")

        if let navBar = navigationController?.navigationBar {
            navBar.prefersLargeTitles = true
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(resource: .ypWhite)
            appearance.shadowColor = .clear
            appearance.largeTitleTextAttributes = [.foregroundColor: UIColor(resource: .ypBlack)]
            appearance.titleTextAttributes = [.foregroundColor: UIColor(resource: .ypBlack)]
            navBar.standardAppearance = appearance
            navBar.scrollEdgeAppearance = appearance
        }
    }

    private func setupViews() {
        view.addSubview(cardsStackView)
        view.addSubview(emptyStateImageView)
        view.addSubview(emptyStateLabel)
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            cardsStackView.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor,
                constant: Constants.stackTopOffset
            ),
            cardsStackView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: Constants.horizontalInset
            ),
            cardsStackView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -Constants.horizontalInset
            ),

            emptyStateImageView.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            emptyStateImageView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            emptyStateImageView.widthAnchor.constraint(equalToConstant: Constants.emptyImageSize),
            emptyStateImageView.heightAnchor.constraint(equalToConstant: Constants.emptyImageSize),

            emptyStateLabel.topAnchor.constraint(
                equalTo: emptyStateImageView.bottomAnchor,
                constant: Constants.emptyLabelTopSpacing
            ),
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor)
        ])
    }

    private func updateStatistics() {
        let records = trackerRecordStore.fetchRecords()
        let hasRecords = !records.isEmpty

        cardsStackView.isHidden = !hasRecords
        emptyStateImageView.isHidden = hasRecords
        emptyStateLabel.isHidden = hasRecords

        guard hasRecords else { return }

        let categories = trackerCategoryStore.fetchCategories()
        let allTrackers = categories.flatMap(\.trackers)

        let completedCount = records.count
        let bestPeriod = calculateBestPeriod(from: records)
        let perfectDays = calculatePerfectDays(records: records, trackers: allTrackers)
        let averageValue = calculateAverageValue(records: records)

        bestPeriodCard.configure(
            value: bestPeriod,
            title: NSLocalizedString("statistics.best_period", comment: "Best period metric title")
        )
        perfectDaysCard.configure(
            value: perfectDays,
            title: NSLocalizedString("statistics.perfect_days", comment: "Perfect days metric title")
        )
        completedTrackersCard.configure(
            value: completedCount,
            title: NSLocalizedString("statistics.completed_trackers", comment: "Completed trackers metric title")
        )
        averageValueCard.configure(
            value: averageValue,
            title: NSLocalizedString("statistics.average_value", comment: "Average value metric title")
        )
    }

    private func calculateBestPeriod(from records: [TrackerRecord]) -> Int {
        let calendar = Calendar.current
        let uniqueStartDays = Array(
            Set(records.map { calendar.startOfDay(for: $0.date) })
        ).sorted()

        guard !uniqueStartDays.isEmpty else { return 0 }

        var maxStreak = 1
        var currentStreak = 1

        for index in 1..<uniqueStartDays.count {
            let previousDay = uniqueStartDays[index - 1]
            let currentDay = uniqueStartDays[index]
            let dayDiff = calendar.dateComponents([.day], from: previousDay, to: currentDay).day ?? 0

            if dayDiff == 1 {
                currentStreak += 1
                maxStreak = max(maxStreak, currentStreak)
            } else {
                currentStreak = 1
            }
        }

        return maxStreak
    }

    private func calculatePerfectDays(records: [TrackerRecord], trackers: [Tracker]) -> Int {
        guard !trackers.isEmpty else { return 0 }

        let calendar = Calendar.current
        var completedIDsByDay: [Date: Set<UUID>] = [:]

        for record in records {
            let day = calendar.startOfDay(for: record.date)
            completedIDsByDay[day, default: []].insert(record.trackerId)
        }

        var perfectDaysCount = 0

        for (day, completedIDs) in completedIDsByDay {
            let scheduledTrackers = trackers.filter { isTracker($0, scheduledOn: day, calendar: calendar) }
            guard !scheduledTrackers.isEmpty else { continue }

            let scheduledIDs = Set(scheduledTrackers.map(\.id))
            if scheduledIDs.isSubset(of: completedIDs) {
                perfectDaysCount += 1
            }
        }

        return perfectDaysCount
    }

    private func calculateAverageValue(records: [TrackerRecord]) -> Int {
        let calendar = Calendar.current
        let uniqueDays = Set(records.map { calendar.startOfDay(for: $0.date) })
        guard !uniqueDays.isEmpty else { return 0 }

        let average = Double(records.count) / Double(uniqueDays.count)
        return Int(average.rounded())
    }

    private func isTracker(_ tracker: Tracker, scheduledOn date: Date, calendar: Calendar) -> Bool {
        if tracker.schedule.isEmpty {
            guard let createdDate = tracker.createdDate else { return false }
            return calendar.isDate(createdDate, inSameDayAs: date)
        } else {
            let systemWeekday = calendar.component(.weekday, from: date)
            let mondayBasedIndex = (systemWeekday + 5) % 7 + 1
            guard let weekday = Weekday(rawValue: mondayBasedIndex) else { return false }
            return tracker.schedule.contains(weekday)
        }
    }
}
