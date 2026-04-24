//
//  ViewController.swift
//  PokemonTCG
//
//  Created by Muhammad Aditya Fathur Rahman on 23/04/26.
//

import UIKit

class ViewController: UIViewController {
    
    private var networkMonitor: NetworkMonitorProtocol!
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Hello UIKit"
        label.font = .systemFont(ofSize: 24, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let viewContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .blue
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    
    init(networkMonitor: NetworkMonitorProtocol) {
        self.networkMonitor = networkMonitor
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        self.networkMonitor = nil // This path should not be used
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        // Do any additional setup after loading the view.
        setupNetworkMonitoring()
    }
    
    private func setupUI() {
        view.backgroundColor = .red
        view.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func setupNetworkMonitoring() {
        networkMonitor.onStatusChange = { [weak self] isConnected in
            guard let self = self else { return }
            
            if isConnected {
                print("✅ Connected")
                titleLabel.text = "Connected"
            } else {
                print("❌ No Internet")
                titleLabel.text = "No Internet"
            }
        }
    }

}

