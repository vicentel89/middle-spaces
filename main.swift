// MiddleSpaces: mantén presionada la rueda del mouse y arrastra.
// Izquierda/derecha = Control + flecha lateral (cambiar de escritorio)
// Arriba = Control + flecha arriba (Mission Control)
// Abajo = Control + flecha abajo (ventanas de la app / elegir escritorio en Mission Control)
// Un clic normal de rueda sigue funcionando.
// Con Control presionado al hundir la rueda, ese arrastre invierte el estado Activa/Pausada.
import Cocoa
import ApplicationServices
import ServiceManagement

let kMarker: Int64 = 0x4D53_5043   // marca los eventos que genera la propia app
let threshold: Double = 60          // píxeles de arrastre para disparar una acción

enum Gesture {
    static var enabled = true
    static var active = false
    static var moved = false
    static var accX: Double = 0
    static var accY: Double = 0
    static var mode = Mode.none   // qué hay abierto ahora mismo
    static var nextModeRead: CFAbsoluteTime = 0   // cuándo volver a preguntarle al Dock
    static var pauseUntil: CFAbsoluteTime = 0   // durante la animación se ignora el movimiento
    static var dir = Arrow.right   // última dirección mostrada
    static var space = 0, spaceCount = Int.max   // escritorio actual y total
    static var fullScreen: [Bool] = []   // por cada espacio: ¿es una app a pantalla completa?
    static var inFullScreen: Bool { fullScreen.indices.contains(space) && fullScreen[space] }
    static var ctrlInverts = true
    static var bypass = false
    static var stripControl = false
    static var tap: CFMachPort?
}

enum Arrow: CGKeyCode { case left = 123, right = 124, down = 125, up = 126 }
enum Mode { case none, missionControl, appWindows }

// API privada de macOS (la usan Yabai, Hammerspoon…) para leer los escritorios
@_silgen_name("CGSMainConnectionID") func CGSMainConnectionID() -> Int32
@_silgen_name("CGSCopyManagedDisplaySpaces") func CGSCopyManagedDisplaySpaces(_ cid: Int32) -> CFArray

// Posición del escritorio actual y cuántos hay en la pantalla bajo el cursor
func readSpaces(at p: CGPoint) -> (index: Int, fullScreen: [Bool])? {
    guard let displays = CGSCopyManagedDisplaySpaces(CGSMainConnectionID()) as? [[String: Any]],
          !displays.isEmpty else { return nil }
    var display = displays[0]
    var id: CGDirectDisplayID = 0, n: UInt32 = 0
    if displays.count > 1, CGGetDisplaysWithPoint(p, 1, &id, &n) == .success, n > 0,
       let uuid = CGDisplayCreateUUIDFromDisplayID(id)?.takeRetainedValue(),
       let str = CFUUIDCreateString(nil, uuid) as String?,
       let match = displays.first(where: { ($0["Display Identifier"] as? String) == str }) {
        display = match
    }
    guard let spaces = display["Spaces"] as? [[String: Any]],
          let current = display["Current Space"] as? [String: Any],
          let cur = current["ManagedSpaceID"] as? Int,
          let i = spaces.firstIndex(where: { ($0["ManagedSpaceID"] as? Int) == cur }) else { return nil }
    return (i, spaces.map { ($0["type"] as? Int) == 4 })   // 0 = escritorio, 4 = pantalla completa
}

// Lo que está abierto de verdad: el Dock expone un grupo "mc" o "appexpose" mientras se ven
var dockElement: (pid: pid_t, element: AXUIElement)?
func readMode() -> Mode? {
    guard let pid = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.dock").first?.processIdentifier
    else { return nil }
    if dockElement?.pid != pid {
        let e = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(e, 0.1)   // no bloquear el mouse si el Dock no responde
        dockElement = (pid, e)
    }
    var v: CFTypeRef?
    guard let dock = dockElement?.element,
          AXUIElementCopyAttributeValue(dock, kAXChildrenAttribute as CFString, &v) == .success,
          let children = v as? [AXUIElement] else { return nil }
    for c in children {
        var id: CFTypeRef?
        AXUIElementCopyAttributeValue(c, kAXIdentifierAttribute as CFString, &id)
        if id as? String == "mc" { return .missionControl }
        if id as? String == "appexpose" { return .appWindows }
    }
    return Mode.none
}

// Qué hace cada dirección según el estado; key nil = no se puede
struct Action { let key: CGKeyCode?; let symbol: String; let text: String }

