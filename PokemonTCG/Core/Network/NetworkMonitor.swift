//
//  NetworkMonitor.swift
//  PokemonTCG
//
//  Created by Muhammad Aditya Fathur Rahman on 23/04/26.
//

import Foundation
import Network

protocol NetworkMonitorProtocol {
    var isConnected: Bool { get }
    var onStatusChange: ((Bool) -> Void)? { get set }
    
    func startMonitoring()
    func stopMonitoring()
}

final class NetworkMonitor: NetworkMonitorProtocol {
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitorQueue")
    
    private(set) var isConnected: Bool = false
    var onStatusChange: ((Bool) -> Void)?
    
    func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self = self else { return }
            
            let isConnected = path.status == .satisfied
            self.isConnected = isConnected
            
            DispatchQueue.main.async {
                self.onStatusChange?(isConnected)
            }
        }
        
        monitor.start(queue: queue)
    }
    
    func stopMonitoring() {
        monitor.cancel()
    }
}
