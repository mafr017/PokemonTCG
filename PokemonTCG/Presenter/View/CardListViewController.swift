//
//  CardListViewController.swift
//  PokemonTCG
//
//  Created by Muhammad Aditya Fathur Rahman on 23/04/26.
//

import UIKit
import SkeletonView

class CardListViewController: UIViewController {
    
    var viewModel = DepedencyInjectionContainer.shared.pokemonListViewModel()
    
    private var networkMonitor: NetworkMonitorProtocol!
    
    private var isLoadingMore: Bool = false
    private var searchByEvolves: Bool = false
    private var searchDebounceTimer: Timer?
    
    // header view
    private let headerView : UIView = {
        let vw = UIView()
        vw.translatesAutoresizingMaskIntoConstraints = false
        return vw
    }()
    
    // search bar
    private let searchBar: UISearchBar = {
        let sb = UISearchBar()
        sb.placeholder = "Search Name"
        sb.searchBarStyle = .minimal
        sb.translatesAutoresizingMaskIntoConstraints = false
        return sb
    }()
    
    // filter stack horizontal view
    private let filterStackView: UIStackView = {
        let sv = UIStackView()
        sv.axis = .horizontal
        sv.spacing = 16
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    // button filter types
    private let typesBtn: UIButton = {
        var config = UIButton.Configuration.prominentGlass()
        
        config.attributedTitle = AttributedString(
            "Types ▾",
            attributes: AttributeContainer([
                .font: UIFont.systemFont(ofSize: 12, weight: .semibold)
            ])
        )
        
        config.cornerStyle = .capsule
        config.baseBackgroundColor = .systemYellow
        config.baseForegroundColor = .black
        
        return UIButton(configuration: config)
    }()
    
    // button change search by "name" or "evolves from"
    private let searchByBtn: UIButton = {
        var config = UIButton.Configuration.prominentGlass()
        
        config.attributedTitle = AttributedString(
            "By Evolves From",
            attributes: AttributeContainer([
                .font: UIFont.systemFont(ofSize: 12, weight: .semibold)
            ])
        )
        
        config.baseBackgroundColor = .systemBlue
        config.baseForegroundColor = .white
        config.cornerStyle = .capsule
        
        return UIButton(configuration: config)
    }()
    
    // collection view
    private lazy var collectionView: UICollectionView = {
        let cv = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
        cv.delegate = self
        cv.dataSource = self
        cv.isSkeletonable = true
        cv.register(CardViewCell.self, forCellWithReuseIdentifier: "CardViewCell")
        cv.register(LoadingFooterView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter,
            withReuseIdentifier: "LoadingFooterView")
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()
    
    // not found view
    private let emptyLabel: UILabel = {
        let lbl = UILabel()
        lbl.text = "Card Not found"
        lbl.font = .systemFont(ofSize: 15, weight: .medium)
        lbl.textColor = .secondaryLabel
        lbl.textAlignment = .center
        lbl.isHidden = true
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()
    
    private var popupView: PopupView?
    var isPopupShow: Bool = false
    
    
    init(networkMonitor: NetworkMonitorProtocol) {
        self.networkMonitor = networkMonitor
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        self.networkMonitor = nil
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        setupConstraints()
        bindViewModel()
        viewModel.initialLoad()
        setupNetworkMonitoring()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        navigationController?.navigationBar.prefersLargeTitles = false
        
        searchBar.delegate = self
        
        filterStackView.addArrangedSubview(typesBtn)
        filterStackView.addArrangedSubview(searchByBtn)
        
        headerView.addSubview(searchBar)
        headerView.addSubview(filterStackView)
        
        view.addSubview(headerView)
        view.addSubview(collectionView)
        view.addSubview(emptyLabel)
        
        searchByBtn.addTarget(self, action: #selector(didTapSearchBy), for: .touchUpInside)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            
            headerView.topAnchor.constraint(equalTo: view.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            
            searchBar.topAnchor.constraint(equalTo: headerView.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: headerView.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: headerView.trailingAnchor),
            
            filterStackView.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 10),
            filterStackView.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 10),
            filterStackView.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -10),
            filterStackView.heightAnchor.constraint(equalToConstant: 35),
            
            headerView.bottomAnchor.constraint(equalTo: filterStackView.bottomAnchor, constant: 10),
            
            collectionView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 10),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 10),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -10),
            
