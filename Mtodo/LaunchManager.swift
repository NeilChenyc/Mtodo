import Foundation
import SwiftUI
import Combine
import ServiceManagement

class LaunchManager: ObservableObject {
    @Published var isLaunchAtLoginEnabled: Bool {
        didSet {
            updateLaunchState()
        }
    }
    
    init() {
        self.isLaunchAtLoginEnabled = SMAppService.mainApp.status == .enabled
    }
    
    private func updateLaunchState() {
        do {
            if isLaunchAtLoginEnabled {
                if SMAppService.mainApp.status != .enabled {
                    try SMAppService.mainApp.register()
                }
            } else {
                if SMAppService.mainApp.status == .enabled {
                    try SMAppService.mainApp.unregister()
                }
            }
        } catch {
            print("Failed to update launch at login: \(error.localizedDescription)")
        }
    }
}
