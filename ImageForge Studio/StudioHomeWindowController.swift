//
//  StudioHomeWindowController.swift
//  ImageForge Studio
//

import Cocoa

final class StudioHomeWindowController: NSWindowController {
    static let shared = StudioHomeWindowController()

    private let statusLabel = ImageForgeDesign.label("", size: 13)

    convenience init() {
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 980, height: 640),
                              styleMask: [.titled, .closable, .miniaturizable],
                              backing: .buffered,
                              defer: false)
        window.title = "ImageForge Studio Home"
        window.minSize = NSSize(width: 880, height: 580)
        self.init(window: window)
    }

    override init(window: NSWindow?) {
        super.init(window: window)
        setupInterface()
        updateStatus()
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(entitlementsChanged),
                                               name: .imageForgeEntitlementsDidChange,
                                               object: nil)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupInterface()
    }

    static func show() {
        shared.showWindow(nil)
        shared.window?.center()
        shared.window?.makeKeyAndOrderFront(nil)
        shared.updateStatus()
    }

    private func setupInterface() {
        ImageForgeDesign.configure(window: window)

        guard let contentView = window?.contentView else {
            return
        }

        contentView.wantsLayer = true
        contentView.layer?.backgroundColor = ImageForgeDesign.ink.cgColor

        let margin: CGFloat = 44
        let contentWidth = contentView.bounds.width - margin * 2

        let brand = ImageForgeDesign.badge("IMAGEFORGE STUDIO")
        brand.frame = NSRect(x: margin, y: 560, width: 158, height: 24)
        contentView.addSubview(brand)

        let title = ImageForgeDesign.title("ImageForge Studio", size: 42)
        title.frame = NSRect(x: margin, y: 492, width: 560, height: 54)
        contentView.addSubview(title)

        let subtitle = ImageForgeDesign.label("A focused Mac studio for edits, crops, conversions, watermarks, and batch exports.", size: 16)
        subtitle.frame = NSRect(x: margin + 2, y: 438, width: 620, height: 42)
        contentView.addSubview(subtitle)

        statusLabel.frame = NSRect(x: margin + 2, y: 398, width: 700, height: 24)
        contentView.addSubview(statusLabel)

        let cardGap: CGFloat = 24
        let cardWidth = floor((contentWidth - cardGap * 2) / 3)
        let cardY: CGFloat = 214
        let cardHeight: CGFloat = 150

        addActionCard(title: "Single Image Editor",
                      body: "Open the precision editor for adjustments, crop, effects, watermarking, and export.",
                      buttonTitle: "Open Editor",
                      frame: NSRect(x: margin, y: cardY, width: cardWidth, height: cardHeight),
                      action: #selector(openEditor),
                      to: contentView)

        addActionCard(title: "Batch Workspace",
                      body: "Resize and convert folders of images with consistent export settings.",
                      buttonTitle: "Open Batch",
                      frame: NSRect(x: margin + cardWidth + cardGap, y: cardY, width: cardWidth, height: cardHeight),
                      action: #selector(openBatch),
                      to: contentView)

        addActionCard(title: "ImageForge Pro",
                      body: "Unlock batch processing, professional formats, metadata-safe exports, premium effects, and logo watermarking.",
                      buttonTitle: "View Plans",
                      frame: NSRect(x: margin + (cardWidth + cardGap) * 2, y: cardY, width: cardWidth, height: cardHeight),
                      action: #selector(openPaywall),
                      to: contentView)

        let lowerPanel = ImageForgeDesign.panelView(frame: NSRect(x: margin, y: 54, width: contentWidth, height: 118))
        lowerPanel.shadow = ImageForgeDesign.shadow(10, opacity: 0.18)
        contentView.addSubview(lowerPanel)

        lowerPanel.addSubview(ImageForgeDesign.accentLine(frame: NSRect(x: 22, y: 22, width: 4, height: 74)))

        let lowerTitle = ImageForgeDesign.title("Production checklist", size: 18)
        lowerTitle.frame = NSRect(x: 42, y: 76, width: 230, height: 26)
        lowerPanel.addSubview(lowerTitle)

        let checklist = ImageForgeDesign.label("Use JPG/PNG for quick free exports. Pro adds HEIC/HEIF/TIFF/BMP/GIF, EXIF preservation, logo watermarking, and batch production for real deliverables.", size: 13, color: ImageForgeDesign.text)
        checklist.frame = NSRect(x: 42, y: 22, width: 610, height: 48)
        lowerPanel.addSubview(checklist)

        let restore = ImageForgeDesign.secondaryButton("Restore Purchases", target: self, action: #selector(restorePurchases))
        restore.frame = NSRect(x: lowerPanel.bounds.width - 188, y: 42, width: 150, height: 34)
        lowerPanel.addSubview(restore)
    }

    private func addActionCard(title: String, body: String, buttonTitle: String, frame: NSRect, action: Selector, to view: NSView) {
        let card = ImageForgeDesign.panelView(frame: frame)
        card.shadow = ImageForgeDesign.shadow(12, opacity: 0.18)
        view.addSubview(card)

        card.addSubview(ImageForgeDesign.accentLine(frame: NSRect(x: (frame.width - 46) / 2, y: frame.height - 18, width: 46, height: 3)))

        let titleField = ImageForgeDesign.title(title, size: 20)
        titleField.alignment = .center
        titleField.maximumNumberOfLines = 1
        titleField.frame = NSRect(x: 18, y: 96, width: frame.width - 36, height: 30)
        card.addSubview(titleField)

        let bodyField = ImageForgeDesign.centeredLabel(body, size: 13, color: ImageForgeDesign.secondaryText)
        bodyField.frame = NSRect(x: 18, y: 48, width: frame.width - 36, height: 44)
        card.addSubview(bodyField)

        let button = ImageForgeDesign.primaryButton(buttonTitle, target: self, action: action)
        button.frame = NSRect(x: (frame.width - 126) / 2, y: 14, width: 126, height: 30)
        card.addSubview(button)
    }

    @objc private func entitlementsChanged() {
        updateStatus()
    }

    private func updateStatus() {
        statusLabel.stringValue = FeatureAccess.shared.hasProEntitlement
            ? "Pro active. All production tools are unlocked."
            : "Free mode. Upgrade for batch, metadata-safe export, pro formats, and premium tools."
    }

    @objc private func openEditor() {
        NSApp.sendAction(#selector(AppDelegate.OnOpenImageEditor(_:)), to: nil, from: self)
    }

    @objc private func openBatch() {
        NSApp.sendAction(#selector(AppDelegate.OnOpenBatchWorkspace(_:)), to: nil, from: self)
    }

    @objc private func openPaywall() {
        PaywallWindowController.show()
    }

    @objc private func restorePurchases() {
        PaywallWindowController.show()
    }
}
