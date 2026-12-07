//
//  EditTrackerViewController.swift
//  Tracker
//
//  Created by Aleksandr on 07.12.2026.
//

import UIKit

// MARK: - EditTrackerViewControllerDelegate

protocol EditTrackerViewControllerDelegate: AnyObject {
    func editTrackerViewControllerDidSave(_ controller: EditTrackerViewController)
}

// MARK: - EditTrackerViewController

final class EditTrackerViewController: BaseTrackerFormViewController {

    // MARK: - Properties

    weak var delegate: EditTrackerViewControllerDelegate?

    private let tracker: Tracker
    private let trackerStore: TrackerStore
    private var selectedDays: [Weekday]

    // MARK: - UI Elements

    private lazy var optionsStackView: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [categoryButton, separatorView, scheduleButton])
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 0
        stackView.backgroundColor = UIColor(resource: .ypBackground)
        stackView.layer.cornerRadius = 16
        stackView.clipsToBounds = true
        return stackView
    }()

    private lazy var separatorView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor(resource: .ypGray)
        return view
    }()

    private lazy var scheduleButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.contentHorizontalAlignment = .left
        button.addTarget(self, action: #selector(scheduleButtonTapped), for: .touchUpInside)
        configureOptionButton(
            button,
            title: NSLocalizedString("schedule.title", comment: "Schedule option title"),
            subtitle: nil
        )
        return button
    }()

    // MARK: - Initialization

    init(
        tracker: Tracker,
        categoryTitle: String,
        completedDaysCount: Int,
        trackerStore: TrackerStore = TrackerStore()
    ) {
        self.tracker = tracker
        self.selectedDays = tracker.schedule
        self.trackerStore = trackerStore
        super.init(nibName: nil, bundle: nil)
        self.editingTracker = tracker
        self.selectedCategory = categoryTitle
        self.completedDaysCount = completedDaysCount
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = NSLocalizedString("edit_tracker.title", comment: "Edit tracker screen title")
        updateScheduleVisibilityAndSubtitle()
        updateCreateButtonState()
    }

    // MARK: - Overrides

    override func setupAdditionalViews() {
        if tracker.schedule.isEmpty {
            categoryButton.backgroundColor = UIColor(resource: .ypBackground)
            contentView.addSubview(categoryButton)

            NSLayoutConstraint.activate([
                categoryButton.topAnchor.constraint(equalTo: titleTextField.bottomAnchor, constant: 24),
                categoryButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
                categoryButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
                categoryButton.heightAnchor.constraint(equalToConstant: 75)
            ])
        } else {
            contentView.addSubview(optionsStackView)

            NSLayoutConstraint.activate([
                optionsStackView.topAnchor.constraint(equalTo: titleTextField.bottomAnchor, constant: 24),
                optionsStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
                optionsStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

                categoryButton.heightAnchor.constraint(equalToConstant: 75),
                separatorView.heightAnchor.constraint(equalToConstant: 0.5),
                scheduleButton.heightAnchor.constraint(equalToConstant: 75)
            ])
        }
    }

    override func topAnchorForEmojiSection() -> NSLayoutYAxisAnchor {
        tracker.schedule.isEmpty ? categoryButton.bottomAnchor : optionsStackView.bottomAnchor
    }

    override func isFormValid() -> Bool {
        guard super.isFormValid() else { return false }
        if tracker.schedule.isEmpty {
            return true
        }
        return !selectedDays.isEmpty
    }

    override func didTapCreateButton() {
        guard let rawTitle = trimmedTitle(), isFormValid() else { return }

        let updatedTracker = Tracker(
            id: tracker.id,
            title: rawTitle,
            color: selectedColor ?? tracker.color,
            emoji: selectedEmoji ?? tracker.emoji,
            schedule: tracker.schedule.isEmpty ? [] : selectedDays,
            createdDate: tracker.createdDate,
            isPinned: tracker.isPinned
        )

        let categoryTitle = selectedCategory ?? "Мои привычки"

        do {
            try trackerStore.update(updatedTracker, inCategoryTitle: categoryTitle)
            delegate?.editTrackerViewControllerDidSave(self)
            dismiss(animated: true)
        } catch {
            assertionFailure("Failed to update tracker: \(error)")
        }
    }

    // MARK: - Private Methods

    private func updateScheduleVisibilityAndSubtitle() {
        scheduleButton.isHidden = tracker.schedule.isEmpty
        separatorView.isHidden = tracker.schedule.isEmpty

        guard !tracker.schedule.isEmpty else { return }

        let subtitle: String?
        if selectedDays.count == Weekday.allCases.count {
            subtitle = NSLocalizedString("schedule.every_day", comment: "Every day schedule subtitle")
        } else if selectedDays.isEmpty {
            subtitle = nil
        } else {
            subtitle = selectedDays.map(\.shortTitle).joined(separator: ", ")
        }

        configureOptionButton(
            scheduleButton,
            title: NSLocalizedString("schedule.title", comment: "Schedule option title"),
            subtitle: subtitle
        )
    }

    // MARK: - Actions

    @objc private func scheduleButtonTapped() {
        let scheduleVC = ScheduleViewController(selectedDays: selectedDays)
        scheduleVC.delegate = self
        let navController = UINavigationController(rootViewController: scheduleVC)
        present(navController, animated: true)
    }
}

// MARK: - ScheduleViewControllerDelegate

extension EditTrackerViewController: ScheduleViewControllerDelegate {
    func scheduleViewController(_ controller: ScheduleViewController, didSelectDays days: [Weekday]) {
        selectedDays = days
        updateScheduleVisibilityAndSubtitle()
        updateCreateButtonState()
    }
}
