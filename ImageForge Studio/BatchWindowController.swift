//
//  BatchWindowController.swift
//  ImageForge Studio
//

import Cocoa

final class BatchWindowController: NSWindowController, NSTableViewDataSource, NSTableViewDelegate {
    private let acceptedExtensions = ["jpg", "jpeg", "jpe", "jp2", "jpx", "png", "gif", "tif", "tiff", "bmp", "heif", "heic"]
    private let formats: [(title: String, imageToolsIndex: Int, fileExtension: String)] = [
        ("JPG", 0, "jpg"),
        ("PNG", 5, "png"),
        ("TIFF", 6, "tiff"),
        ("HEIC", 11, "heic")
    ]

    private var imageURLs: [URL] = []

    private let tableView = NSTableView()
    private let outputFolderField = NSTextField()
    private let widthField = NSTextField()
    private let heightField = NSTextField()
    private let formatPopup = NSPopUpButton()
    private let qualitySlider = NSSlider(value: 80, minValue: 1, maxValue: 100, target: nil, action: nil)
    private let qualityLabel = ImageForgeDesign.label("80", size: 13, color: ImageForgeDesign.text)
    private let metadataCheckbox = NSButton(checkboxWithTitle: "Keep EXIF and creation date", target: nil, action: nil)
    private let progressIndicator = NSProgressIndicator()
    private let statusLabel = ImageForgeDesign.label("Ready", size: 13, color: ImageForgeDesign.secondaryText)
    private let processButton = NSButton(title: "Process Batch", target: nil, action: nil)

