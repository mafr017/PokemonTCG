//
//  CardDetailViewController.swift
//  PokemonTCG
//
//  Created by Muhammad Aditya Fathur Rahman on 24/04/26.
//

import UIKit
import Kingfisher
import SkeletonView

class CardDetailViewController: UIViewController {
    
    var viewModel: CardDetailViewModel!

    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.showsVerticalScrollIndicator = false
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()

    private let contentStack: UIStackView = {
        let sv = UIStackView()
        sv.axis = .vertical
        sv.spacing = 16
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()

    private let digimonImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.clipsToBounds = true
        iv.backgroundColor = .secondarySystemBackground
        iv.layer.cornerRadius = 20
        iv.isSkeletonable = true
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let loadingView: UIActivityIndicatorView = {
        let v = UIActivityIndicatorView(style: .large)
        v.hidesWhenStopped = true
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        navigationItem.largeTitleDisplayMode = .never

        setupLoadingAndError()
        bindViewModel()
        viewModel.fetchDetail()
    }

    private func setupLoadingAndError() {
        view.addSubview(loadingView)

        NSLayoutConstraint.activate([
            loadingView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }

    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            guard let self else { return }
            switch state {
            case .loading:
                self.loadingView.startAnimating()

            case .loaded:
                self.loadingView.stopAnimating()
                self.title = viewModel.card?.name
                self.buildUI(with: viewModel.card ?? nil)

            case .error(_):
                self.loadingView.stopAnimating()
            case .idle:
                self.loadingView.stopAnimating()
            case .empty:
                self.loadingView.stopAnimating()
            case .noInternet:
                self.loadingView.stopAnimating()
            }
        }
    }

    private func buildUI(with detail: PokemonCard?) {
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 16),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -32),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32)
        ])

        contentStack.addArrangedSubview(digimonImageView)
        digimonImageView.heightAnchor.constraint(equalToConstant: 350).isActive = true
        digimonImageView.kf.setImage(with: URL(string: (detail?.images.small)!))

        let typesSection = makeSectionCard(title: "Types") {
            let tags = (detail?.types) ?? []
            return self.makeTagCloud(items: tags)
        }
        contentStack.addArrangedSubview(typesSection)

        if detail?.hp != nil {
            let rhpSection = makeSectionCard(title: "HP") {
                let lbl = UILabel()
                lbl.text = detail?.hp
                lbl.font = .systemFont(ofSize: 12)
                lbl.textColor = .secondaryLabel
                lbl.numberOfLines = 0
                return lbl
            }
            contentStack.addArrangedSubview(rhpSection)
        }

        if detail?.rarity != nil {
            let raritySection = makeSectionCard(title: "Rarity") {
                let lbl = UILabel()
                lbl.text = detail?.rarity
                lbl.font = .systemFont(ofSize: 12)
                lbl.textColor = .secondaryLabel
                lbl.numberOfLines = 0
                return lbl
            }
            contentStack.addArrangedSubview(raritySection)
        }

        if detail?.evolvesFrom != nil {
            let evolvesFromSection = makeSectionCard(title: "Evolves From") {
                let lbl = UILabel()
                lbl.text = detail?.evolvesFrom
                lbl.font = .systemFont(ofSize: 12)
                lbl.textColor = .secondaryLabel
                lbl.numberOfLines = 0
                return lbl
            }
            contentStack.addArrangedSubview(evolvesFromSection)
        }

        if detail?.evolvesTo != nil {
            let evolvesToSection = makeSectionCard(title: "Evolves To") {
                let tags = (detail?.evolvesTo) ?? []
                return self.makeTagCloud(items: tags)
            }
            contentStack.addArrangedSubview(evolvesToSection)
        }
    }


    private func makeSectionCard(title: String, content: () -> UIView) -> UIView {
        let container = UIView()
        container.backgroundColor = .secondarySystemBackground
        container.layer.cornerRadius = 14
        container.clipsToBounds = true

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 20, weight: .bold)
        titleLabel.textColor = .label
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let contentView = content()
        contentView.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(titleLabel)
        container.addSubview(contentView)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 14),
            titleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),

            contentView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 10),
            contentView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            contentView.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            contentView.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -14)
        ])

        return container
    }

    private func makeTagCloud(items: [String], color: UIColor = .systemBlue) -> UIView {
        let outer = UIStackView()
        outer.axis = .vertical
        outer.spacing = 8

        var currentRow = UIStackView()
        currentRow.axis = .horizontal
        currentRow.spacing = 8

        var rowCount = 0
        items.forEach { item in
            if rowCount == 3 {
                currentRow.addArrangedSubview(UIView())
                outer.addArrangedSubview(currentRow)
                currentRow = UIStackView()
                currentRow.axis = .horizontal
                currentRow.spacing = 8
                rowCount = 0
            }
            currentRow.addArrangedSubview(makeTag(item, color: color))
            rowCount += 1
        }
        if rowCount > 0 {
            currentRow.addArrangedSubview(UIView())
            outer.addArrangedSubview(currentRow)
        }

        return outer
    }
    
    private func makeTag(_ text: String, color: UIColor = .systemBlue) -> UIView {
        let container = UIView()
        container.backgroundColor = color.withAlphaComponent(0.12)
        container.layer.cornerRadius = 8

        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = color
        label.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(label)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: container.topAnchor, constant: 5),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -5),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 10),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -10)
        ])
        return container
    }
}
