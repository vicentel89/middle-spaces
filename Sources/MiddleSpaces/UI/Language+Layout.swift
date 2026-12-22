import AppKit
import MiddleSpacesCore

extension Language {
    var layoutDirection: NSUserInterfaceLayoutDirection { isRightToLeft ? .rightToLeft : .leftToRight }
}
