//
//  CustomImageView.swift
//  ImageForge Studio
//
//  Created by Alexandru Pondriche on 12/08/2017.
//  Copyright © 2017 Cezar Popescu. All rights reserved.
//

import Cocoa


//==================================================================
// CustomImageView
//==================================================================

class CustomImageView: NSImageView
{
    let acceptedTypes = ["jpg","jpeg","jpe","jp2","jpx","png","tiff","tif","gif","bmp","heif","heic"]
    
    //------------------------------------------------------------------
    // drawRect
    //------------------------------------------------------------------
    
    override func draw(_ dirtyRect: NSRect)
    {
        super.draw(dirtyRect)
    }
    
    
    //------------------------------------------------------------------
    // draggingEntered
    //------------------------------------------------------------------
    
    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation
    {
        return NSDragOperation.copy
    }
    
    
    //------------------------------------------------------------------
    // draggingUpdated
    //------------------------------------------------------------------
    
    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation
    {
        return NSDragOperation.copy
    }
    
    
    //------------------------------------------------------------------
    // prepareForDragOperation
    //------------------------------------------------------------------
    
    override func prepareForDragOperation(_ sender: NSDraggingInfo) -> Bool
    {
        return true
    }
    
    
    //------------------------------------------------------------------
    // performDragOperation
    //------------------------------------------------------------------
    
    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool
    {
        let pBoard: NSPasteboard = sender.draggingPasteboard

        let url = NSURL(from: pBoard)
        
        if ( self.image?.size != NSSize.zero )
        {
            let alert: NSAlert = NSAlert()
            alert.messageText = ""
            alert.informativeText = "All unsaved changes will be lost. Are you sure you want to add a new image?"
            alert.alertStyle = NSAlert.Style.warning
            alert.addButton(withTitle: "Yes")
            alert.addButton(withTitle: "No")
            let res = alert.runModal()
            
            if res == NSApplication.ModalResponse.alertSecondButtonReturn
            {
                return false
            }
        }
        
        if ( acceptedTypes.contains((url?.pathExtension?.lowercased())!) )
        {
            let tempImage = NSImage(contentsOf: url! as URL)
            
            if ( tempImage != nil )
            {
                var userInfo = [String:String]()
                userInfo["path"] = url?.path
                
                NotificationCenter.default.post(name: Notification.Name(rawValue: "DragPerformed"), object: nil, userInfo: userInfo)
                
                return true
            }
        }
        return false
    }
}

// Helper function inserted by Swift 4.2 migrator.
fileprivate func convertFromOptionalNSPasteboardPasteboardTypeArray(_ input: [NSPasteboard.PasteboardType]?) -> [String]? {
	guard let input = input else { return nil }
	return input.map { key in key.rawValue }
}
