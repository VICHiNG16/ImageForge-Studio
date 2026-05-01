//
//  DesignSystem.swift
//  ImageForge Studio
//

import Cocoa

enum ImageForgeDesign {
    static let ink = NSColor(calibratedRed: 0.055, green: 0.063, blue: 0.078, alpha: 1)
    static let panel = NSColor(calibratedRed: 0.102, green: 0.114, blue: 0.137, alpha: 1)
    static let panelRaised = NSColor(calibratedRed: 0.145, green: 0.157, blue: 0.184, alpha: 1)
    static let stroke = NSColor(calibratedRed: 0.255, green: 0.275, blue: 0.318, alpha: 1)
    static let previewInk = NSColor(calibratedRed: 0.035, green: 0.039, blue: 0.048, alpha: 1)
    static let text = NSColor(calibratedRed: 0.945, green: 0.957, blue: 0.969, alpha: 1)
    static let secondaryText = NSColor(calibratedRed: 0.690, green: 0.725, blue: 0.765, alpha: 1)
    static let accent = NSColor(calibratedRed: 0.973, green: 0.463, blue: 0.188, alpha: 1)
    static let accentStrong = NSColor(calibratedRed: 0.961, green: 0.678, blue: 0.325, alpha: 1)
    static let coolAccent = NSColor(calibratedRed: 0.255, green: 0.627, blue: 0.796, alpha: 1)

    static func configure(window: NSWindow?) {
        guard let window = window else {
            return
        }

        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.backgroundColor = ink
        if #available(macOS 10.14, *) {
            window.appearance = NSAppearance(named: .darkAqua)
        }
    }

    static func title(_ textValue: String, size: CGFloat = 32) -> NSTextField {
        let field = NSTextField(labelWithString: textValue)
        field.font = NSFont.systemFont(ofSize: size, weight: .semibold)
        field.textColor = text
        field.lineBreakMode = .byWordWrapping
        field.maximumNumberOfLines = 2
        return field
    }

    static func label(_ textValue: String, size: CGFloat = 13, color: NSColor = secondaryText) -> NSTextField {
        let field = NSTextField(labelWithString: textValue)
        field.font = NSFont.systemFont(ofSize: size, weight: .regular)
        field.textColor = color
        field.lineBreakMode = .byWordWrapping
        field.maximumNumberOfLines = 0
        return field
    }

    static func centeredLabel(_ textValue: String, size: CGFloat = 13, color: NSColor = secondaryText) -> NSTextField {
        let field = label(textValue, size: size, color: color)
        field.alignment = .center
        return field
    }

    static func badge(_ textValue: String) -> NSTextField {
        let field = NSTextField(labelWithString: textValue)
        field.font = NSFont.systemFont(ofSize: 11, weight: .semibold)
        field.textColor = ink
        field.alignment = .center
        field.wantsLayer = true
        field.layer?.backgroundColor = accentStrong.cgColor
        field.layer?.cornerRadius = 5
        return field
    }

    static func primaryButton(_ title: String, target: AnyObject?, action: Selector?) -> NSButton {
        let button = NSButton(title: title, target: target, action: action)
        button.bezelStyle = .rounded
        button.controlSize = .regular
        button.font = NSFont.systemFont(ofSize: 14, weight: .semibold)
        if #available(macOS 10.14, *) {
            button.contentTintColor = accent
        }
        return button
    }

    static func secondaryButton(_ title: String, target: AnyObject?, action: Selector?) -> NSButton {
        let button = NSButton(title: title, target: target, action: action)
        button.bezelStyle = .rounded
        button.controlSize = .regular
        button.font = NSFont.systemFont(ofSize: 13, weight: .medium)
        if #available(macOS 10.14, *) {
            button.contentTintColor = secondaryText
        }
        return button
    }

    static func panelView(frame: NSRect) -> NSView {
        let view = NSView(frame: frame)
        stylePanel(view)
        return view
    }

    static func stylePanel(_ view: NSView, color: NSColor = panel, radius: CGFloat = 8) {
        view.wantsLayer = true
        view.layer?.backgroundColor = color.cgColor
        view.layer?.cornerRadius = radius
        view.layer?.borderColor = stroke.cgColor
        view.layer?.borderWidth = 1
    }

    static func accentLine(frame: NSRect) -> NSView {
        let view = NSView(frame: frame)
        view.wantsLayer = true
        view.layer?.backgroundColor = accent.cgColor
        view.layer?.cornerRadius = min(frame.width, frame.height) / 2
        return view
    }

    static func shadow(_ radius: CGFloat = 16, opacity: CGFloat = 0.28) -> NSShadow {
        let shadow = NSShadow()
        shadow.shadowColor = NSColor.black.withAlphaComponent(opacity)
        shadow.shadowBlurRadius = radius
        shadow.shadowOffset = NSSize(width: 0, height: -4)
        return shadow
    }
}
