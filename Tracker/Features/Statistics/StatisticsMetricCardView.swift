//
//  StatisticsMetricCardView.swift
//  Tracker
//
//  Created by Aleksandr on 07.12.2026.
//

import UIKit

// MARK: - StatisticsMetricCardView

final class StatisticsMetricCardView: UIView {

    // MARK: - Constants

    private enum Constants {
        static let cornerRadius: CGFloat = 16
        static let borderWidth: CGFloat = 1
        static let cardHeight: CGFloat = 90
        static let horizontalInset: CGFloat = 16
        static let topValueSpacing: CGFloat = 12
        static let valueToTitleSpacing: CGFloat = 7
        static let valueFontSize: CGFloat = 34
        static let titleFontSize: CGFloat = 12
    }

    // MARK: - UI Elements

    private let valueLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: Constants.valueFontSize, weight: .bold)
        label.textColor = UIColor(resource: .ypBlack)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: Constants.titleFontSize, weight: .medium)
        label.textColor = UIColor(resource: .ypBlack)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [
            UIColor(red: 253 / 255, green: 76 / 255, blue: 73 / 255, alpha: 1).cgColor,
            UIColor(red: 70 / 255, green: 230 / 255, blue: 157 / 255, alpha: 1).cgColor,
            UIColor(red: 0 / 255, green: 123 / 255, blue: 250 / 255, alpha: 1).cgColor
        ]
        layer.startPoint = CGPoint(x: 0, y: 0.5)
        layer.endPoint = CGPoint(x: 1, y: 0.5)
        return layer
    }()

    private let borderShapeLayer: CAShapeLayer = {
        let layer = CAShapeLayer()
        layer.fillColor = UIColor.clear.cgColor
        layer.strokeColor = UIColor.black.cgColor
        return layer
    }()

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
        setupConstraints()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Lifecycle

    override func layoutSubviews() {
        super.layoutSubviews()
        updateGradientBorder()
    }

    // MARK: - Public Methods

    func configure(value: Int, title: String) {
        valueLabel.text = "\(value)"
        titleLabel.text = title
    }

    // MARK: - Private Methods

    private func setupView() {
        backgroundColor = UIColor(resource: .ypWhite)
        layer.cornerRadius = Constants.cornerRadius
        clipsToBounds = true

        gradientLayer.mask = borderShapeLayer
        layer.addSublayer(gradientLayer)

        addSubview(valueLabel)
        addSubview(titleLabel)
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: Constants.cardHeight),

            valueLabel.topAnchor.constraint(equalTo: topAnchor, constant: Constants.topValueSpacing),
            valueLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Constants.horizontalInset),
            valueLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Constants.horizontalInset),

            titleLabel.topAnchor.constraint(equalTo: valueLabel.bottomAnchor, constant: Constants.valueToTitleSpacing),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Constants.horizontalInset),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Constants.horizontalInset)
        ])
    }

    private func updateGradientBorder() {
        gradientLayer.frame = bounds
        let inset = Constants.borderWidth / 2
        let rect = bounds.insetBy(dx: inset, dy: inset)
        borderShapeLayer.lineWidth = Constants.borderWidth
        borderShapeLayer.path = UIBezierPath(
            roundedRect: rect,
            cornerRadius: Constants.cornerRadius
        ).cgPath
    }
}
