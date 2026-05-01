//
//  PaywallWindowController.swift
//  ImageForge Studio
//

import Cocoa
import StoreKit

final class PaywallWindowController: NSWindowController {
    static let shared = PaywallWindowController()

    private let productStack = NSStackView()
    private let statusLabel = ImageForgeDesign.label("Loading plans...", size: 13)
    private let restoreButton = ImageForgeDesign.secondaryButton("Restore Purchases", target: nil, action: nil)
    private let closeButton = ImageForgeDesign.secondaryButton("Not Now", target: nil, action: nil)

    convenience init() {
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 720, height: 560),
                              styleMask: [.titled, .closable],
                              backing: .buffered,
                              defer: false)
        window.title = "ImageForge Studio Pro"
        self.init(window: window)
    }

    override init(window: NSWindow?) {
        super.init(window: window)
        setupInterface()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupInterface()
    }

    static func show() {
        shared.showWindow(nil)
        shared.window?.center()
        shared.window?.makeKeyAndOrderFront(nil)
        shared.refreshProducts()
    }

    private func setupInterface() {
        ImageForgeDesign.configure(window: window)

        guard let contentView = window?.contentView else {
            return
        }

        contentView.wantsLayer = true
        contentView.layer?.backgroundColor = ImageForgeDesign.ink.cgColor

        let badge = ImageForgeDesign.badge("PRO")
        badge.frame = NSRect(x: 40, y: 492, width: 54, height: 24)
        contentView.addSubview(badge)

        let title = ImageForgeDesign.title("Build faster. Export cleaner.", size: 34)
        title.frame = NSRect(x: 40, y: 430, width: 440, height: 72)
        contentView.addSubview(title)

        let subtitle = ImageForgeDesign.label("Unlock production tools for batch work, professional formats, metadata-safe output, premium effects, transforms, and logo watermarking.", size: 15)
        subtitle.frame = NSRect(x: 40, y: 372, width: 500, height: 52)
        contentView.addSubview(subtitle)

        let featurePanel = ImageForgeDesign.panelView(frame: NSRect(x: 40, y: 118, width: 290, height: 222))
        featurePanel.shadow = ImageForgeDesign.shadow(12, opacity: 0.18)
        contentView.addSubview(featurePanel)

        let featureTitle = ImageForgeDesign.title("Pro unlocks", size: 18)
        featureTitle.alignment = .center
        featureTitle.frame = NSRect(x: 18, y: 176, width: 254, height: 28)
        featurePanel.addSubview(featureTitle)

        featurePanel.addSubview(ImageForgeDesign.accentLine(frame: NSRect(x: 122, y: 166, width: 46, height: 3)))

        let features = [
            "Unlimited batch processing",
            "HEIC, HEIF, TIFF, GIF, BMP exports",
            "Preserve EXIF and creation dates",
            "Premium effects and transforms",
            "Logo watermarking for brands"
        ]

        for (index, feature) in features.enumerated() {
            let dot = ImageForgeDesign.accentLine(frame: NSRect(x: 22, y: 135 - CGFloat(index * 28), width: 6, height: 6))
            featurePanel.addSubview(dot)

            let row = ImageForgeDesign.label(feature, size: 13, color: ImageForgeDesign.text)
            row.frame = NSRect(x: 38, y: 126 - CGFloat(index * 28), width: 232, height: 24)
            featurePanel.addSubview(row)
        }

        productStack.orientation = .vertical
        productStack.spacing = 12
        productStack.alignment = .centerX
        productStack.distribution = .fill
        productStack.frame = NSRect(x: 360, y: 132, width: 320, height: 220)
        contentView.addSubview(productStack)

        statusLabel.frame = NSRect(x: 360, y: 100, width: 320, height: 22)
        statusLabel.alignment = .center
        contentView.addSubview(statusLabel)

        restoreButton.target = self
        restoreButton.action = #selector(restorePurchases)
        restoreButton.frame = NSRect(x: 360, y: 42, width: 150, height: 32)
        contentView.addSubview(restoreButton)

        closeButton.target = self
        closeButton.action = #selector(closePaywall)
        closeButton.frame = NSRect(x: 530, y: 42, width: 150, height: 32)
        contentView.addSubview(closeButton)
    }

    func refreshProducts() {
        clearProductRows()

        if FeatureAccess.shared.hasProEntitlement {
            statusLabel.stringValue = "ImageForge Studio Pro is active."
            addActiveRow()
            return
        }

        guard #available(macOS 12.0, *) else {
            statusLabel.stringValue = "Purchases require macOS 12 or newer."
            addUnavailableRow("StoreKit 2 requires macOS 12 or newer.")
            return
        }

        statusLabel.stringValue = "Loading plans..."
        addUnavailableRow("Loading monthly and yearly plans...")

        Task {
            await SubscriptionStore.shared.loadProducts()
            let products = SubscriptionStore.shared.products

            DispatchQueue.main.async {
                self.clearProductRows()

                if products.isEmpty {
                    self.statusLabel.stringValue = "Waiting for App Store Connect products."
                    self.addFallbackPlanRows()
                    return
                }

                self.statusLabel.stringValue = "Cancel anytime in App Store subscription settings."
                self.render(products: products)
            }
        }
    }

    private func clearProductRows() {
        for view in productStack.arrangedSubviews {
            productStack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }
    }

    @available(macOS 12.0, *)
    private func render(products: [Product]) {
        let sortedProducts = products.sorted { productA, productB in
            if productA.id == ImageForgeProducts.yearlyPro {
                return true
            }

            if productB.id == ImageForgeProducts.yearlyPro {
                return false
            }

            return productA.displayPrice < productB.displayPrice
        }

        for product in sortedProducts {
            addProductRow(product: product)
        }
    }

    @available(macOS 12.0, *)
    private func addProductRow(product: Product) {
        let row = planRow()

        let title = ImageForgeDesign.title(product.displayName, size: 18)
        title.frame = NSRect(x: 18, y: 56, width: 180, height: 26)
        row.addSubview(title)

        let price = ImageForgeDesign.label(product.displayPrice, size: 22, color: ImageForgeDesign.text)
        price.font = NSFont.systemFont(ofSize: 22, weight: .bold)
        price.frame = NSRect(x: 18, y: 22, width: 140, height: 28)
        row.addSubview(price)

        if product.id == ImageForgeProducts.yearlyPro {
            let badge = ImageForgeDesign.badge("BEST VALUE")
            badge.frame = NSRect(x: 190, y: 60, width: 92, height: 22)
            row.addSubview(badge)
        }

        let button = ImageForgeDesign.primaryButton("Choose", target: self, action: #selector(purchaseProduct(_:)))
        button.identifier = NSUserInterfaceItemIdentifier(product.id)
        button.frame = NSRect(x: 204, y: 18, width: 92, height: 32)
        row.addSubview(button)

        productStack.addArrangedSubview(row)
    }

    private func addUnavailableRow(_ message: String) {
        let row = planRow()
        let label = ImageForgeDesign.centeredLabel(message, size: 13, color: ImageForgeDesign.text)
        label.frame = NSRect(x: 18, y: 22, width: 276, height: 56)
        row.addSubview(label)
        productStack.addArrangedSubview(row)
    }

    private func addActiveRow() {
        let row = planRow()
        let label = ImageForgeDesign.centeredLabel("All Pro tools are unlocked on this Mac.", size: 15, color: ImageForgeDesign.text)
        label.frame = NSRect(x: 18, y: 28, width: 276, height: 44)
        row.addSubview(label)
        productStack.addArrangedSubview(row)
    }

    private func addFallbackPlanRows() {
        addFallbackPlanRow(title: "Monthly Pro", price: "App Store price", badge: "FLEXIBLE")
        addFallbackPlanRow(title: "Yearly Pro", price: "Best value", badge: "BEST VALUE")
    }

    private func addFallbackPlanRow(title: String, price: String, badge: String) {
        let row = planRow()

        let titleField = ImageForgeDesign.title(title, size: 18)
        titleField.frame = NSRect(x: 18, y: 56, width: 176, height: 26)
        row.addSubview(titleField)

        let priceField = ImageForgeDesign.label(price, size: 18, color: ImageForgeDesign.text)
        priceField.font = NSFont.systemFont(ofSize: 18, weight: .bold)
        priceField.frame = NSRect(x: 18, y: 25, width: 160, height: 24)
        row.addSubview(priceField)

        let badgeField = ImageForgeDesign.badge(badge)
        badgeField.frame = NSRect(x: 190, y: 58, width: 92, height: 22)
        row.addSubview(badgeField)

        let button = ImageForgeDesign.primaryButton("Choose", target: self, action: nil)
        button.frame = NSRect(x: 204, y: 18, width: 92, height: 32)
        button.isEnabled = false
        row.addSubview(button)

        productStack.addArrangedSubview(row)
    }

    private func planRow() -> NSView {
        let row = ImageForgeDesign.panelView(frame: NSRect(x: 0, y: 0, width: 320, height: 96))
        row.shadow = ImageForgeDesign.shadow(10, opacity: 0.16)
        row.translatesAutoresizingMaskIntoConstraints = false
        row.widthAnchor.constraint(equalToConstant: 320).isActive = true
        row.heightAnchor.constraint(equalToConstant: 96).isActive = true
        return row
    }

    @objc private func purchaseProduct(_ sender: NSButton) {
        guard #available(macOS 12.0, *) else {
            return
        }

        guard let productID = sender.identifier?.rawValue,
              let product = SubscriptionStore.shared.products.first(where: { $0.id == productID }) else {
            statusLabel.stringValue = "This plan is not available yet."
            return
        }

        statusLabel.stringValue = "Opening purchase sheet..."
        sender.isEnabled = false

        Task {
            let purchased = await SubscriptionStore.shared.purchase(product)

            DispatchQueue.main.async {
                sender.isEnabled = true
                self.statusLabel.stringValue = purchased ? "ImageForge Studio Pro is active." : "Purchase was not completed."
                self.refreshProducts()
            }
        }
    }

    @objc private func restorePurchases() {
        guard #available(macOS 12.0, *) else {
            statusLabel.stringValue = "Restore requires macOS 12 or newer."
            return
        }

        statusLabel.stringValue = "Restoring purchases..."

        Task {
            await SubscriptionStore.shared.restorePurchases()

            DispatchQueue.main.async {
                self.statusLabel.stringValue = FeatureAccess.shared.hasProEntitlement ? "ImageForge Studio Pro is active." : "No active Pro subscription was found."
                self.refreshProducts()
            }
        }
    }

    @objc private func closePaywall() {
        window?.close()
    }
}
