//
//  TrackersViewController.swift
//  Tracker
//
//  Created by Aleksandr on 24.11.2026.
//

import UIKit

// MARK: - TrackersViewController

final class TrackersViewController: UIViewController {
    
    // MARK: - Properties
    
    private let trackerStore = TrackerStore()
    private let trackerCategoryStore = TrackerCategoryStore()
    private let trackerRecordStore = TrackerRecordStore()
    private let analyticsService: AnalyticsServiceProtocol = AnalyticsService.shared
    
    private var categories: [TrackerCategory] = []
    private var completedTrackers: [TrackerRecord] = [] {
        didSet {
            completedTrackerIDs = Set(completedTrackers.map(\.trackerId))
        }
    }
    private var completedTrackerIDs: Set<UUID> = []
    private var currentDate: Date = Date()
    private var visibleCategories: [TrackerCategory] = []
    private var currentFilter: TrackerFilter = .all
    
    // MARK: - UI Elements
    
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = UIColor(resource: .ypWhite)
        collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 72, right: 0)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.register(
            TrackerCollectionViewCell.self,
            forCellWithReuseIdentifier: TrackerCollectionViewCell.reuseIdentifier
        )
        collectionView.register(
            TrackerCategoryHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: TrackerCategoryHeaderView.reuseIdentifier
        )
        collectionView.dataSource = self
        collectionView.delegate = self
        return collectionView
    }()
    
    private lazy var filterButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(
            NSLocalizedString("filters.button", comment: "Filters button title"),
            for: .normal
        )
        button.titleLabel?.font = .systemFont(ofSize: 17, weight: .medium)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = UIColor(resource: .ypBlue)
        button.layer.cornerRadius = 16
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(filterButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var datePicker: UIDatePicker = {
        let picker = UIDatePicker()
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .compact
        picker.locale = Locale(identifier: "ru_RU")
        picker.calendar.locale = Locale(identifier: "ru_RU")
        picker.overrideUserInterfaceStyle = .light
        picker.backgroundColor = UIColor(red: 240/255, green: 240/255, blue: 240/255, alpha: 1)
        picker.layer.cornerRadius = 8
        picker.layer.masksToBounds = true
        picker.translatesAutoresizingMaskIntoConstraints = false
        picker.widthAnchor.constraint(equalToConstant: 96).isActive = true
        picker.addTarget(self, action: #selector(datePickerValueChanged(_:)), for: .valueChanged)
        return picker
    }()
    
    private lazy var searchController: UISearchController = {
        let controller = UISearchController(searchResultsController: nil)
        controller.searchBar.placeholder = NSLocalizedString(
            "trackers.search.placeholder",
            comment: "Search bar placeholder on Trackers screen"
        )
        controller.obscuresBackgroundDuringPresentation = false
        controller.searchResultsUpdater = self
        return controller
    }()
    
    private lazy var emptyStateImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(resource: .emptyTrackersIcon)
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private lazy var emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = NSLocalizedString(
            "trackers.empty.default",
            comment: "Empty state title when there are no trackers"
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
        setupCollectionView()
        setupFilterButton()
        setupEmptyStateViews()
        loadPersistedData()
        reloadVisibleTrackers()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        analyticsService.reportEvent(
            name: "open",
            parameters: ["screen": "Main"]
        )
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        analyticsService.reportEvent(
            name: "close",
            parameters: ["screen": "Main"]
        )
    }
    
    // MARK: - Private Methods
    
    private func reportClick(item: String) {
        analyticsService.reportEvent(
            name: "click",
            parameters: [
                "screen": "Main",
                "item": item
            ]
        )
    }
    
    private func loadPersistedData() {
        let fetchedCategories = trackerCategoryStore.fetchCategories()
        categories = fetchedCategories
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
            .map { category in
                let sortedTrackers = category.trackers.sorted {
                    $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
                }
                return TrackerCategory(title: category.title, trackers: sortedTrackers)
            }
        completedTrackers = trackerRecordStore.fetchRecords()
    }
    
    private func setupCollectionView() {
        view.addSubview(collectionView)
        
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }
    
    private func setupFilterButton() {
        view.addSubview(filterButton)
        
        NSLayoutConstraint.activate([
            filterButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            filterButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            filterButton.widthAnchor.constraint(equalToConstant: 114),
            filterButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    private func updateFilterButtonAppearance() {
        let isFilterActive = (currentFilter == .completed || currentFilter == .incomplete)
        filterButton.setTitleColor(isFilterActive ? .systemRed : .white, for: .normal)
    }
    
    private func addTracker(_ tracker: Tracker, toCategoryTitle categoryTitle: String) {
        do {
            try trackerStore.add(tracker, toCategoryTitle: categoryTitle)
            loadPersistedData()
        } catch {
            assertionFailure("Failed to save tracker: \(error)")
        }
    }
    
    private func setupNavigationBar() {
        title = NSLocalizedString("trackers.title", comment: "Trackers screen title")
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        
        let addButton = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addButtonTapped)
        )
        addButton.tintColor = UIColor(resource: .ypBlack)
        navigationItem.leftBarButtonItem = addButton
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: datePicker)
        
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
    
    private func setupEmptyStateViews() {
        view.addSubview(emptyStateImageView)
        view.addSubview(emptyStateLabel)
        
        NSLayoutConstraint.activate([
            emptyStateImageView.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            emptyStateImageView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            emptyStateImageView.widthAnchor.constraint(equalToConstant: 80),
            emptyStateImageView.heightAnchor.constraint(equalToConstant: 80),
            
            emptyStateLabel.topAnchor.constraint(equalTo: emptyStateImageView.bottomAnchor, constant: 8),
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor)
        ])
    }
    
    private func reloadVisibleTrackers() {
        let calendar = Calendar.current
        let systemWeekday = calendar.component(.weekday, from: currentDate)
        let mondayBasedIndex = (systemWeekday + 5) % 7 + 1
        let selectedWeekday = Weekday(rawValue: mondayBasedIndex)
        let searchText = searchController.searchBar.text?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
        
        let trackersForDateAndSearch: [TrackerCategory] = categories.compactMap { category in
            let filteredTrackers = category.trackers.filter { tracker in
                let matchesWeekday: Bool
                if tracker.schedule.isEmpty {
                    if let createdDate = tracker.createdDate {
                        matchesWeekday = Calendar.current.isDate(createdDate, inSameDayAs: currentDate)
                    } else {
                        matchesWeekday = false
                    }
                } else if let selectedWeekday {
                    matchesWeekday = tracker.schedule.contains(selectedWeekday)
                } else {
                    matchesWeekday = false
                }
                let matchesSearch = searchText.isEmpty || tracker.title.lowercased().contains(searchText)
                return matchesWeekday && matchesSearch
            }
            guard !filteredTrackers.isEmpty else { return nil }
            return TrackerCategory(title: category.title, trackers: filteredTrackers)
        }
        
        let hasAnyTrackersForDay = !trackersForDateAndSearch.isEmpty
        
        let filteredCategories: [TrackerCategory] = trackersForDateAndSearch.compactMap { category in
            let filteredTrackers = category.trackers.filter { tracker in
                switch currentFilter {
                case .all, .today:
                    return true
                case .completed:
                    return isTrackerCompleted(tracker.id, on: currentDate)
                case .incomplete:
                    return !isTrackerCompleted(tracker.id, on: currentDate)
                }
            }
            guard !filteredTrackers.isEmpty else { return nil }
            return TrackerCategory(title: category.title, trackers: filteredTrackers)
        }
        
        let pinnedTrackers = filteredCategories
            .flatMap(\.trackers)
            .filter(\.isPinned)
        
        var resultCategories: [TrackerCategory] = []
        if !pinnedTrackers.isEmpty {
            let pinnedTitle = NSLocalizedString("trackers.pinned.title", comment: "Pinned trackers section title")
            resultCategories.append(TrackerCategory(title: pinnedTitle, trackers: pinnedTrackers))
        }
        
        for category in filteredCategories {
            let unpinnedTrackers = category.trackers.filter { !$0.isPinned }
            if !unpinnedTrackers.isEmpty {
                resultCategories.append(TrackerCategory(title: category.title, trackers: unpinnedTrackers))
            }
        }
        
        visibleCategories = resultCategories
        
        let isFilterActive = (currentFilter == .completed || currentFilter == .incomplete)
        let showNothingFoundStub = !searchText.isEmpty || isFilterActive
        
        emptyStateLabel.text = showNothingFoundStub
            ? NSLocalizedString("trackers.empty.search", comment: "Empty state title when search or filter has no results")
            : NSLocalizedString("trackers.empty.default", comment: "Empty state title when there are no trackers")
        emptyStateImageView.image = showNothingFoundStub
            ? UIImage(resource: .emptySearchIcon)
            : UIImage(resource: .emptyTrackersIcon)
        
        let isEmpty = visibleCategories.isEmpty
        collectionView.isHidden = isEmpty
        emptyStateImageView.isHidden = !isEmpty
        emptyStateLabel.isHidden = !isEmpty
        filterButton.isHidden = !hasAnyTrackersForDay
        updateFilterButtonAppearance()
        collectionView.reloadData()
    }
    
    private func isFutureDate(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let startOfSelectedDay = calendar.startOfDay(for: date)
        let startOfToday = calendar.startOfDay(for: Date())
        return startOfSelectedDay > startOfToday
    }
    
    private func isTrackerCompleted(_ trackerId: UUID, on date: Date) -> Bool {
        guard completedTrackerIDs.contains(trackerId) else { return false }
        return completedTrackers.contains { record in
            record.trackerId == trackerId && Calendar.current.isDate(record.date, inSameDayAs: date)
        }
    }
    
    private func completedDaysCount(for trackerId: UUID) -> Int {
        guard completedTrackerIDs.contains(trackerId) else { return 0 }
        return completedTrackers.filter { $0.trackerId == trackerId }.count
    }
    
    // MARK: - Actions
    
    @objc private func addButtonTapped() {
        reportClick(item: "add_track")
        let selectionVC = TrackerTypeSelectionViewController()
        selectionVC.delegate = self
        let navController = UINavigationController(rootViewController: selectionVC)
        present(navController, animated: true)
    }
    
    @objc private func filterButtonTapped() {
        reportClick(item: "filter")
        let filtersVC = FiltersViewController(selectedFilter: currentFilter)
        filtersVC.delegate = self
        let navController = UINavigationController(rootViewController: filtersVC)
        present(navController, animated: true)
    }
    
    @objc private func datePickerValueChanged(_ sender: UIDatePicker) {
        currentDate = sender.date
        reloadVisibleTrackers()
    }
}

// MARK: - FiltersViewControllerDelegate

extension TrackersViewController: FiltersViewControllerDelegate {
    func filtersViewController(_ controller: FiltersViewController, didSelect filter: TrackerFilter) {
        switch filter {
        case .all:
            currentFilter = .all
        case .today:
            let today = Date()
            currentDate = today
            datePicker.setDate(today, animated: true)
            currentFilter = .all
        case .completed:
            currentFilter = .completed
        case .incomplete:
            currentFilter = .incomplete
        }
        reloadVisibleTrackers()
    }
}

// MARK: - UICollectionViewDataSource

extension TrackersViewController: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        visibleCategories.count
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        visibleCategories[section].trackers.count
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: TrackerCollectionViewCell.reuseIdentifier,
            for: indexPath
        ) as? TrackerCollectionViewCell else {
            return UICollectionViewCell()
        }
        
        let tracker = visibleCategories[indexPath.section].trackers[indexPath.row]
        let isCompleted = isTrackerCompleted(tracker.id, on: currentDate)
        let daysCount = completedDaysCount(for: tracker.id)
        let future = isFutureDate(currentDate)
        
        cell.delegate = self
        cell.configure(
            with: tracker,
            isCompleted: isCompleted,
            completedDaysCount: daysCount,
            isFutureDate: future
        )
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader,
              let header = collectionView.dequeueReusableSupplementaryView(
                  ofKind: kind,
                  withReuseIdentifier: TrackerCategoryHeaderView.reuseIdentifier,
                  for: indexPath
              ) as? TrackerCategoryHeaderView else {
            return UICollectionReusableView()
        }

        header.configure(with: visibleCategories[indexPath.section].title)
        return header
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension TrackersViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        referenceSizeForHeaderInSection section: Int
    ) -> CGSize {
        CGSize(width: collectionView.bounds.width, height: 34)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let interitemSpacing: CGFloat = 9
        let availableWidth = collectionView.bounds.width - interitemSpacing
        let cellWidth = floor(availableWidth / 2)
        return CGSize(width: cellWidth, height: 148)
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumInteritemSpacingForSectionAt section: Int
    ) -> CGFloat {
        9
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumLineSpacingForSectionAt section: Int
    ) -> CGFloat {
        16
    }
}

