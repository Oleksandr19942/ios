//
//  MockNetworkMonitor.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 29.01.2026.
//

import Foundation
@testable import _ndOpinion

final class MockNetworkMonitor {
    var isConnected: Bool = true
    
    init(isConnected: Bool = true) {
        self.isConnected = isConnected
    }
    
    func simulateConnectionLost() {
        isConnected = false
    }
    
    func simulateConnectionRestored() {
        isConnected = true
    }
}