func resolve(_ a: Arrow) -> Action {
    switch (a, Gesture.mode) {
    case (.left, .appWindows), (.right, .appWindows):   // aquí no se cambia de escritorio
        return Action(key: nil, symbol: "macwindow.on.rectangle", text: "Ventanas de la app")
    case (.left, _):
        return Gesture.space > 0
            ? Action(key: 123, symbol: "chevron.left.2", text: "Escritorio anterior")
            : Action(key: nil, symbol: "chevron.left.2", text: "No hay más escritorios")
    case (.right, _):
        return Gesture.space < Gesture.spaceCount - 1
            ? Action(key: 124, symbol: "chevron.right.2", text: "Escritorio siguiente")
            : Action(key: nil, symbol: "chevron.right.2", text: "No hay más escritorios")
    case (.up, .none):           return Action(key: 126, symbol: "rectangle.3.group", text: "Mission Control")
    case (.up, .missionControl): return Action(key: nil, symbol: "rectangle.3.group", text: "Mission Control")
    // Control + abajo también las cierra; Escape se pierde si aún se están abriendo
    case (.up, .appWindows):     return Action(key: 125, symbol: "xmark", text: "Cerrar ventanas de la app")
    case (.down, .none) where Gesture.inFullScreen:   // macOS no abre App Exposé aquí
        return Action(key: nil, symbol: "arrow.up.left.and.arrow.down.right", text: "Pantalla completa")
    case (.down, .none):         return Action(key: 125, symbol: "macwindow.on.rectangle", text: "Ventanas de la app")
    case (.down, .missionControl): return Action(key: 125, symbol: "rectangle.inset.filled", text: Gesture.inFullScreen ? "Volver a la app" : "Volver al escritorio")
    case (.down, .appWindows):   return Action(key: nil, symbol: "macwindow.on.rectangle", text: "Ventanas de la app")
    }
}

// Control + flecha (atajos nativos de Mission Control)
func postControl(_ key: CGKeyCode) {
    let src = CGEventSource(stateID: .hidSystemState)
    for down in [true, false] {
        if let e = CGEvent(keyboardEventSource: src, virtualKey: key, keyDown: down) {
            e.flags = [.maskControl, .maskSecondaryFn, .maskNumericPad]
            e.setIntegerValueField(.eventSourceUserData, value: kMarker)
            e.post(tap: .cghidEventTap)
        }
    }
}

// Si no hubo arrastre, se devuelve el clic central normal
func replayMiddleClick(at p: CGPoint) {
    for type in [CGEventType.otherMouseDown, .otherMouseUp] {
        if let e = CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: p, mouseButton: .center) {
            e.setIntegerValueField(.eventSourceUserData, value: kMarker)
            e.post(tap: .cghidEventTap)
        }
    }
}