// MARK: - TrackerCollectionViewCellDelegate

extension TrackersViewController: TrackerCollectionViewCellDelegate {
    func didTapCompleteButton(in cell: TrackerCollectionViewCell) {
        guard let indexPath = collectionView.indexPath(for: cell) else { return }
        guard !isFutureDate(currentDate) else { return }
        
        reportClick(item: "track")
        let tracker = visibleCategories[indexPath.section].trackers[indexPath.row]
        let record = TrackerRecord(trackerId: tracker.id, date: currentDate)
        
        do {
            if let existingIndex = completedTrackers.firstIndex(where: {
                $0.trackerId == tracker.id && Calendar.current.isDate($0.date, inSameDayAs: currentDate)
            }) {
                try trackerRecordStore.remove(record)
                completedTrackers.remove(at: existingIndex)
            } else {
                try trackerRecordStore.add(record)
                completedTrackers.append(record)
            }
        } catch {
            assertionFailure("Failed to update tracker record: \(error)")
        }
        
        reloadVisibleTrackers()
    }
}

// MARK: - UISearchResultsUpdating

extension TrackersViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        reloadVisibleTrackers()
    }
}

// MARK: - NewHabitViewControllerDelegate

extension TrackersViewController: NewHabitViewControllerDelegate {
    func newHabitViewController(
        _ controller: NewHabitViewController,
        didCreateTracker tracker: Tracker,
        categoryTitle: String
    ) {
        addTracker(tracker, toCategoryTitle: categoryTitle)
        reloadVisibleTrackers()
    }
}

