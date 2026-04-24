//
//  PopupView.swift
//  PokemonTCG
//
//  Created by Muhammad Aditya Fathur Rahman on 24/04/26.
//

import Foundation
import UIKit


enum PopupType {
    case noInternet
    case error(String)

    var icon: String {
        switch self {
        case .noInternet: return "📡"
        case .error: return "❌"
        }
    }

    var message: String {
        switch self {
        case .noInternet:
            return "No Internet Connection"
        case .error(let msg):
            return msg
        }
    }

    var showButton: Bool {
        switch self {
        case .noInternet: return false
        case .error: return true
        }
    }
}

final class PopupView: UIView {

    // MARK: - UI
    private let containerView = UIView()
    private let iconLabel = UILabel()
    private let messageLabel = UILabel()
    private let closeButton = UIButton(type: .system)

    // MARK: - Callback
    var onClose: (() -> Void)?

    // MARK: - Init
    init(type: PopupType) {
        super.init(frame: .zero)
        setupView()
        configure(type: type)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup
    private func setupView() {
        backgroundColor = UIColor.black.withAlphaComponent(0.4)
        translatesAutoresizingMaskIntoConstraints = false

        // Container
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 16
        containerView.translatesAutoresizingMaskIntoConstraints = false

        // Icon
        iconLabel.font = .systemFont(ofSize: 40)
        iconLabel.textAlignment = .center
        iconLabel.translatesAutoresizingMaskIntoConstraints = false

        // Message
        messageLabel.font = .systemFont(ofSize: 16)
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.translatesAutoresizingMaskIntoConstraints = false

        // Button
        closeButton.setTitle("Close", for: .normal)
        closeButton.titleLabel?.font = .boldSystemFont(ofSize: 16)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(self, action: #selector(handleClose), for: .touchUpInside)

        addSubview(containerView)
        containerView.addSubview(iconLabel)
        containerView.addSubview(messageLabel)
        containerView.addSubview(closeButton)

        NSLayoutConstraint.activate([
            // Fullscreen
            topAnchor.constraint(equalTo: topAnchor),
            bottomAnchor.constraint(equalTo: bottomAnchor),
            leadingAnchor.constraint(equalTo: leadingAnchor),
            trailingAnchor.constraint(equalTo: trailingAnchor),

            // Container
            containerView.centerYAnchor.constraint(equalTo: centerYAnchor),
            containerView.centerXAnchor.constraint(equalTo: centerXAnchor),
            containerView.widthAnchor.constraint(equalToConstant: 260),

            // Icon
            iconLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 20),
            iconLabel.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),

            // Message
            messageLabel.topAnchor.constraint(equalTo: iconLabel.bottomAnchor, constant: 12),
            messageLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            messageLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),

            // Button
            closeButton.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 16),
            closeButton.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            closeButton.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16)
        ])
    }

    private func configure(type: PopupType) {
        iconLabel.text = type.icon
        messageLabel.text = type.message
    }

    // MARK: - Actions
    @objc private func handleClose() {
        dismiss()
        onClose?()
    }

    // MARK: - Public API
    func show(in parent: UIView) {
        parent.addSubview(self)

        NSLayoutConstraint.activate([
            topAnchor.constraint(equalTo: parent.topAnchor),
            bottomAnchor.constraint(equalTo: parent.bottomAnchor),
            leadingAnchor.constraint(equalTo: parent.leadingAnchor),
            trailingAnchor.constraint(equalTo: parent.trailingAnchor)
        ])

        alpha = 0
        UIView.animate(withDuration: 0.25) {
            self.alpha = 1
        }
    }

    func dismiss() {
        UIView.animate(withDuration: 0.25, animations: {
            self.alpha = 0
        }) { _ in
            self.removeFromSuperview()
        }
    }
}
