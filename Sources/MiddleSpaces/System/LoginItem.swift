import ServiceManagement

/// Whether macOS opens the app when the user logs in.
struct LoginItem {
    var isEnabled: Bool { SMAppService.mainApp.status == .enabled }

    func toggle() throws {
        if isEnabled {
            try SMAppService.mainApp.unregister()
        } else {
            try SMAppService.mainApp.register()
        }
    }
}