// MARK: - TrackerTypeSelectionViewControllerDelegate

extension TrackersViewController: TrackerTypeSelectionViewControllerDelegate {
    func trackerTypeSelectionViewController(
        _ controller: TrackerTypeSelectionViewController,
        didSelect type: TrackerCreationType
    ) {
        dismiss(animated: true) { [weak self] in
            guard let self else { return }
            
            switch type {
            case .habit:
                let newHabitVC = NewHabitViewController()
                newHabitVC.delegate = self
                let navController = UINavigationController(rootViewController: newHabitVC)
                self.present(navController, animated: true)
                
            case .irregularEvent:
                let newEventVC = NewIrregularEventViewController(selectedDate: currentDate)
                newEventVC.delegate = self
                let navController = UINavigationController(rootViewController: newEventVC)
                self.present(navController, animated: true)
            }
        }
    }
}

// MARK: - NewIrregularEventViewControllerDelegate

extension TrackersViewController: NewIrregularEventViewControllerDelegate {
    func newIrregularEventViewController(
        _ controller: NewIrregularEventViewController,
        didCreateTracker tracker: Tracker,
        categoryTitle: String
    ) {
        addTracker(tracker, toCategoryTitle: categoryTitle)
        reloadVisibleTrackers()
    }
}

// MARK: - EditTrackerViewControllerDelegate