    convenience init() {
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 780, height: 520),
                              styleMask: [.titled, .closable, .miniaturizable, .resizable],
                              backing: .buffered,
                              defer: false)
        window.title = "ImageForge Studio Batch"
        window.minSize = NSSize(width: 720, height: 480)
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

    private func setupInterface() {
        ImageForgeDesign.configure(window: window)
        
        guard let contentView = window?.contentView else {
            return
        }
        
        contentView.wantsLayer = true
        contentView.layer?.backgroundColor = ImageForgeDesign.ink.cgColor
        
        let title = ImageForgeDesign.title("Batch Workspace", size: 26)
        title.frame = NSRect(x: 20, y: 468, width: 260, height: 34)
        contentView.addSubview(title)
        
        let subtitle = ImageForgeDesign.label("Resize and convert production sets with consistent output.", size: 13)
        subtitle.frame = NSRect(x: 20, y: 442, width: 430, height: 22)
        contentView.addSubview(subtitle)

        let addButton = ImageForgeDesign.primaryButton("Add Images", target: self, action: #selector(addImages))
        addButton.frame = NSRect(x: 20, y: 402, width: 112, height: 30)
        contentView.addSubview(addButton)

        let removeButton = ImageForgeDesign.secondaryButton("Remove", target: self, action: #selector(removeSelectedImages))
        removeButton.frame = NSRect(x: 142, y: 402, width: 88, height: 30)
        contentView.addSubview(removeButton)

        let clearButton = ImageForgeDesign.secondaryButton("Clear", target: self, action: #selector(clearImages))
        clearButton.frame = NSRect(x: 238, y: 402, width: 72, height: 30)
        contentView.addSubview(clearButton)

        let scrollView = NSScrollView(frame: NSRect(x: 20, y: 115, width: 460, height: 270))
        scrollView.hasVerticalScroller = true
        scrollView.autoresizingMask = [.width, .height]
        scrollView.wantsLayer = true
        scrollView.layer?.backgroundColor = ImageForgeDesign.panel.cgColor
        scrollView.layer?.borderColor = ImageForgeDesign.stroke.cgColor
        scrollView.layer?.borderWidth = 1
        scrollView.layer?.cornerRadius = 8

        let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("ImagePathColumn"))
        column.title = "Images"
        column.width = 450
        tableView.addTableColumn(column)
        tableView.headerView = nil
        tableView.delegate = self
        tableView.dataSource = self
        tableView.usesAlternatingRowBackgroundColors = true
        tableView.backgroundColor = ImageForgeDesign.panel
        scrollView.documentView = tableView
        contentView.addSubview(scrollView)

        let settingsPanel = ImageForgeDesign.panelView(frame: NSRect(x: 500, y: 115, width: 260, height: 270))
        settingsPanel.shadow = ImageForgeDesign.shadow(10, opacity: 0.16)
        contentView.addSubview(settingsPanel)

        let settingsTitle = ImageForgeDesign.title("Export recipe", size: 18)
        settingsTitle.alignment = .center
        settingsTitle.frame = NSRect(x: 18, y: 224, width: 224, height: 26)
        settingsPanel.addSubview(settingsTitle)
        settingsPanel.addSubview(ImageForgeDesign.accentLine(frame: NSRect(x: 107, y: 214, width: 46, height: 3)))

        addLabel("Output Folder", x: 18, y: 184, to: settingsPanel)
        outputFolderField.frame = NSRect(x: 18, y: 156, width: 150, height: 24)
        outputFolderField.isEditable = false
        outputFolderField.placeholderString = "Choose a folder"
        settingsPanel.addSubview(outputFolderField)

        let chooseFolderButton = ImageForgeDesign.secondaryButton("Choose", target: self, action: #selector(chooseOutputFolder))
        chooseFolderButton.frame = NSRect(x: 176, y: 154, width: 66, height: 28)
        settingsPanel.addSubview(chooseFolderButton)

        addLabel("Resize", x: 18, y: 118, to: settingsPanel)
        addLabel("W", x: 18, y: 91, to: settingsPanel)
        widthField.frame = NSRect(x: 42, y: 86, width: 72, height: 24)
        widthField.placeholderString = "auto"
        settingsPanel.addSubview(widthField)

        addLabel("H", x: 128, y: 91, to: settingsPanel)
        heightField.frame = NSRect(x: 152, y: 86, width: 72, height: 24)
        heightField.placeholderString = "auto"
        settingsPanel.addSubview(heightField)

        addLabel("Format", x: 18, y: 52, to: settingsPanel)
        formatPopup.frame = NSRect(x: 18, y: 22, width: 92, height: 28)
        formatPopup.addItems(withTitles: formats.map { $0.title })
        settingsPanel.addSubview(formatPopup)

        addLabel("Quality", x: 128, y: 52, to: settingsPanel)
        qualitySlider.frame = NSRect(x: 128, y: 26, width: 76, height: 20)
        qualitySlider.target = self
        qualitySlider.action = #selector(qualityChanged)
        settingsPanel.addSubview(qualitySlider)

        qualityLabel.alignment = .right
        qualityLabel.frame = NSRect(x: 206, y: 23, width: 28, height: 20)
        settingsPanel.addSubview(qualityLabel)

        metadataCheckbox.frame = NSRect(x: 500, y: 82, width: 230, height: 24)
        metadataCheckbox.state = FeatureAccess.shared.isEnabled(.metadataPreservation) ? .on : .off
        metadataCheckbox.isEnabled = FeatureAccess.shared.isEnabled(.metadataPreservation)
        contentView.addSubview(metadataCheckbox)

        progressIndicator.frame = NSRect(x: 20, y: 68, width: 745, height: 18)
        progressIndicator.minValue = 0
        progressIndicator.maxValue = 1
        progressIndicator.doubleValue = 0
        progressIndicator.isIndeterminate = false
        contentView.addSubview(progressIndicator)

        statusLabel.frame = NSRect(x: 20, y: 42, width: 500, height: 20)
        contentView.addSubview(statusLabel)

        let upgradeButton = ImageForgeDesign.secondaryButton("View Pro", target: self, action: #selector(showPaywall))
        upgradeButton.frame = NSRect(x: 500, y: 28, width: 104, height: 32)
        contentView.addSubview(upgradeButton)
        
        processButton.target = self
        processButton.action = #selector(processBatch)
        processButton.bezelStyle = .rounded
        processButton.font = NSFont.systemFont(ofSize: 14, weight: .semibold)
        if #available(macOS 10.14, *) {
            processButton.contentTintColor = ImageForgeDesign.accent
        }
        processButton.frame = NSRect(x: 620, y: 28, width: 145, height: 32)
        contentView.addSubview(processButton)
    }

    private func addLabel(_ title: String, x: CGFloat, y: CGFloat, to view: NSView) {
        let label = ImageForgeDesign.label(title, size: 12, color: ImageForgeDesign.secondaryText)
        label.frame = NSRect(x: x, y: y, width: 170, height: 20)
        view.addSubview(label)
    }

    @objc private func addImages() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.allowedFileTypes = acceptedExtensions

        if panel.runModal() == .OK {
            for url in panel.urls where !imageURLs.contains(url) {
                imageURLs.append(url)
            }

            tableView.reloadData()
            updateStatus()
        }
    }

    @objc private func removeSelectedImages() {
        let selectedRows = tableView.selectedRowIndexes
        for row in selectedRows.reversed() {
            imageURLs.remove(at: row)
        }
        tableView.reloadData()
        updateStatus()
    }

    @objc private func clearImages() {
        imageURLs.removeAll()
        tableView.reloadData()
        updateStatus()
    }

    @objc private func chooseOutputFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false

        if panel.runModal() == .OK {
            outputFolderField.stringValue = panel.url?.path ?? ""
        }
    }

    @objc private func qualityChanged() {
        qualityLabel.stringValue = String(Int(qualitySlider.doubleValue.rounded()))
    }

    @objc private func processBatch() {
        guard FeatureAccess.shared.isEnabled(.batchProcessing) else {
            presentProPrompt()
            return
        }

        guard imageURLs.isEmpty == false else {
            presentMessage("Add images before starting a batch.")
            return
        }

        guard outputFolderField.stringValue.isEmpty == false else {
            presentMessage("Choose an output folder before starting a batch.")
            return
        }

        let outputFolder = URL(fileURLWithPath: outputFolderField.stringValue, isDirectory: true)
        let format = formats[formatPopup.indexOfSelectedItem]
        let resizeMode = selectedResizeMode()
        let preserveMetadata = metadataCheckbox.state == .on && FeatureAccess.shared.isEnabled(.metadataPreservation)

        let jobs = imageURLs.map { sourceURL in
            BatchImageJob(sourceURL: sourceURL,
                          destinationURL: uniqueDestinationURL(for: sourceURL,
                                                               in: outputFolder,
                                                               extension: format.fileExtension),
                          resizeMode: resizeMode,
                          crop: BatchCropSettings(enabled: false,
                                                  originX: 0,
                                                  originY: 0,
                                                  width: 0,
                                                  height: 0,
                                                  originCorner: 0),
                          export: BatchExportSettings(formatIndex: format.imageToolsIndex,
                                                      quality: CGFloat(qualitySlider.doubleValue / 100),
                                                      preserveMetadata: preserveMetadata))
        }

        processButton.isEnabled = false
        progressIndicator.maxValue = Double(jobs.count)
        progressIndicator.doubleValue = 0
        statusLabel.stringValue = "Processing 0 of \(jobs.count)"

        ImageForgeBatchProcessor().process(jobs, progress: { [weak self] progress in
            self?.progressIndicator.doubleValue = Double(progress.completed)
            self?.statusLabel.stringValue = "Processing \(progress.completed) of \(progress.total)"
        }, completion: { [weak self] failures in
            self?.processButton.isEnabled = true
            self?.statusLabel.stringValue = failures.isEmpty ? "Batch complete" : "Batch complete with \(failures.count) issue(s)"
            self?.presentMessage(failures.isEmpty ? "Batch exported successfully." : "Some images could not be processed.")
        })
    }

    private func selectedResizeMode() -> BatchResizeMode {
        let width = CGFloat(widthField.floatValue)
        let height = CGFloat(heightField.floatValue)

        if width > 0 && height > 0 {
            return .exact(width: width, height: height)
        }

        if width > 0 {
            return .fixedWidth(width)
        }

        if height > 0 {
            return .fixedHeight(height)
        }

        return .none
    }

    private func uniqueDestinationURL(for sourceURL: URL, in outputFolder: URL, extension fileExtension: String) -> URL {
        let baseName = sourceURL.deletingPathExtension().lastPathComponent + "_forge"
        var destination = outputFolder.appendingPathComponent(baseName).appendingPathExtension(fileExtension)
        var index = 2

        while FileManager.default.fileExists(atPath: destination.path) {
            destination = outputFolder.appendingPathComponent("\(baseName)_\(index)").appendingPathExtension(fileExtension)
            index += 1
        }

        return destination
    }

    private func updateStatus() {
        statusLabel.stringValue = imageURLs.count == 1 ? "1 image ready" : "\(imageURLs.count) images ready"
    }

    private func presentProPrompt() {
        let alert = NSAlert()
        alert.messageText = "ImageForge Studio Pro"
        alert.informativeText = "Batch processing is part of Pro. Upgrade to unlock batch resize, conversion, metadata-safe exports, and production workflows."
        alert.alertStyle = .informational
        alert.addButton(withTitle: "Upgrade")
        alert.addButton(withTitle: "Not Now")
        if ( alert.runModal() == NSApplication.ModalResponse.alertFirstButtonReturn )
        {
            PaywallWindowController.show()
        }
    }
    
    @objc private func showPaywall() {
        PaywallWindowController.show()
    }

    private func presentMessage(_ message: String) {
        let alert = NSAlert()
        alert.messageText = ""
        alert.informativeText = message
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }

    func numberOfRows(in tableView: NSTableView) -> Int {
        return imageURLs.count
    }

    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let identifier = NSUserInterfaceItemIdentifier("BatchImageCell")
        let cell = tableView.makeView(withIdentifier: identifier, owner: self) as? NSTableCellView ?? NSTableCellView()
        cell.identifier = identifier

        if cell.textField == nil {
            let textField = NSTextField(labelWithString: "")
            textField.frame = NSRect(x: 6, y: 0, width: 430, height: 20)
            textField.autoresizingMask = [.width]
            textField.textColor = ImageForgeDesign.text
            textField.font = NSFont.systemFont(ofSize: 13, weight: .regular)
            cell.textField = textField
            cell.addSubview(textField)
        }

        cell.textField?.stringValue = imageURLs[row].lastPathComponent
        cell.textField?.textColor = ImageForgeDesign.text
        return cell
    }
}
