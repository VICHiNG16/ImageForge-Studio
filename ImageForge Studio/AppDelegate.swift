//
//  AppDelegate.swift
//  ImageForge Studio
//
//  Created by Cezar Popescu on 17/07/16.
//  Copyright © 2016 Cezar Popescu. All rights reserved.
//

import Cocoa

private let studioEditorMinimumContentSize = NSSize(width: 980, height: 580)


private func StudioEditorCenteredFrame(for window: NSWindow) -> NSRect
{
    let frameSize = window.frameRect(forContentRect: NSRect(origin: .zero, size: studioEditorMinimumContentSize)).size
    let screenFrame = window.screen?.visibleFrame ?? NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: frameSize.width, height: frameSize.height)
    let width = min(frameSize.width, screenFrame.width)
    let height = min(frameSize.height, screenFrame.height)
    let x = screenFrame.midX - width / 2
    let y = screenFrame.midY - height / 2

    return NSRect(x: x, y: y, width: width, height: height)
}


private func NormalizeStudioEditorWindow(_ window: NSWindow)
{
    let maximumContentSize = NSSize(width: 3200, height: 2200)
    NSLog("IF DEBUG normalize editor window #%d before frame=%@ content=%@", window.windowNumber, NSStringFromRect(window.frame), NSStringFromSize(window.contentView?.bounds.size ?? .zero))
    if let viewController = window.contentViewController
    {
        viewController.preferredContentSize = studioEditorMinimumContentSize
        if ( viewController.view.frame.width < studioEditorMinimumContentSize.width || viewController.view.frame.height < studioEditorMinimumContentSize.height )
        {
            viewController.view.setFrameSize(studioEditorMinimumContentSize)
        }
    }
    window.isRestorable = false
    window.minSize = studioEditorMinimumContentSize
    window.contentMinSize = studioEditorMinimumContentSize
    window.maxSize = maximumContentSize
    window.contentMaxSize = maximumContentSize
    window.setFrame(StudioEditorCenteredFrame(for: window), display: true, animate: false)
    NSLog("IF DEBUG normalize editor window #%d after frame=%@ content=%@", window.windowNumber, NSStringFromRect(window.frame), NSStringFromSize(window.contentView?.bounds.size ?? .zero))
}


class StudioEditorWindowController: NSWindowController
{
    override func windowDidLoad()
    {
        super.windowDidLoad()
        ScheduleEditorNormalization()
    }

    override func showWindow(_ sender: Any?)
    {
        super.showWindow(sender)
        ScheduleEditorNormalization()
    }

    private func ScheduleEditorNormalization()
    {
        guard let window = self.window else {
            return
        }

        NSLog("IF DEBUG schedule editor normalization window #%d", window.windowNumber)
        NormalizeStudioEditorWindow(window)
        DispatchQueue.main.async {
            NormalizeStudioEditorWindow(window)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            NormalizeStudioEditorWindow(window)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            NormalizeStudioEditorWindow(window)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            NormalizeStudioEditorWindow(window)
        }
    }
}


@NSApplicationMain
class AppDelegate: NSObject, NSApplicationDelegate {

    private var batchWindowController: BatchWindowController?


