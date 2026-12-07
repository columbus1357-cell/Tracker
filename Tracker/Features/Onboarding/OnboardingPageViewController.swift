//
//  OnboardingPageViewController.swift
//  Tracker
//
//  Created by Aleksandr on 27.11.2026.
//

import UIKit

// MARK: - Constants

private enum Constants {
    static let titleFontSize: CGFloat = 32
    static let buttonFontSize: CGFloat = 16
    static let buttonCornerRadius: CGFloat = 16
    static let buttonHeight: CGFloat = 60
    static let buttonHorizontalInset: CGFloat = 20
    static let buttonBottomInset: CGFloat = 50
    static let titleHorizontalInset: CGFloat = 16
    static let titleBottomSpacing: CGFloat = 160
}

final class OnboardingPageViewController: UIViewController {

    // MARK: - Private Properties

    private let onButtonTap: (() -> Void)?

    // MARK: - UI Components

    private lazy var backgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: Constants.titleFontSize, weight: .bold)
        label.textColor = .black
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var actionButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Вот это технологии!", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: Constants.buttonFontSize, weight: .medium)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = UIColor(red: 0.10, green: 0.11, blue: 0.13, alpha: 1.0)
        button.layer.cornerRadius = Constants.buttonCornerRadius
        button.clipsToBounds = true
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(didTapActionButton), for: .touchUpInside)
        return button
    }()

    // MARK: - Initialization

    init(image: UIImage?, title: String, onButtonTap: (() -> Void)?) {
        self.onButtonTap = onButtonTap
        super.init(nibName: nil, bundle: nil)
        backgroundImageView.image = image
        titleLabel.text = title
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        addSubviews()
        setupConstraints()
    }

    // MARK: - Private Methods

    private func addSubviews() {
        view.addSubview(backgroundImageView)
        view.addSubview(titleLabel)
        view.addSubview(actionButton)
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            actionButton.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: Constants.buttonHorizontalInset
            ),
            actionButton.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -Constants.buttonHorizontalInset
            ),
            actionButton.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor,
                constant: -Constants.buttonBottomInset
            ),
            actionButton.heightAnchor.constraint(equalToConstant: Constants.buttonHeight),

            titleLabel.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: Constants.titleHorizontalInset
            ),
            titleLabel.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -Constants.titleHorizontalInset
            ),
            titleLabel.bottomAnchor.constraint(
                equalTo: actionButton.topAnchor,
                constant: -Constants.titleBottomSpacing
            )
        ])
    }

    // MARK: - Actions

    @objc private func didTapActionButton() {
        onButtonTap?()
    }
}