            emptyLabel.centerXAnchor.constraint(equalTo: collectionView.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: collectionView.centerYAnchor)
        ])
        
    }
    
    private func makeLayout() -> UICollectionViewFlowLayout {
        let layout = UICollectionViewFlowLayout()
        let spacing: CGFloat = 10
        let totalWidth = UIScreen.main.bounds.width
        let itemWidth = (totalWidth - spacing * 3) / 2
        
        layout.itemSize = CGSize(width: itemWidth, height: itemWidth + 44)
        layout.minimumInteritemSpacing = spacing
        layout.minimumLineSpacing = spacing
        layout.footerReferenceSize = CGSize(width: totalWidth, height: 50)
        return layout
    }
    
    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            guard let self else { return }
            switch state {
            case .idle:
                break

            case .loading:
                self.emptyLabel.isHidden = true

                if self.viewModel.cards.isEmpty {
                    self.collectionView.showAnimatedGradientSkeleton(
                        usingGradient: .init(baseColor: .systemGray5),
                        transition: .crossDissolve(0.3)
                    )
                }

            case .loaded:
                self.collectionView.hideSkeleton(reloadDataAfter: false)
                self.collectionView.reloadData()
                self.emptyLabel.isHidden = true

            case .empty:
                self.collectionView.hideSkeleton(reloadDataAfter: false)
                self.collectionView.reloadData()
                self.emptyLabel.isHidden = false
                
            case .noInternet:
                self.collectionView.hideSkeleton(reloadDataAfter: false)
                self.collectionView.reloadData()
                self.emptyLabel.isHidden = false
                
                if !isPopupShow {
                    let popup = PopupView(type: .noInternet)
                    isPopupShow = true
                    popup.onClose = {
                        print("Popup closed")
                        self.isPopupShow = false
                        self.viewModel.loadMore()
                    }
                    popup.show(in: view)
                    self.popupView = popup
                }
                

            case .error(let error):
                self.collectionView.hideSkeleton(reloadDataAfter: false)
                
                if !isPopupShow {
                    isPopupShow = true
                    
                    let popup = PopupView(
                        type: error.contains("No internet connection") ?
                        .noInternet : .error(error)
                    )
                    popup.onClose = {
                        print("Popup closed")
                        self.isPopupShow = false
                    }
                    popup.show(in: view)
                    self.popupView = popup
                }
            }
        }

        viewModel.onLoadMoreCompleted = { [weak self] in
            guard let self else { return }
            self.isLoadingMore = false
            self.collectionView.reloadData()
        }

        viewModel.onFiltersLoaded = { [weak self] in
            guard let self else { return }
            self.setupFilterMenus()
        }
    }
    
    private func setupFilterMenus() {
        
        var attrActions: [UIAction] = [
            UIAction(title: "All Types") { [weak self] _ in
                guard let self else { return }
                self.viewModel.applyFilter(type: nil)
                self.updateButtonTitle(self.typesBtn, title: "Types ▾",)
            }
        ]

        attrActions += viewModel.types.map { attr in
            UIAction(title: attr) { [weak self] _ in
                guard let self else { return }
                self.viewModel.applyFilter(type: attr)
                self.updateButtonTitle(self.typesBtn, title: "\(attr) ▾")
            }
        }

        typesBtn.menu = UIMenu(title: "Filter Types", children: attrActions)
        typesBtn.showsMenuAsPrimaryAction = true
        typesBtn.isEnabled = true
    }
    
    private func updateButtonTitle(_ button: UIButton, title: String) {
        var config = button.configuration
        config?.title = title
        button.configuration = config
    }
    
    private func setupNetworkMonitoring() {
        networkMonitor.onStatusChange = { [weak self] isConnected in
            guard let self = self else { return }
            
            if isConnected {
                print("✅ Connected")
                self.viewModel.loadMore()
            } else {
                print("❌ No Internet")
                
                if !isPopupShow {
                    let popup = PopupView(type: .noInternet)
                    isPopupShow = true
                    popup.onClose = {
                        print("Popup closed")
                        self.isPopupShow = false
                    }
                    popup.show(in: view)
                    self.popupView = popup
                }
            }
        }
    }
    
    @objc private func didTapSearchBy() {
        updateSearchUI()
    }
    
    private func updateSearchUI() {
        var config = searchByBtn.configuration

        if searchByEvolves {
            searchBar.placeholder = "Search Name"
            config?.attributedTitle = AttributedString(
                "By Evolves From",
                attributes: AttributeContainer([
                    .font: UIFont.systemFont(ofSize: 12, weight: .semibold)
                ])
            )
        } else {
            searchBar.placeholder = "Search Evolves From"
            
            config?.attributedTitle = AttributedString(
                "By Name",
                attributes: AttributeContainer([
                    .font: UIFont.systemFont(ofSize: 12, weight: .semibold)
                ])
            )
        }
        
        searchBar.text = ""

        searchByBtn.configuration = config
        searchByEvolves.toggle()
    }
    
}

