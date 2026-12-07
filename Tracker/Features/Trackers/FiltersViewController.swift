//
//  FiltersViewController.swift
//  Tracker
//
//  Created by Aleksandr on 07.12.2026.
//

import UIKit

// MARK: - TrackerFilter

enum TrackerFilter: Int, CaseIterable {
    case all
    case today
    case completed
    case incomplete

    var title: String {
        switch self {
        case .all:
            return NSLocalizedString("filters.all", comment: "All trackers filter option")
        case .today:
            return NSLocalizedString("filters.today", comment: "Today trackers filter option")
        case .completed:
            return NSLocalizedString("filters.completed", comment: "Completed trackers filter option")
        case .incomplete:
            return NSLocalizedString("filters.incomplete", comment: "Incomplete trackers filter option")
        }
    }

    var showsCheckmark: Bool {
        switch self {
        case .completed, .incomplete:
            return true
        case .all, .today:
            return false
        }
    }
}

// MARK: - FiltersViewControllerDelegate

protocol FiltersViewControllerDelegate: AnyObject {
    func filtersViewController(_ controller: FiltersViewController, didSelect filter: TrackerFilter)
}

// MARK: - FiltersViewController

final class FiltersViewController: UIViewController {

    // MARK: - Properties

    weak var delegate: FiltersViewControllerDelegate?

    private var selectedFilter: TrackerFilter

    // MARK: - UI Elements

    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = UIColor(resource: .ypWhite)
        tableView.separatorColor = UIColor(resource: .ypGray)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "FilterCell")
        tableView.dataSource = self
        tableView.delegate = self
        return tableView
    }()

    // MARK: - Initialization

    init(selectedFilter: TrackerFilter) {
        self.selectedFilter = selectedFilter
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(resource: .ypWhite)
        title = NSLocalizedString("filters.title", comment: "Filters screen title")
        setupViews()
    }

    // MARK: - Private Methods

    private func setupViews() {
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
}

// MARK: - UITableViewDataSource

extension FiltersViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        TrackerFilter.allCases.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "FilterCell", for: indexPath)
        let filter = TrackerFilter.allCases[indexPath.row]

        var content = cell.defaultContentConfiguration()
        content.text = filter.title
        content.textProperties.font = .systemFont(ofSize: 17, weight: .regular)
        content.textProperties.color = UIColor(resource: .ypBlack)
        cell.contentConfiguration = content

        cell.backgroundColor = UIColor(resource: .ypBackground)
        cell.selectionStyle = .none

        if filter == selectedFilter && filter.showsCheckmark {
            let checkmark = UIImageView(image: UIImage(systemName: "checkmark"))
            checkmark.tintColor = .systemBlue
            cell.accessoryView = checkmark
        } else {
            cell.accessoryView = nil
        }

        return cell
    }
}

// MARK: - UITableViewDelegate

extension FiltersViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        75
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let filter = TrackerFilter.allCases[indexPath.row]
        selectedFilter = filter
        tableView.reloadData()
        delegate?.filtersViewController(self, didSelect: filter)
        dismiss(animated: true)
    }
}