// Indicador tipo HUD de Apple: la cápsula se llena con un degradado en la dirección
// del arrastre y un ícono + texto dice qué va a pasar al completarse.
final class HUD {
    static let shared = HUD()
    static let size = NSSize(width: 210, height: 38)
    let panel = NSPanel(contentRect: NSRect(origin: .zero, size: HUD.size),
                        styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
    let icon = NSImageView()
    let label = NSTextField(labelWithString: "")
    let fill = CAGradientLayer()
    var anchor = NSPoint.zero

    init() {
        panel.isOpaque = false; panel.backgroundColor = .clear; panel.hasShadow = true
        panel.ignoresMouseEvents = true; panel.level = .popUpMenu
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        let bounds = NSRect(origin: .zero, size: HUD.size)
        let fx = NSVisualEffectView(frame: bounds)
        fx.material = .hudWindow; fx.state = .active; fx.blendingMode = .behindWindow
        fx.wantsLayer = true; fx.layer?.cornerRadius = HUD.size.height / 2; fx.layer?.masksToBounds = true
        fx.appearance = NSAppearance(named: .vibrantDark)
        // capa del degradado, debajo del contenido
        let fillView = NSView(frame: bounds); fillView.wantsLayer = true
        fillView.layer?.addSublayer(fill)
        fx.addSubview(fillView)
        icon.symbolConfiguration = .init(pointSize: 13, weight: .semibold)
        icon.contentTintColor = .white
        label.font = .systemFont(ofSize: 13, weight: .medium); label.textColor = .white
        let stack = NSStackView(views: [icon, label]); stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        fx.addSubview(stack)
        NSLayoutConstraint.activate([stack.centerXAnchor.constraint(equalTo: fx.centerXAnchor),
                                     stack.centerYAnchor.constraint(equalTo: fx.centerYAnchor)])
        panel.contentView = fx
    }

    func begin() { anchor = NSEvent.mouseLocation }

    func update(dir: Arrow, action: Action, progress: Double) {
        let horiz = dir == .left || dir == .right
        let dx: CGFloat = dir == .left ? -1 : 1, dy: CGFloat = dir == .up ? -1 : 1
        icon.image = NSImage(systemSymbolName: action.symbol, accessibilityDescription: nil)
        label.stringValue = action.text
        let alpha: CGFloat = action.key == nil ? 0.45 : 1   // atenuado si no se puede
        icon.alphaValue = alpha; label.alphaValue = alpha
        let p = CGFloat(progress)
        let w = HUD.size.width, h = HUD.size.height
        CATransaction.begin(); CATransaction.setDisableActions(true)
        // El degradado crece desde el lado opuesto y su borde brillante va hacia donde te mueves
        fill.colors = [NSColor.white.withAlphaComponent(0.04).cgColor, NSColor.white.withAlphaComponent(0.38).cgColor]
        if horiz {
            fill.frame = dx < 0 ? CGRect(x: w * (1 - p), y: 0, width: w * p, height: h)
                                : CGRect(x: 0, y: 0, width: w * p, height: h)
            fill.startPoint = CGPoint(x: dx < 0 ? 1 : 0, y: 0.5)
            fill.endPoint = CGPoint(x: dx < 0 ? 0 : 1, y: 0.5)
        } else {   // capa sin voltear: y = 0 es abajo
            fill.frame = dy < 0 ? CGRect(x: 0, y: 0, width: w, height: h * p)
                                : CGRect(x: 0, y: h * (1 - p), width: w, height: h * p)
            fill.startPoint = CGPoint(x: 0.5, y: dy < 0 ? 0 : 1)
            fill.endPoint = CGPoint(x: 0.5, y: dy < 0 ? 1 : 0)
        }
        CATransaction.commit()
        if !panel.isVisible {
            panel.setFrameOrigin(NSPoint(x: anchor.x - w / 2, y: anchor.y - 72))
            panel.alphaValue = 0; panel.orderFrontRegardless()
            NSAnimationContext.runAnimationGroup { $0.duration = 0.15; panel.animator().alphaValue = 1 }
        }
    }

    func hide() {
        guard panel.isVisible else { return }
        NSAnimationContext.runAnimationGroup({ $0.duration = 0.2; panel.animator().alphaValue = 0 },
                                             completionHandler: { [panel] in panel.orderOut(nil) })
    }
}

let callback: CGEventTapCallBack = { _, type, event, _ in
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        if let t = Gesture.tap { CGEvent.tapEnable(tap: t, enable: true) }
        return Unmanaged.passUnretained(event)
    }
    guard event.getIntegerValueField(.eventSourceUserData) != kMarker,
          event.getIntegerValueField(.mouseEventButtonNumber) == 2
    else { return Unmanaged.passUnretained(event) }

    // Arrastre que se deja pasar a la app (pausada, o invertida con Control)
    func passThrough() -> Unmanaged<CGEvent>? {
        if Gesture.stripControl { event.flags.remove(.maskControl) }
        return Unmanaged.passUnretained(event)
    }