    func applicationDidFinishLaunching(_ aNotification: Notification) {
        InstallImageForgeMenuItems()
        StudioHomeWindowController.show()
        DispatchQueue.main.async {
            self.NormalizeExistingEditorWindows()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.NormalizeExistingEditorWindows()
        }
        
        if #available(macOS 12.0, *) {
            Task {
                await SubscriptionStore.shared.start()
            }
        }
    }

    func applicationWillTerminate(_ aNotification: Notification) {
        // Insert code here to tear down your application
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
    
    //------------------------------------------------------------------
    // InstallImageForgeMenuItems
    //------------------------------------------------------------------
    
    func InstallImageForgeMenuItems()
    {
        guard let fileMenu = NSApplication.shared.mainMenu?.item(withTitle: "File")?.submenu else {
            return
        }
        
        if ( fileMenu.items.contains(where: { $0.action == #selector(AppDelegate.OnOpenBatchWorkspace(_:)) }) )
        {
            return
        }
        
        let homeItem = NSMenuItem(title: "Studio Home",
                                  action: #selector(AppDelegate.OnOpenStudioHome(_:)),
                                  keyEquivalent: "0")
        homeItem.keyEquivalentModifierMask = [.command]
        homeItem.target = self
        fileMenu.insertItem(homeItem, at: 0)
        
        let editorItem = NSMenuItem(title: "Open Editor",
                                    action: #selector(AppDelegate.OnOpenImageEditor(_:)),
                                    keyEquivalent: "1")
        editorItem.keyEquivalentModifierMask = [.command]
        editorItem.target = self
        fileMenu.insertItem(editorItem, at: 1)
        
        let upgradeItem = NSMenuItem(title: "Upgrade to Pro...",
                                     action: #selector(AppDelegate.OnUpgradeToPro(_:)),
                                     keyEquivalent: "u")
        upgradeItem.keyEquivalentModifierMask = [.command, .shift]
        upgradeItem.target = self
        fileMenu.insertItem(upgradeItem, at: 2)
        
        fileMenu.insertItem(NSMenuItem.separator(), at: 3)
        fileMenu.addItem(NSMenuItem.separator())
        
        let batchItem = NSMenuItem(title: "Batch Workspace...",
                                   action: #selector(AppDelegate.OnOpenBatchWorkspace(_:)),
                                   keyEquivalent: "b")
        batchItem.keyEquivalentModifierMask = [.command, .shift]
        batchItem.target = self
        fileMenu.addItem(batchItem)
    }
    
    
    //------------------------------------------------------------------
    // OnOpenStudioHome
    //------------------------------------------------------------------
    
    @IBAction func OnOpenStudioHome(_ sender: AnyObject)
    {
        StudioHomeWindowController.show()
    }
    
    
    //------------------------------------------------------------------
    // OnOpenImageEditor
    //------------------------------------------------------------------
    
    @IBAction func OnOpenImageEditor(_ sender: AnyObject)
    {
        for window in NSApplication.shared.windows
        {
            if ( window.title == "ImageForge Studio" )
            {
                NormalizeEditorWindow(window)
                window.makeKeyAndOrderFront(self)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.NormalizeEditorWindow(window)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    self.NormalizeEditorWindow(window)
                }
                return
            }
        }
    }


    //------------------------------------------------------------------
    // NormalizeExistingEditorWindows
    //------------------------------------------------------------------

    private func NormalizeExistingEditorWindows()
    {
        for window in NSApplication.shared.windows where window.title == "ImageForge Studio"
        {
            NormalizeEditorWindow(window)
        }
    }


    //------------------------------------------------------------------
    // NormalizeEditorWindow
    //------------------------------------------------------------------

    private func NormalizeEditorWindow(_ window: NSWindow)
    {
        NormalizeStudioEditorWindow(window)
    }
    
    
    //------------------------------------------------------------------
    // OnUpgradeToPro
    //------------------------------------------------------------------
    
    @IBAction func OnUpgradeToPro(_ sender: AnyObject)
    {
        PaywallWindowController.show()
    }
    
    
    //------------------------------------------------------------------
    // OnOpenBatchWorkspace
    //------------------------------------------------------------------
    
    @IBAction func OnOpenBatchWorkspace(_ sender: AnyObject)
    {
        if ( batchWindowController == nil )
        {
            batchWindowController = BatchWindowController()
        }
        
        batchWindowController?.showWindow(self)
        batchWindowController?.window?.center()
        batchWindowController?.window?.makeKeyAndOrderFront(self)
    }
    
    //------------------------------------------------------------------
    // application
    //------------------------------------------------------------------
    
    func application(_ application: NSApplication, open urls: [URL])
    {
        var userInfo : [Int : [URL]] = [:]
        userInfo[0] = urls
        NotificationCenter.default.post(name: Notification.Name(rawValue: "openWith"), object: nil, userInfo: userInfo)
    }
}