extension TrackersViewController: EditTrackerViewControllerDelegate {
    func editTrackerViewControllerDidSave(_ controller: EditTrackerViewController) {
        loadPersistedData()
        reloadVisibleTrackers()
    }
}

// MARK: - UIContextMenuInteractionDelegate / Context Menu

extension TrackersViewController {
    func collectionView(
        _ collectionView: UICollectionView,
        contextMenuConfigurationForItemAt indexPath: IndexPath,
        point: CGPoint
    ) -> UIContextMenuConfiguration? {
        let tracker = visibleCategories[indexPath.section].trackers[indexPath.row]

        return UIContextMenuConfiguration(identifier: indexPath as NSCopying, previewProvider: nil) { [weak self] _ in
            guard let self else { return nil }

            let pinTitle = tracker.isPinned
                ? NSLocalizedString("tracker.context.unpin", comment: "Unpin tracker action")
                : NSLocalizedString("tracker.context.pin", comment: "Pin tracker action")

            let pinAction = UIAction(title: pinTitle) { [weak self] _ in
                self?.togglePin(for: tracker)
            }

            let editAction = UIAction(
                title: NSLocalizedString("tracker.context.edit", comment: "Edit tracker action")
            ) { [weak self] _ in
                self?.reportClick(item: "edit")
                self?.editTracker(tracker)
            }

            let deleteAction = UIAction(
                title: NSLocalizedString("tracker.context.delete", comment: "Delete tracker action"),
                attributes: .destructive
            ) { [weak self] _ in
                self?.confirmDeleteTracker(tracker)
            }

            return UIMenu(title: "", children: [pinAction, editAction, deleteAction])
        }
    }