extension CardListViewController : UISearchBarDelegate {
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        searchDebounceTimer?.invalidate()
        searchDebounceTimer = Timer.scheduledTimer(
            withTimeInterval: 0.5,
            repeats: false
        ) { [weak self] _ in
            guard let self = self else { return }
            self.viewModel.applySearch(searchText, isByName: self.searchByEvolves)
        }
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }

    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = ""
        searchBar.resignFirstResponder()
        viewModel.applySearch(nil, isByName: true)
    }

    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        searchBar.setShowsCancelButton(true, animated: true)
    }

    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        if searchBar.text?.isEmpty == true {
            searchBar.setShowsCancelButton(false, animated: true)
        }
    }
}

extension CardListViewController : UICollectionViewDataSource, UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return viewModel.cards.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "CardViewCell",
            for: indexPath
        ) as? CardViewCell else {
            return UICollectionViewCell()
        }
        
        if viewModel.cards.count > 0 {
            cell.configure(with: viewModel.cards[indexPath.item].images.small)
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        
        guard kind == UICollectionView.elementKindSectionFooter else {
            return UICollectionReusableView()
        }
        
        let footer = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: "LoadingFooterView",
            for: indexPath
        ) as! LoadingFooterView

        isLoadingMore ? footer.startAnimating() : footer.stopAnimating()
        
        return footer
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY       = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let frameHeight   = scrollView.frame.height

        guard contentHeight > 0,
              offsetY > contentHeight - frameHeight * 1.2,
              !isLoadingMore
        else { return }

        isLoadingMore = true
        viewModel.loadMore()
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        
        let digimon = viewModel.cards[indexPath.item]
        let detailVC = CardDetailViewController()
        detailVC.viewModel = DepedencyInjectionContainer.shared.pokemonDetailViewModel(id: digimon.id)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

extension CardListViewController: SkeletonCollectionViewDataSource {

    func collectionSkeletonView(
        _ skeletonView: UICollectionView,
        cellIdentifierForItemAt indexPath: IndexPath
    ) -> ReusableCellIdentifier {
        "CardViewCell"
    }

    func collectionSkeletonView(
        _ skeletonView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int { 8 }
}


#Preview {
    CardListViewController(networkMonitor: DepedencyInjectionContainer.shared.networkMonitor)
}
