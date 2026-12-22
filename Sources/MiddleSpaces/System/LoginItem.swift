import Foundation
import ServiceManagement

/// Whether macOS opens the app when the user logs in.
struct LoginItem {
    var isEnabled: Bool { SMAppService.mainApp.status == .enabled }

    /// macOS runs downloaded apps from a temporary copy until they are moved to another folder.
    /// That copy disappears, so it cannot be opened at login.
    var isAvailable: Bool { !Bundle.main.bundlePath.contains("/AppTranslocation/") }

    func enable() throws {
        guard !isEnabled else { return }
        try SMAppService.mainApp.register()
    }

    func toggle() throws {
        if isEnabled {
            try SMAppService.mainApp.unregister()
        } else {
            try enable()
        }
    }
}