    private func togglePin(for tracker: Tracker) {
        do {
            try trackerStore.togglePin(for: tracker.id)
            loadPersistedData()
            reloadVisibleTrackers()
        } catch {
            assertionFailure("Failed to toggle pin: \(error)")
        }
    }

    private func editTracker(_ tracker: Tracker) {
        let categoryTitle = categories.first(where: { category in
            category.trackers.contains(where: { $0.id == tracker.id })
        })?.title ?? "Мои привычки"

        let daysCount = completedDaysCount(for: tracker.id)
        let editVC = EditTrackerViewController(
            tracker: tracker,
            categoryTitle: categoryTitle,
            completedDaysCount: daysCount
        )
        editVC.delegate = self
        let navController = UINavigationController(rootViewController: editVC)
        present(navController, animated: true)
    }

    private func confirmDeleteTracker(_ tracker: Tracker) {
        let alert = UIAlertController(
            title: nil,
            message: NSLocalizedString(
                "tracker.delete.confirmation",
                comment: "Confirmation message before deleting a tracker"
            ),
            preferredStyle: .actionSheet
        )

        let deleteAction = UIAlertAction(
            title: NSLocalizedString("tracker.context.delete", comment: "Delete tracker action"),
            style: .destructive
        ) { [weak self] _ in
            guard let self else { return }
            self.reportClick(item: "delete")
            do {
                try self.trackerStore.deleteTracker(withId: tracker.id)
                self.loadPersistedData()
                self.reloadVisibleTrackers()
            } catch {
                assertionFailure("Failed to delete tracker: \(error)")
            }
        }

        let cancelAction = UIAlertAction(
            title: NSLocalizedString("tracker_form.cancel", comment: "Cancel action"),
            style: .cancel
        )

        alert.addAction(deleteAction)
        alert.addAction(cancelAction)
        present(alert, animated: true)
    }
}
