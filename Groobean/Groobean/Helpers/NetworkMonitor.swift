//
//  NetworkMonitor.swift
//  Groobean
//
//  Created by 최명수 on 2025/11/6.
//

import Network
import Combine
import SwiftUI

// MARK: - NetworkMonitor
// 네트워크 연결 상태를 관찰하기 위한 모니터
@Observable
final class NetworkMonitor {
    // 싱글톤 객체 생성
    static let shared = NetworkMonitor()
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    
    // 네트워크 연결 상태를 저장하는 변수
    var isConnected: Bool = true
    
    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.isConnected = path.status == .satisfied
            }
        }
        monitor.start(queue: queue)
    }
}
