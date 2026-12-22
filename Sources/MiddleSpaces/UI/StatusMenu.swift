import AppKit
import MiddleSpacesCore

/// The menu bar icon and its menu.
final class StatusMenu: NSObject, NSMenuDelegate {
    /// `false` until macOS lets the app listen to the mouse.
    var isListening = false {
        didSet { refresh() }
    }

    private let preferences: Preferences
    private let loginItem: LoginItem
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let languageMenu = NSMenu()

    private lazy var permissionItem = makeItem(#selector(openPermissionSettings))
    private lazy var gesturesItem = makeItem(#selector(toggleGestures))
    private lazy var controlItem = makeItem(#selector(toggleControl))
    private lazy var loginMenuItem = makeItem(#selector(toggleLoginItem))
    private lazy var languageItem = makeLanguageItem()
    private lazy var quitItem = NSMenuItem(title: "", action: #selector(NSApplication.terminate), keyEquivalent: "q")

    private var strings: Strings { preferences.language.strings }

    init(preferences: Preferences, loginItem: LoginItem) {
        self.preferences = preferences
        self.loginItem = loginItem
        super.init()
        statusItem.menu = makeMenu()
    }

    func menuWillOpen(_ menu: NSMenu) { refresh() }

    func refresh() {
        refreshIcon()
        refreshTitles()
        refreshStates()
    }

    private func refreshIcon() {
        let symbol: String
        if !isListening {
            symbol = "exclamationmark.triangle"
        } else {
            symbol = preferences.gesturesEnabled ? "computermouse.fill" : "computermouse"
        }
        statusItem.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: "MiddleSpaces")
        statusItem.button?.appearsDisabled = isListening && !preferences.gesturesEnabled
    }

    private func refreshTitles() {
        permissionItem.title = strings.accessibilityNeeded
        gesturesItem.title = strings.gesturesEnabled
        // Control does the opposite of the current state, and the title says which.
        controlItem.title = preferences.gesturesEnabled ? strings.pauseWithControl : strings.enableWithControl
        loginMenuItem.title = strings.openAtLogin
        languageItem.title = strings.language
        quitItem.title = strings.quit
        statusItem.menu?.userInterfaceLayoutDirection = preferences.language.layoutDirection
    }

    private func refreshStates() {
        permissionItem.isHidden = isListening
        gesturesItem.state = preferences.gesturesEnabled ? .on : .off
        controlItem.state = preferences.controlInverts ? .on : .off
        loginMenuItem.state = loginItem.isEnabled ? .on : .off
        for item in languageMenu.items {
            item.state = item.representedObject as? Language == preferences.language ? .on : .off
        }
    }

    @objc private func toggleGestures() {
        preferences.gesturesEnabled.toggle()
        refresh()
    }

    @objc private func toggleControl() {
        preferences.controlInverts.toggle()
        refresh()
    }

    @objc private func toggleLoginItem() {
        do {
            try loginItem.toggle()
        } catch {
            showLoginItemError(error)
        }
        refresh()
    }

    @objc private func selectLanguage(_ sender: NSMenuItem) {
        guard let language = sender.representedObject as? Language else { return }
        preferences.language = language
        refresh()
    }

    @objc private func openPermissionSettings() {
        AccessibilityPermission.openSettings()
    }

    private func showLoginItemError(_ error: Error) {
        let alert = NSAlert()
        alert.messageText = strings.loginItemError
        alert.informativeText = error.localizedDescription
        alert.runModal()
    }

    private func makeMenu() -> NSMenu {
        let menu = NSMenu()
        menu.delegate = self
        menu.items = [
            permissionItem, gesturesItem, controlItem, .separator(),
            loginMenuItem, languageItem, .separator(),
            quitItem,
        ]
        return menu
    }

    private func makeItem(_ action: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: "", action: action, keyEquivalent: "")
        item.target = self
        return item
    }

    private func makeLanguageItem() -> NSMenuItem {
        for language in Language.allCases {
            let item = makeItem(#selector(selectLanguage))
            item.title = language.nativeName
            item.representedObject = language
            languageMenu.addItem(item)
        }
        let item = NSMenuItem(title: "", action: nil, keyEquivalent: "")
        // Recognizable even if the current language is not.
        item.image = NSImage(systemSymbolName: "globe", accessibilityDescription: nil)
        item.submenu = languageMenu
        return item
    }
}
