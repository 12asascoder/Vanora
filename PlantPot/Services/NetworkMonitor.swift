import Foundation
import os
import Network

@Observable
final class NetworkMonitor {
    static let shared = NetworkMonitor()

    private(set) var isOnline = true

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "plantpot.network.monitor")
    private var debounceTask: Task<Void, Never>?
    private var didStart = false

    private init() {
        start()
    }

    func start() {
        if didStart {
            return
        }
        didStart = true
        monitor.pathUpdateHandler = { [weak self] path in
            let online = path.status == .satisfied
            Task { @MainActor in
                self?.schedule(online)
            }
        }
        monitor.start(queue: queue)
        PlantPotLog.network.info("NetworkMonitor started")
    }

    private func schedule(_ online: Bool) {
        debounceTask?.cancel()
        debounceTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(PlantPotConfig.networkDebounceSeconds))
            guard Task.isCancelled == false else {
                return
            }
            if self.isOnline != online {
                PlantPotLog.network.info("path status satisfied=\(online)")
                self.isOnline = online
            }
        }
    }
}