    switch type {
    case .otherMouseDown:
        let ctrl = Gesture.ctrlInverts && event.flags.contains(.maskControl)
        Gesture.stripControl = ctrl
        Gesture.bypass = !(Gesture.enabled != ctrl)   // Control invierte el estado
        if Gesture.bypass { return passThrough() }
        Gesture.active = true; Gesture.moved = false; Gesture.accX = 0; Gesture.accY = 0
        Gesture.mode = readMode() ?? .none
        Gesture.nextModeRead = CFAbsoluteTimeGetCurrent() + 0.1
        let sp = readSpaces(at: event.location)
        Gesture.space = sp?.index ?? 0; Gesture.spaceCount = sp?.fullScreen.count ?? Int.max
        Gesture.fullScreen = sp?.fullScreen ?? []
        HUD.shared.begin()
        return nil
    case .otherMouseDragged:
        if Gesture.bypass { return passThrough() }
        guard Gesture.active else { return Unmanaged.passUnretained(event) }
        let now = CFAbsoluteTimeGetCurrent()
        if now >= Gesture.nextModeRead {
            if let m = readMode() { Gesture.mode = m }
            Gesture.nextModeRead = now + 0.1
        }
        // Durante la animación no se acumula: evita saltar varios escritorios, y macOS
        // ignora los atajos mientras se cierra Mission Control o las ventanas de la app
        if now >= Gesture.pauseUntil {
            Gesture.accX += event.getDoubleValueField(.mouseEventDeltaX)
            Gesture.accY += event.getDoubleValueField(.mouseEventDeltaY)   // positivo = hacia abajo
        }
        let horiz = abs(Gesture.accX) >= abs(Gesture.accY)
        let dist = horiz ? abs(Gesture.accX) : abs(Gesture.accY)
        if dist > 0 {
            Gesture.dir = horiz ? (Gesture.accX < 0 ? .left : .right) : (Gesture.accY < 0 ? .up : .down)
        }
        if dist >= threshold {
            let act = resolve(Gesture.dir)
            if let key = act.key {
                postControl(key)
                Gesture.nextModeRead = now + 0.4   // el Dock tarda un poco en reflejar el cambio
                switch (Gesture.dir, Gesture.mode) {
                case (.left, _):  Gesture.space -= 1; Gesture.pauseUntil = now + 0.4
                case (.right, _): Gesture.space += 1; Gesture.pauseUntil = now + 0.4
                case (.up, .none):   Gesture.mode = .missionControl
                case (.down, .none): Gesture.mode = .appWindows
                default:             Gesture.mode = .none; Gesture.pauseUntil = now + 0.4   // se cerró lo que estaba abierto
                }
            }
            Gesture.moved = true
            Gesture.accX = 0; Gesture.accY = 0
        }
        if Gesture.moved || dist > 4 {
            let act = resolve(Gesture.dir)
            let d = max(abs(Gesture.accX), abs(Gesture.accY))
            HUD.shared.update(dir: Gesture.dir, action: act,
                              progress: act.key == nil ? 0 : min(1, d / threshold))
        }
        return nil
    case .otherMouseUp:
        if Gesture.bypass {
            let r = passThrough()
            Gesture.bypass = false; Gesture.stripControl = false
            return r
        }
        guard Gesture.active else { return Unmanaged.passUnretained(event) }
        Gesture.active = false
        HUD.shared.hide()
        if !Gesture.moved { replayMiddleClick(at: event.location) }
        return nil
    default:
        return Unmanaged.passUnretained(event)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    var item: NSStatusItem!
    var timer: Timer?
    let toggleItem = NSMenuItem(title: "Activa", action: #selector(toggleEnabled), keyEquivalent: "")
    let ctrlItem = NSMenuItem(title: "Invertir mientras mantienes Control", action: #selector(toggleCtrl), keyEquivalent: "")
    let loginItem = NSMenuItem(title: "Abrir al iniciar sesión", action: #selector(toggleLogin), keyEquivalent: "")
    let permItem = NSMenuItem(title: "Falta permiso de Accesibilidad…", action: #selector(openPermissions), keyEquivalent: "")

    func applicationDidFinishLaunching(_ n: Notification) {
        Gesture.enabled = UserDefaults.standard.object(forKey: "enabled") as? Bool ?? true
        Gesture.ctrlInverts = UserDefaults.standard.object(forKey: "ctrlInverts") as? Bool ?? true
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        let menu = NSMenu()
        for m in [permItem, toggleItem, ctrlItem, loginItem] { m.target = self; menu.addItem(m) }
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Salir", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        menu.delegate = self
        item.menu = menu

        let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        if AXIsProcessTrustedWithOptions(opts) { startTap() }
        else {
            timer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] t in
                if AXIsProcessTrusted() { t.invalidate(); self?.startTap() }
            }
        }
        refresh()
    }

    func startTap() {
        let mask = (1 << CGEventType.otherMouseDown.rawValue)
                 | (1 << CGEventType.otherMouseDragged.rawValue)
                 | (1 << CGEventType.otherMouseUp.rawValue)
        guard let tap = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap,
                                          options: .defaultTap, eventsOfInterest: CGEventMask(mask),
                                          callback: callback, userInfo: nil) else { refresh(); return }
        CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, tap, 0), .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        Gesture.tap = tap
        refresh()
    }

    func refresh() {
        let running = Gesture.tap != nil
        let symbol = !running ? "exclamationmark.triangle" : (Gesture.enabled ? "computermouse.fill" : "computermouse")
        item.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: "MiddleSpaces")
        item.button?.appearsDisabled = running && !Gesture.enabled
        permItem.isHidden = running
        toggleItem.state = Gesture.enabled ? .on : .off
        toggleItem.isEnabled = running
        ctrlItem.state = Gesture.ctrlInverts ? .on : .off
        loginItem.state = SMAppService.mainApp.status == .enabled ? .on : .off
    }

    func menuWillOpen(_ menu: NSMenu) { refresh() }

    @objc func toggleEnabled() {
        Gesture.enabled.toggle()
        UserDefaults.standard.set(Gesture.enabled, forKey: "enabled")
        refresh()
    }

    @objc func toggleCtrl() {
        Gesture.ctrlInverts.toggle()
        UserDefaults.standard.set(Gesture.ctrlInverts, forKey: "ctrlInverts")
        refresh()
    }

    @objc func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled { try SMAppService.mainApp.unregister() }
            else { try SMAppService.mainApp.register() }
        } catch {
            let a = NSAlert(); a.messageText = "No se pudo cambiar el inicio de sesión"
            a.informativeText = error.localizedDescription; a.runModal()
        }
        refresh()
    }

    @objc func openPermissions() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
