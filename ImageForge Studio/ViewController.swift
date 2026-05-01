//
//  ViewController.swift
//  ImageForge Studio
//
//  Created by Cezar Popescu on 17/07/16.
//  Copyright © 2016 Cezar Popescu. All rights reserved.
//

import Cocoa
import QuartzCore


class StudioEditorRootView: NSView
{
    override var intrinsicContentSize: NSSize
    {
        return NSSize(width: 980, height: 580)
    }

    override var fittingSize: NSSize
    {
        let proposedSize = super.fittingSize
        return NSSize(width: max(980, proposedSize.width),
                      height: max(580, proposedSize.height))
    }
}


//==================================================================
// ViewController
//==================================================================

class ViewController: NSViewController, NSWindowDelegate, NSTabViewDelegate
{
    var stateImagesPath: [String] = []
    var numberOfStates = 50
    var currenState = -1
    var needToSaveState = true
    
    var originalImagePath = String()
    var originalImageName = String()
    var originalImageSize = NSSize()
    var currentImage = NSImage()
    var updating = false
    var selectionChanged = false
    var logo = NSImage()
    var timerPreview: Timer!
    
    var currentProfilePath = String()
    var rateMessageShown = false
    var suppressProPrompt = false
    var editorSizeConstraintsInstalled = false
    
    var lastSelectedTab = 0
    var initialVal = initialValues.init()
    
    @IBOutlet weak var tabView: NSTabView!
    @IBOutlet weak var boxImage: NSBox!
    @IBOutlet weak var customViewImage: NSView!
    @IBOutlet weak var imageView: CustomImageView!
    @IBOutlet weak var progressIndicator: NSProgressIndicator!
    @IBOutlet weak var buttonZoomIn: NSButton!
    @IBOutlet weak var buttonZoomOut: NSButton!
    @IBOutlet weak var buttonResetZoom: NSButton!
    @IBOutlet weak var buttonSelectImage: NSButton!
    @IBOutlet weak var buttonSaveImage: NSButton!
    @IBOutlet weak var checkKeepExifInfo: NSButton!
    
    @IBOutlet weak var sliderBrightness: NSSlider!
    @IBOutlet weak var sliderExposure: NSSlider!
    @IBOutlet weak var sliderContrast: NSSlider!
    @IBOutlet weak var sliderSaturation: NSSlider!
    @IBOutlet weak var sliderGamma: NSSlider!
    @IBOutlet weak var sliderRed: NSSlider!
    @IBOutlet weak var sliderGreen: NSSlider!
    @IBOutlet weak var sliderBlue: NSSlider!
    @IBOutlet weak var sliderHue: NSSlider!
    
    @IBOutlet weak var checkTextWatermark: NSButton!
    @IBOutlet weak var textFieldText: NSTextField!
    @IBOutlet weak var colorWellTextColor: NSColorWell!
    @IBOutlet weak var comboTextFontType: NSPopUpButton!
    @IBOutlet weak var textFieldTextFontSize: NSTextField!
    @IBOutlet weak var stepperTextFontSize: NSStepper!
    @IBOutlet weak var textFieldTextOpacity: NSTextField!
    @IBOutlet weak var stepperTextOpacity: NSStepper!
    @IBOutlet weak var checkTextShadow: NSButton!
    @IBOutlet weak var comboTextPosition: NSPopUpButton!
    @IBOutlet weak var checkTextStroke: NSButton!
    @IBOutlet weak var textFieldTextXOffset: NSTextField!
    @IBOutlet weak var stepperTextXOffset: NSStepper!
    @IBOutlet weak var textFieldTextYOffset: NSTextField!
    @IBOutlet weak var stepperTextYOffset: NSStepper!
    @IBOutlet weak var checkImageWatermark: NSButton!
    @IBOutlet weak var textFieldImage: NSTextField!
    @IBOutlet weak var buttonSelectLogo: NSButton!
    @IBOutlet weak var textFieldImageScale: NSTextField!
    @IBOutlet weak var stepperImageScale: NSStepper!
    @IBOutlet weak var textFieldImageOpacity: NSTextField!
    @IBOutlet weak var stepperImageOpacity: NSStepper!
    @IBOutlet weak var comboImagePosition: NSPopUpButton!
    @IBOutlet weak var textFieldImageXOffset: NSTextField!
    @IBOutlet weak var stepperImageXOffset: NSStepper!
    @IBOutlet weak var textFieldImageYOffset: NSTextField!
    @IBOutlet weak var stepperImageYOffset: NSStepper!
    
    @IBOutlet weak var checkBlackWhite: NSButton!
    @IBOutlet weak var comboBlackAndWhite: NSPopUpButton!
    @IBOutlet weak var checkColor: NSButton!
    @IBOutlet weak var comboColor: NSPopUpButton!
    @IBOutlet weak var checkSepia: NSButton!
    @IBOutlet weak var sliderSepiaIntensity: NSSlider!
    @IBOutlet weak var checkCartoon: NSButton!
    @IBOutlet weak var sliderCartoonBlur: NSSlider!
    @IBOutlet weak var sliderCartoonThreshold: NSSlider!
    @IBOutlet weak var sliderCartoonQuantization: NSSlider!
    @IBOutlet weak var checkOilPainting: NSButton!
    @IBOutlet weak var sliderOilPaintingIntensity: NSSlider!
    @IBOutlet weak var checkVignette: NSButton!
    @IBOutlet weak var sliderVignetteRadius: NSSlider!
    @IBOutlet weak var checkPixellate: NSButton!
    @IBOutlet weak var sliderPixellatePixelSize: NSSlider!
    @IBOutlet weak var checkHalftone: NSButton!
    @IBOutlet weak var sliderHalftoneDotSize: NSSlider!
    @IBOutlet weak var checkPolkaDot: NSButton!
    @IBOutlet weak var sliderPolkaDot: NSSlider!
    
    @IBOutlet weak var checkBlur: NSButton!
    @IBOutlet weak var sliderBlurIntensity: NSSlider!
    @IBOutlet weak var checkCircleBlur: NSButton!
    @IBOutlet weak var sliderCircleBlurIntensity: NSSlider!
    @IBOutlet weak var sliderCircleBlurRadius: NSSlider!
    @IBOutlet weak var checkFocusBlur: NSButton!
    @IBOutlet weak var sliderFocusBlurIntensity: NSSlider!
    @IBOutlet weak var sliderFocusBlurRadius: NSSlider!
    @IBOutlet weak var sliderFocusBlurEdge: NSSlider!
    @IBOutlet weak var checkMotionBlur: NSButton!
    @IBOutlet weak var sliderMotionBlurIntensity: NSSlider!
    @IBOutlet weak var sliderMotionBlurAngle: NSSlider!
    @IBOutlet weak var checkZoomBlur: NSButton!
    @IBOutlet weak var sliderZoomBlurIntensity: NSSlider!
    @IBOutlet weak var textFieldCircleBlurCenterX: NSTextField!
    @IBOutlet weak var stepperCircleBlurCenterX: NSStepper!
    @IBOutlet weak var textFieldCircleBlurCenterY: NSTextField!
    @IBOutlet weak var stepperCircleBlurCenterY: NSStepper!
    @IBOutlet weak var textFieldFocusBlurCenterX: NSTextField!
    @IBOutlet weak var stepperFocusBlurCenterX: NSStepper!
    @IBOutlet weak var textFieldFocusBlurCenterY: NSTextField!
    @IBOutlet weak var stepperFocusBlurCenterY: NSStepper!
    @IBOutlet weak var textFieldFocusBlurAspect: NSTextField!
    @IBOutlet weak var stepperFocusBlurAspect: NSStepper!
    
    @IBOutlet weak var radioAutoCrop: NSButton!
    @IBOutlet weak var comboAutoCropFormat: NSPopUpButton!
    @IBOutlet weak var radioCustomCrop: NSButton!
    @IBOutlet weak var comboOriginCorner: NSPopUpButton!
    @IBOutlet weak var radioCustomCropPixels: NSButton!
    @IBOutlet weak var textFieldCustomCropPixelsOriginX: NSTextField!
    @IBOutlet weak var textFieldCustomCropPixelsOriginY: NSTextField!
    @IBOutlet weak var textFieldCustomCropPixelsWidth: NSTextField!
    @IBOutlet weak var textFieldCustomCropPixelsHeight: NSTextField!
    @IBOutlet weak var radioCustomCropPercents: NSButton!
    @IBOutlet weak var textFieldCustomCropPercentsOriginX: NSTextField!
    @IBOutlet weak var stepperCustomCropPercentsOriginX: NSStepper!
    @IBOutlet weak var textFieldCustomCropPercentsOriginY: NSTextField!
    @IBOutlet weak var stepperCustomCropPercentsOriginY: NSStepper!
    @IBOutlet weak var textFieldCustomCropPercentsWidth: NSTextField!
    @IBOutlet weak var stepperCustomCropPercentsWidth: NSStepper!
    @IBOutlet weak var textFieldCustomCropPercentsHeight: NSTextField!
    @IBOutlet weak var stepperCustomCropPercentsHeight: NSStepper!
    @IBOutlet weak var checkCropPreview: NSButton!
    @IBOutlet weak var buttonCropReset: NSButton!
    
    @IBOutlet weak var check3DTransform: NSButton!
    @IBOutlet weak var textField3DTransformM11: NSTextField!
    @IBOutlet weak var textField3DTransformM12: NSTextField!
    @IBOutlet weak var textField3DTransformM13: NSTextField!
    @IBOutlet weak var textField3DTransformM14: NSTextField!
    @IBOutlet weak var textField3DTransformM21: NSTextField!
    @IBOutlet weak var textField3DTransformM22: NSTextField!
    @IBOutlet weak var textField3DTransformM23: NSTextField!
    @IBOutlet weak var textField3DTransformM24: NSTextField!
    @IBOutlet weak var textField3DTransformM31: NSTextField!
    @IBOutlet weak var textField3DTransformM32: NSTextField!
    @IBOutlet weak var textField3DTransformM33: NSTextField!
    @IBOutlet weak var textField3DTransformM34: NSTextField!
    @IBOutlet weak var textField3DTransformM41: NSTextField!
    @IBOutlet weak var textField3DTransformM42: NSTextField!
    @IBOutlet weak var textField3DTransformM43: NSTextField!
    @IBOutlet weak var textField3DTransformM44: NSTextField!
    @IBOutlet weak var stepper3DTransformM11: NSStepper!
    @IBOutlet weak var stepper3DTransformM12: NSStepper!
    @IBOutlet weak var stepper3DTransformM13: NSStepper!
    @IBOutlet weak var stepper3DTransformM14: NSStepper!
    @IBOutlet weak var stepper3DTransformM21: NSStepper!
    @IBOutlet weak var stepper3DTransformM22: NSStepper!
    @IBOutlet weak var stepper3DTransformM23: NSStepper!
    @IBOutlet weak var stepper3DTransformM24: NSStepper!
    @IBOutlet weak var stepper3DTransformM31: NSStepper!
    @IBOutlet weak var stepper3DTransformM32: NSStepper!
    @IBOutlet weak var stepper3DTransformM33: NSStepper!
    @IBOutlet weak var stepper3DTransformM34: NSStepper!
    @IBOutlet weak var stepper3DTransformM41: NSStepper!
    @IBOutlet weak var stepper3DTransformM42: NSStepper!
    @IBOutlet weak var stepper3DTransformM43: NSStepper!
    @IBOutlet weak var stepper3DTransformM44: NSStepper!
    @IBOutlet weak var checkSwirl: NSButton!
    @IBOutlet weak var sliderSwirlRadius: NSSlider!
    @IBOutlet weak var sliderSwirlAngle: NSSlider!
    @IBOutlet weak var checkGlassSphere: NSButton!
    @IBOutlet weak var sliderGlassSphereRadius: NSSlider!
    @IBOutlet weak var sliderGlassSphereRefraction: NSSlider!
    @IBOutlet weak var checkRotate: NSButton!
    @IBOutlet weak var sliderRotateAngle: NSSlider!
    
    @IBOutlet weak var buttonResetAdjustments: NSButton!
    @IBOutlet weak var buttonResetSepia: NSButton!
    @IBOutlet weak var buttonResetCartoon: NSButton!
    @IBOutlet weak var buttonResetOilPainting: NSButton!
    @IBOutlet weak var buttonResetVignette: NSButton!
    @IBOutlet weak var buttonResetPixelate: NSButton!
    @IBOutlet weak var buttonResetHalftone: NSButton!
    @IBOutlet weak var buttonResetBlur: NSButton!
    @IBOutlet weak var buttonResetCircleBlur: NSButton!
    @IBOutlet weak var buttonResetFocusBlur: NSButton!
    @IBOutlet weak var buttonResetMotionBlur: NSButton!
    @IBOutlet weak var buttonResetZoomBlur: NSButton!
    @IBOutlet weak var buttonReset3DTransform: NSButton!
    @IBOutlet weak var buttonResetRotate: NSButton!
    @IBOutlet weak var buttonResetSwirl: NSButton!
    @IBOutlet weak var buttonResetGlassSphere: NSButton!
    @IBOutlet weak var buttonResetTextWatermark: NSButton!
    @IBOutlet weak var buttonResetImageWatermark: NSButton!
    
    @IBOutlet weak var comboFormat: NSPopUpButton!
    @IBOutlet weak var sliderQuality: NSSlider!
    @IBOutlet weak var labelQuality: NSTextField!
    @IBOutlet weak var textFieldWidth: NSTextField!
    @IBOutlet weak var textFieldHeight: NSTextField!
    @IBOutlet weak var checkKeepAspect: NSButton!
    
    
    //------------------------------------------------------------------
    // viewDidLoad
    //------------------------------------------------------------------
    
    override func viewDidLoad()
    {
        super.viewDidLoad()
        self.preferredContentSize = NSSize(width: 980, height: 580)
        self.view.setFrameSize(NSSize(width: 980, height: 580))
        InstallEditorMinimumSizeConstraints()
        self.view.wantsLayer = true
        tabView.delegate = self
        
        comboTextFontType.removeAllItems()
        comboTextFontType.addItem(withTitle: "American Typewriter")
        comboTextFontType.addItem(withTitle: "Arial")
        comboTextFontType.addItem(withTitle: "Chalkduster")
        comboTextFontType.addItem(withTitle: "Comic Sans MS")
        comboTextFontType.addItem(withTitle: "Copperplate")
        comboTextFontType.addItem(withTitle: "Didot")
        comboTextFontType.addItem(withTitle: "Futura")
        comboTextFontType.addItem(withTitle: "Geneva")
        comboTextFontType.addItem(withTitle: "Georgia")
        comboTextFontType.addItem(withTitle: "Gill Sans")
        comboTextFontType.addItem(withTitle: "Helvetica")
        comboTextFontType.addItem(withTitle: "Impact")
        comboTextFontType.addItem(withTitle: "Marker Felt")
        comboTextFontType.addItem(withTitle: "Monaco")
        comboTextFontType.addItem(withTitle: "Optima")
        comboTextFontType.addItem(withTitle: "Papyrus")
        comboTextFontType.addItem(withTitle: "Skia")
        comboTextFontType.addItem(withTitle: "Times New Roman")
        comboTextFontType.addItem(withTitle: "Trebuchet MS")
        comboTextFontType.addItem(withTitle: "Verdana")
        comboTextFontType.addItem(withTitle: "Segoe UI")
        
        comboTextPosition.removeAllItems()
        comboTextPosition.addItem(withTitle: "Bottom Left")
        comboTextPosition.addItem(withTitle: "Bottom Right")
        comboTextPosition.addItem(withTitle: "Top Left")
        comboTextPosition.addItem(withTitle: "Top Right")
        comboTextPosition.addItem(withTitle: "Center")
        
        comboImagePosition.removeAllItems()
        comboImagePosition.addItem(withTitle: "Bottom Left")
        comboImagePosition.addItem(withTitle: "Bottom Right")
        comboImagePosition.addItem(withTitle: "Top Left")
        comboImagePosition.addItem(withTitle: "Top Right")
        comboImagePosition.addItem(withTitle: "Center")
        
        comboBlackAndWhite.removeAllItems()
        comboBlackAndWhite.addItem(withTitle: "Mono")
        comboBlackAndWhite.addItem(withTitle: "Noir")
        comboBlackAndWhite.addItem(withTitle: "Tonal")
        comboBlackAndWhite.selectItem(at: 0)
        
        comboColor.removeAllItems()
        comboColor.addItem(withTitle: "Chrome")
        comboColor.addItem(withTitle: "Fade")
        comboColor.addItem(withTitle: "Instant")
        comboColor.addItem(withTitle: "Process")
        comboColor.addItem(withTitle: "Transfer")
        comboColor.selectItem(at: 0)
        
        buttonZoomIn.alphaValue = 0.8
        buttonZoomOut.alphaValue = 0.8
        buttonResetZoom.alphaValue = 0.8
        
        sliderVignetteRadius.minValue = -0.25
        sliderVignetteRadius.maxValue = 0.25
        sliderPixellatePixelSize.minValue = 0
        sliderPixellatePixelSize.maxValue = 0.20
        sliderHalftoneDotSize.minValue = 0
        sliderHalftoneDotSize.maxValue = 0.20
        
        stepper3DTransformM11.increment = 0.01
        stepper3DTransformM12.increment = 0.01
        stepper3DTransformM13.increment = 0.01
        stepper3DTransformM14.increment = 0.01
        stepper3DTransformM21.increment = 0.01
        stepper3DTransformM22.increment = 0.01
        stepper3DTransformM23.increment = 0.01
        stepper3DTransformM24.increment = 0.01
        stepper3DTransformM31.increment = 0.01
        stepper3DTransformM32.increment = 0.01
        stepper3DTransformM33.increment = 0.01
        stepper3DTransformM34.increment = 0.01
        stepper3DTransformM41.increment = 0.01
        stepper3DTransformM42.increment = 0.01
        stepper3DTransformM43.increment = 0.01
        stepper3DTransformM44.increment = 0.01
        
        comboFormat.removeAllItems()
        comboFormat.addItem(withTitle: "JPG")
        comboFormat.addItem(withTitle: "JPEG")
        comboFormat.addItem(withTitle: "JPE")
        comboFormat.addItem(withTitle: "JP2")
        comboFormat.addItem(withTitle: "JPX")
        comboFormat.addItem(withTitle: "PNG")
        comboFormat.addItem(withTitle: "TIFF")
        comboFormat.addItem(withTitle: "TIF")
        comboFormat.addItem(withTitle: "GIF")
        comboFormat.addItem(withTitle: "BMP")
        comboFormat.addItem(withTitle: "HEIF")
        comboFormat.addItem(withTitle: "HEIC")
        
        comboAutoCropFormat.removeAllItems()
        comboAutoCropFormat.addItem(withTitle: "1:1")
        comboAutoCropFormat.addItem(withTitle: "4:3")
        comboAutoCropFormat.addItem(withTitle: "3:2")
        comboAutoCropFormat.addItem(withTitle: "16:9")
        comboAutoCropFormat.addItem(withTitle: "16:10")
        
        comboOriginCorner.removeAllItems()
        comboOriginCorner.addItem(withTitle: "Bottom Left")
        comboOriginCorner.addItem(withTitle: "Bottom Right")
        comboOriginCorner.addItem(withTitle: "Top Left")
        comboOriginCorner.addItem(withTitle: "Top Right")
        
        checkKeepExifInfo.toolTip = "Keep the EXIF information and creation date of the original image"
        
        ResetInterface()
        ApplyFeatureAccessToInterface()
        ApplyStudioEditorChrome()
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(ViewController.OnEntitlementsChanged),
                                               name: .imageForgeEntitlementsDidChange,
                                               object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(ViewController.DragPerformed(_:)),
                                               name: NSNotification.Name(rawValue: "DragPerformed"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ViewController.openData(_:)),
                                               name: NSNotification.Name(rawValue: "openWith"), object: nil)
    }


    //------------------------------------------------------------------
    // viewDidAppear
    //------------------------------------------------------------------

    override func viewDidAppear()
    {
        super.viewDidAppear()
        EnsureEditorWindowSize()
        DispatchQueue.main.async { [weak self] in
            self?.EnsureEditorWindowSize()
            self?.view.needsLayout = true
            self?.view.layoutSubtreeIfNeeded()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            self?.EnsureEditorWindowSize()
            self?.view.needsLayout = true
            self?.view.layoutSubtreeIfNeeded()
        }
        ApplyStudioEditorChrome()
        UpdatePreviewEmptyState()
    }


    //------------------------------------------------------------------
    // viewDidLayout
    //------------------------------------------------------------------

    override func viewDidLayout()
    {
        super.viewDidLayout()
        UpdatePreviewCanvasLayers()
        LayoutPreviewToolbar()
        LayoutEditorActionPanel()
    }


    //------------------------------------------------------------------
    // ApplyStudioEditorChrome
    //------------------------------------------------------------------

    func ApplyStudioEditorChrome()
    {
        ImageForgeDesign.configure(window: self.view.window)
        EnsureEditorWindowSize()

        self.view.wantsLayer = true
        self.view.layer?.backgroundColor = ImageForgeDesign.ink.cgColor

        tabView.wantsLayer = true
        tabView.layer?.backgroundColor = ImageForgeDesign.panel.cgColor
        tabView.layer?.cornerRadius = 8
        tabView.layer?.borderColor = ImageForgeDesign.stroke.cgColor
        tabView.layer?.borderWidth = 1

        boxImage.boxType = .custom
        boxImage.borderType = .lineBorder
        boxImage.fillColor = ImageForgeDesign.panel
        boxImage.borderColor = ImageForgeDesign.stroke
        boxImage.wantsLayer = true
        boxImage.layer?.cornerRadius = 8
        boxImage.layer?.borderColor = ImageForgeDesign.stroke.cgColor
        boxImage.layer?.borderWidth = 1
        boxImage.shadow = ImageForgeDesign.shadow(18, opacity: 0.24)

        customViewImage.wantsLayer = true
        customViewImage.layer?.backgroundColor = ImageForgeDesign.previewInk.cgColor
        customViewImage.layer?.cornerRadius = 6
        customViewImage.layer?.borderColor = ImageForgeDesign.stroke.withAlphaComponent(0.55).cgColor
        customViewImage.layer?.borderWidth = 1
        customViewImage.layer?.masksToBounds = true

        imageView.wantsLayer = true
        imageView.layer?.cornerRadius = 4
        imageView.layer?.masksToBounds = true
        imageView.imageScaling = .scaleProportionallyUpOrDown

        buttonSelectImage.font = NSFont.systemFont(ofSize: 13, weight: .semibold)
        buttonSaveImage.font = NSFont.systemFont(ofSize: 13, weight: .semibold)

        if #available(macOS 10.14, *) {
            buttonSelectImage.contentTintColor = ImageForgeDesign.secondaryText
            buttonSaveImage.contentTintColor = ImageForgeDesign.accent
            buttonZoomIn.contentTintColor = ImageForgeDesign.text
            buttonZoomOut.contentTintColor = ImageForgeDesign.text
            buttonResetZoom.contentTintColor = ImageForgeDesign.text
        }

        StyleEditorControls(in: self.view)
        InstallPreviewToolbar()
        InstallEditorActionPanel()
        InstallWatermarkPanelRedesign()
        EnsurePreviewCanvasLayers()
        EnsurePreviewPlaceholder()
        UpdatePreviewEmptyState()
    }


    //------------------------------------------------------------------
    // EnsureEditorWindowSize
    //------------------------------------------------------------------

    func EnsureEditorWindowSize()
    {
        guard let window = self.view.window else {
            return
        }

        let minimumSize = NSSize(width: 980, height: 580)
        let maximumSize = NSSize(width: 3200, height: 2200)
        InstallEditorMinimumSizeConstraints()
        self.preferredContentSize = minimumSize
        if ( self.view.frame.width < minimumSize.width || self.view.frame.height < minimumSize.height )
        {
            self.view.setFrameSize(minimumSize)
        }
        window.delegate = self
        window.isRestorable = false
        window.minSize = minimumSize
        window.contentMinSize = minimumSize
        window.maxSize = maximumSize
        window.contentMaxSize = maximumSize

        NSLog("IF DEBUG view controller ensure window #%d before frame=%@ content=%@", window.windowNumber, NSStringFromRect(window.frame), NSStringFromSize(window.contentView?.bounds.size ?? .zero))
        window.setFrame(CenteredEditorFrame(for: window, minimumSize: minimumSize), display: true, animate: false)
        NSLog("IF DEBUG view controller ensure window #%d after frame=%@ content=%@", window.windowNumber, NSStringFromRect(window.frame), NSStringFromSize(window.contentView?.bounds.size ?? .zero))
    }


    //------------------------------------------------------------------
    // InstallEditorMinimumSizeConstraints
    //------------------------------------------------------------------

    func InstallEditorMinimumSizeConstraints()
    {
        if ( editorSizeConstraintsInstalled )
        {
            return
        }

        self.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            self.view.widthAnchor.constraint(greaterThanOrEqualToConstant: 980),
            self.view.heightAnchor.constraint(greaterThanOrEqualToConstant: 580)
        ])
        editorSizeConstraintsInstalled = true
    }


    //------------------------------------------------------------------
    // CenteredEditorFrame
    //------------------------------------------------------------------

    func CenteredEditorFrame(for window: NSWindow, minimumSize: NSSize) -> NSRect
    {
        let frameSize = window.frameRect(forContentRect: NSRect(origin: .zero, size: minimumSize)).size
        let screenFrame = window.screen?.visibleFrame ?? NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: frameSize.width, height: frameSize.height)
        let width = min(frameSize.width, screenFrame.width)
        let height = min(frameSize.height, screenFrame.height)
        let x = screenFrame.midX - width / 2
        let y = screenFrame.midY - height / 2

        return NSRect(x: x, y: y, width: width, height: height)
    }


    //------------------------------------------------------------------
    // StyleEditorControls
    //------------------------------------------------------------------

    func StyleEditorControls(in rootView: NSView)
    {
        for subview in rootView.subviews
        {
            if let textField = subview as? NSTextField,
               textField.isEditable == false,
               textField.isBordered == false
            {
                textField.textColor = ImageForgeDesign.secondaryText
            }

            if let button = subview as? NSButton
            {
                if button.bezelStyle == .smallSquare
                {
                    button.wantsLayer = true
                    button.layer?.backgroundColor = ImageForgeDesign.panelRaised.withAlphaComponent(0.92).cgColor
                    button.layer?.cornerRadius = 5
                    button.alphaValue = 0.96
                }
                else if button.bezelStyle == .rounded
                {
                    button.font = NSFont.systemFont(ofSize: 13, weight: .medium)
                }
            }

            if let popup = subview as? NSPopUpButton
            {
                popup.font = NSFont.systemFont(ofSize: 13, weight: .medium)
            }

            StyleEditorControls(in: subview)
        }
    }


    //------------------------------------------------------------------
    // DisableAutoLayout
    //------------------------------------------------------------------

    func DisableAutoLayout(for targetViews: [NSView], in rootView: NSView)
    {
        for view in targetViews
        {
            view.translatesAutoresizingMaskIntoConstraints = true
        }

        DisableConstraintsTouching(targetViews, in: rootView)
    }


    func DisableConstraintsTouching(_ targetViews: [NSView], in rootView: NSView)
    {
        let constraints = rootView.constraints.filter { constraint in
            for targetView in targetViews
            {
                if ( constraint.firstItem as? NSView === targetView || constraint.secondItem as? NSView === targetView )
                {
                    return true
                }
            }

            return false
        }

        NSLayoutConstraint.deactivate(constraints)

        for subview in rootView.subviews
        {
            DisableConstraintsTouching(targetViews, in: subview)
        }
    }


    //------------------------------------------------------------------
    // InstallPreviewToolbar
    //------------------------------------------------------------------

    func InstallPreviewToolbar()
    {
        DisableAutoLayout(for: [buttonZoomIn, buttonZoomOut, buttonResetZoom], in: customViewImage)

        let identifier = NSUserInterfaceItemIdentifier("ImageForgePreviewToolbar")
        if ( customViewImage.subviews.contains { $0.identifier == identifier } == false )
        {
            let toolbar = NSView(frame: .zero)
            toolbar.identifier = identifier
            toolbar.wantsLayer = true
            toolbar.layer?.backgroundColor = ImageForgeDesign.panelRaised.withAlphaComponent(0.88).cgColor
            toolbar.layer?.cornerRadius = 7
            toolbar.layer?.borderColor = ImageForgeDesign.stroke.withAlphaComponent(0.72).cgColor
            toolbar.layer?.borderWidth = 1
            toolbar.shadow = ImageForgeDesign.shadow(8, opacity: 0.18)
            toolbar.translatesAutoresizingMaskIntoConstraints = true
            customViewImage.addSubview(toolbar, positioned: .below, relativeTo: buttonZoomIn)
        }

        LayoutPreviewToolbar()
    }


    //------------------------------------------------------------------
    // LayoutPreviewToolbar
    //------------------------------------------------------------------

    func LayoutPreviewToolbar()
    {
        let size: CGFloat = 25
        let gap: CGFloat = 6
        let padding: CGFloat = 7
        let toolbarWidth = size * 3 + gap * 2 + padding * 2
        let toolbarHeight = size + padding * 2
        let toolbarX = max(12, customViewImage.bounds.width - toolbarWidth - 12)
        let toolbarY = max(12, customViewImage.bounds.height - toolbarHeight - 12)

        let identifier = NSUserInterfaceItemIdentifier("ImageForgePreviewToolbar")
        if let toolbar = customViewImage.subviews.first(where: { $0.identifier == identifier })
        {
            toolbar.frame = NSRect(x: toolbarX, y: toolbarY, width: toolbarWidth, height: toolbarHeight)
        }

        buttonZoomIn.frame = NSRect(x: toolbarX + padding, y: toolbarY + padding, width: size, height: size)
        buttonZoomOut.frame = NSRect(x: toolbarX + padding + size + gap, y: toolbarY + padding, width: size, height: size)
        buttonResetZoom.frame = NSRect(x: toolbarX + padding + (size + gap) * 2, y: toolbarY + padding, width: size, height: size)
    }


    //------------------------------------------------------------------
    // InstallEditorActionPanel
    //------------------------------------------------------------------

    func InstallEditorActionPanel()
    {
        DisableAutoLayout(for: [buttonSelectImage, buttonSaveImage, checkKeepExifInfo], in: self.view)

        let identifier = NSUserInterfaceItemIdentifier("ImageForgeEditorActionPanel")
        if ( self.view.subviews.contains { $0.identifier == identifier } == false )
        {
            let panel = ImageForgeDesign.panelView(frame: .zero)
            panel.identifier = identifier
            panel.shadow = ImageForgeDesign.shadow(10, opacity: 0.16)
            panel.translatesAutoresizingMaskIntoConstraints = true
            self.view.addSubview(panel, positioned: .below, relativeTo: buttonSelectImage)
        }

        LayoutEditorActionPanel()
    }


    //------------------------------------------------------------------
    // LayoutEditorActionPanel
    //------------------------------------------------------------------

    func LayoutEditorActionPanel()
    {
        let panelWidth: CGFloat = 122
        let panelHeight: CGFloat = 92
        let panelX = max(boxImage.frame.maxX - panelWidth, self.view.bounds.width - panelWidth - 20)
        let panelY = max(14, boxImage.frame.minY - panelHeight - 12)

        let identifier = NSUserInterfaceItemIdentifier("ImageForgeEditorActionPanel")
        if let panel = self.view.subviews.first(where: { $0.identifier == identifier })
        {
            panel.frame = NSRect(x: panelX, y: panelY, width: panelWidth, height: panelHeight)
        }

        buttonSelectImage.frame = NSRect(x: panelX + 10, y: panelY + 58, width: 102, height: 26)
        buttonSaveImage.frame = NSRect(x: panelX + 10, y: panelY + 31, width: 102, height: 26)
        checkKeepExifInfo.frame = NSRect(x: panelX + 10, y: panelY + 8, width: 106, height: 18)
    }

    //------------------------------------------------------------------
    // InstallWatermarkPanelRedesign
    //------------------------------------------------------------------

    func InstallWatermarkPanelRedesign()
    {
        guard let watermarkView = checkTextWatermark.superview else {
            return
        }

        let identifier = NSUserInterfaceItemIdentifier("ImageForgeWatermarkRedesign")
        if ( watermarkView.subviews.contains { $0.identifier == identifier } )
        {
            return
        }

        NSLayoutConstraint.deactivate(watermarkView.constraints)

        for subview in watermarkView.subviews
        {
            subview.translatesAutoresizingMaskIntoConstraints = true
            NSLayoutConstraint.deactivate(subview.constraints)
            subview.isHidden = true
        }

        let container = NSView(frame: watermarkView.bounds.insetBy(dx: 10, dy: 10))
        container.identifier = identifier
        container.autoresizingMask = [.width, .height]
        container.translatesAutoresizingMaskIntoConstraints = true
        watermarkView.addSubview(container)

        let textPanel = ImageForgeDesign.panelView(frame: NSRect(x: 0, y: 258, width: container.bounds.width, height: 240))
        textPanel.autoresizingMask = [.width, .minYMargin]
        container.addSubview(textPanel)

        let imagePanel = ImageForgeDesign.panelView(frame: NSRect(x: 0, y: 44, width: container.bounds.width, height: 198))
        imagePanel.autoresizingMask = [.width, .maxYMargin]
        container.addSubview(imagePanel)

        BuildTextWatermarkPanel(textPanel)
        BuildImageWatermarkPanel(imagePanel)
    }


    func Rehome(_ view: NSView, to panel: NSView, frame: NSRect)
    {
        view.removeFromSuperview()
        view.isHidden = false
        view.translatesAutoresizingMaskIntoConstraints = true
        view.frame = frame
        panel.addSubview(view)
    }


    func PanelLabel(_ title: String, frame: NSRect, to panel: NSView)
    {
        let label = ImageForgeDesign.label(title, size: 12, color: ImageForgeDesign.secondaryText)
        label.frame = frame
        panel.addSubview(label)
    }


    func PercentLabel(frame: NSRect, to panel: NSView)
    {
        let label = ImageForgeDesign.label("%", size: 12, color: ImageForgeDesign.secondaryText)
        label.alignment = .center
        label.frame = frame
        panel.addSubview(label)
    }


    func BuildTextWatermarkPanel(_ panel: NSView)
    {
        let panelWidth = panel.bounds.width

        Rehome(checkTextWatermark, to: panel, frame: NSRect(x: 16, y: 204, width: 160, height: 20))
        Rehome(buttonResetTextWatermark, to: panel, frame: NSRect(x: panelWidth - 76, y: 200, width: 62, height: 28))

        panel.addSubview(ImageForgeDesign.accentLine(frame: NSRect(x: 16, y: 190, width: panelWidth - 32, height: 2)))

        PanelLabel("Text", frame: NSRect(x: 16, y: 162, width: 54, height: 18), to: panel)
        Rehome(textFieldText, to: panel, frame: NSRect(x: 74, y: 160, width: panelWidth - 132, height: 24))
        Rehome(colorWellTextColor, to: panel, frame: NSRect(x: panelWidth - 50, y: 160, width: 36, height: 24))

        PanelLabel("Font", frame: NSRect(x: 16, y: 128, width: 54, height: 18), to: panel)
        Rehome(comboTextFontType, to: panel, frame: NSRect(x: 74, y: 124, width: panelWidth - 154, height: 26))
        Rehome(textFieldTextFontSize, to: panel, frame: NSRect(x: panelWidth - 74, y: 126, width: 42, height: 24))
        Rehome(stepperTextFontSize, to: panel, frame: NSRect(x: panelWidth - 28, y: 122, width: 18, height: 28))

        PanelLabel("Opacity", frame: NSRect(x: 16, y: 96, width: 54, height: 18), to: panel)
        Rehome(textFieldTextOpacity, to: panel, frame: NSRect(x: 74, y: 94, width: 44, height: 24))
        PercentLabel(frame: NSRect(x: 119, y: 97, width: 18, height: 18), to: panel)
        Rehome(stepperTextOpacity, to: panel, frame: NSRect(x: 138, y: 90, width: 18, height: 28))
        checkTextShadow.title = "Shadow"
        checkTextStroke.title = "Stroke"
        Rehome(checkTextShadow, to: panel, frame: NSRect(x: 170, y: 96, width: 72, height: 18))
        Rehome(checkTextStroke, to: panel, frame: NSRect(x: 248, y: 96, width: 66, height: 18))

        PanelLabel("Position", frame: NSRect(x: 16, y: 64, width: 54, height: 18), to: panel)
        Rehome(comboTextPosition, to: panel, frame: NSRect(x: 74, y: 60, width: 176, height: 26))

        PanelLabel("X Offset", frame: NSRect(x: 16, y: 30, width: 58, height: 18), to: panel)
        Rehome(textFieldTextXOffset, to: panel, frame: NSRect(x: 74, y: 28, width: 48, height: 24))
        Rehome(stepperTextXOffset, to: panel, frame: NSRect(x: 126, y: 24, width: 18, height: 28))
        PanelLabel("Y Offset", frame: NSRect(x: 160, y: 30, width: 58, height: 18), to: panel)
        Rehome(textFieldTextYOffset, to: panel, frame: NSRect(x: 220, y: 28, width: 48, height: 24))
        Rehome(stepperTextYOffset, to: panel, frame: NSRect(x: 272, y: 24, width: 18, height: 28))
    }


    func BuildImageWatermarkPanel(_ panel: NSView)
    {
        let panelWidth = panel.bounds.width

        Rehome(checkImageWatermark, to: panel, frame: NSRect(x: 16, y: 162, width: 168, height: 20))
        Rehome(buttonResetImageWatermark, to: panel, frame: NSRect(x: panelWidth - 76, y: 158, width: 62, height: 28))

        panel.addSubview(ImageForgeDesign.accentLine(frame: NSRect(x: 16, y: 148, width: panelWidth - 32, height: 2)))

        PanelLabel("Image", frame: NSRect(x: 16, y: 121, width: 54, height: 18), to: panel)
        Rehome(textFieldImage, to: panel, frame: NSRect(x: 74, y: 118, width: panelWidth - 154, height: 24))
        Rehome(buttonSelectLogo, to: panel, frame: NSRect(x: panelWidth - 74, y: 114, width: 60, height: 28))

        PanelLabel("Opacity", frame: NSRect(x: 16, y: 88, width: 54, height: 18), to: panel)
        Rehome(textFieldImageOpacity, to: panel, frame: NSRect(x: 74, y: 86, width: 44, height: 24))
        PercentLabel(frame: NSRect(x: 119, y: 89, width: 18, height: 18), to: panel)
        Rehome(stepperImageOpacity, to: panel, frame: NSRect(x: 138, y: 82, width: 18, height: 28))

        PanelLabel("Scale", frame: NSRect(x: 176, y: 88, width: 44, height: 18), to: panel)
        Rehome(textFieldImageScale, to: panel, frame: NSRect(x: 220, y: 86, width: 48, height: 24))
        PercentLabel(frame: NSRect(x: 269, y: 89, width: 18, height: 18), to: panel)
        Rehome(stepperImageScale, to: panel, frame: NSRect(x: 288, y: 82, width: 18, height: 28))

        PanelLabel("Position", frame: NSRect(x: 16, y: 56, width: 54, height: 18), to: panel)
        Rehome(comboImagePosition, to: panel, frame: NSRect(x: 74, y: 52, width: 176, height: 26))

        PanelLabel("X Offset", frame: NSRect(x: 16, y: 22, width: 58, height: 18), to: panel)
        Rehome(textFieldImageXOffset, to: panel, frame: NSRect(x: 74, y: 20, width: 48, height: 24))
        Rehome(stepperImageXOffset, to: panel, frame: NSRect(x: 126, y: 16, width: 18, height: 28))
        PanelLabel("Y Offset", frame: NSRect(x: 160, y: 22, width: 58, height: 18), to: panel)
        Rehome(textFieldImageYOffset, to: panel, frame: NSRect(x: 220, y: 20, width: 48, height: 24))
        Rehome(stepperImageYOffset, to: panel, frame: NSRect(x: 272, y: 16, width: 18, height: 28))
    }


    //------------------------------------------------------------------
    // EnsurePreviewPlaceholder
    //------------------------------------------------------------------

    func EnsurePreviewPlaceholder()
    {
        let identifier = NSUserInterfaceItemIdentifier("ImageForgeEmptyPreview")
        if ( customViewImage.subviews.contains { $0.identifier == identifier } )
        {
            return
        }

        let label = ImageForgeDesign.centeredLabel("Canvas ready\nDrop or select an image", size: 15, color: ImageForgeDesign.secondaryText)
        label.identifier = identifier
        label.maximumNumberOfLines = 2
        label.alphaValue = 0.72
        label.translatesAutoresizingMaskIntoConstraints = false
        customViewImage.addSubview(label, positioned: .above, relativeTo: imageView)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: customViewImage.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: customViewImage.centerYAnchor),
            label.widthAnchor.constraint(lessThanOrEqualToConstant: 280)
        ])
    }


    //------------------------------------------------------------------
    // EnsurePreviewCanvasLayers
    //------------------------------------------------------------------

    func EnsurePreviewCanvasLayers()
    {
        guard let layer = customViewImage.layer else {
            return
        }

        if ( layer.sublayers?.contains { $0.name == "ImageForgePreviewGradient" } != true )
        {
            let gradient = CAGradientLayer()
            gradient.name = "ImageForgePreviewGradient"
            gradient.colors = [
                ImageForgeDesign.previewInk.cgColor,
                ImageForgeDesign.panel.cgColor
            ]
            gradient.startPoint = CGPoint(x: 0, y: 0)
            gradient.endPoint = CGPoint(x: 1, y: 1)
            layer.insertSublayer(gradient, at: 0)
        }

        if ( layer.sublayers?.contains { $0.name == "ImageForgePreviewGrid" } != true )
        {
            let grid = CAShapeLayer()
            grid.name = "ImageForgePreviewGrid"
            grid.fillColor = NSColor.clear.cgColor
            grid.strokeColor = ImageForgeDesign.stroke.withAlphaComponent(0.45).cgColor
            grid.lineWidth = 1
            grid.opacity = 0.38
            layer.insertSublayer(grid, at: 1)
        }

        UpdatePreviewCanvasLayers()
    }


    //------------------------------------------------------------------
    // UpdatePreviewCanvasLayers
    //------------------------------------------------------------------

    func UpdatePreviewCanvasLayers()
    {
        guard let sublayers = customViewImage.layer?.sublayers else {
            return
        }

        for sublayer in sublayers
        {
            if ( sublayer.name == "ImageForgePreviewGradient" )
            {
                sublayer.frame = customViewImage.bounds
            }
            else if ( sublayer.name == "ImageForgePreviewGrid" )
            {
                sublayer.frame = customViewImage.bounds
                (sublayer as? CAShapeLayer)?.path = PreviewGridPath(in: customViewImage.bounds, spacing: 28)
            }
        }
    }


    //------------------------------------------------------------------
    // PreviewGridPath
    //------------------------------------------------------------------

    func PreviewGridPath(in bounds: NSRect, spacing: CGFloat) -> CGPath
    {
        let path = CGMutablePath()
        var x: CGFloat = spacing
        var y: CGFloat = spacing

        while ( x < bounds.width )
        {
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x, y: bounds.height))
            x += spacing
        }

        while ( y < bounds.height )
        {
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: bounds.width, y: y))
            y += spacing
        }

        return path
    }


    //------------------------------------------------------------------
    // UpdatePreviewEmptyState
    //------------------------------------------------------------------

    func UpdatePreviewEmptyState()
    {
        let imageSize = imageView.image?.size ?? NSSize(width: 0, height: 0)
        let hasLoadedImage = imageSize.width > 1 && imageSize.height > 1
        let identifier = NSUserInterfaceItemIdentifier("ImageForgeEmptyPreview")

        for subview in customViewImage.subviews where subview.identifier == identifier
        {
            subview.isHidden = hasLoadedImage
        }
    }
    
    
    //------------------------------------------------------------------
    // OnEntitlementsChanged
    //------------------------------------------------------------------
    
    @objc func OnEntitlementsChanged()
    {
        ApplyFeatureAccessToInterface()
    }
    
    
    //------------------------------------------------------------------
    // openData
    //------------------------------------------------------------------
    
    @objc func openData(_ notification: Notification)
    {
        guard let userInfo = notification.userInfo else { return }
        
        let urls = userInfo[0]! as! [URL]
        let path = urls.first?.path
        
        if ( path != nil )
        {
            originalImagePath = path!
            originalImageName = (NSURL(fileURLWithPath: path!).deletingPathExtension?.lastPathComponent)!
            originalImageSize = (ImageTools.BringImageToActualSize(NSImage(contentsOfFile: path!)!, url: URL(fileURLWithPath: path!) as NSURL).size)
            currentImage = ImageTools.BringImageToActualSize(NSImage(contentsOfFile: path!)!, url: URL(fileURLWithPath: path!) as NSURL)
            
            imageView.image = ImageTools.BringImageToActualSize(NSImage(contentsOfFile: path!)!, url: URL(fileURLWithPath: path!) as NSURL)
            buttonSaveImage.isEnabled = true
            
            stateImagesPath.removeAll()
            
            SaveState()
            currenState = 0
            
            needToSaveState = false
            ResetZoom()
            UpdateImageEffect()
            UpdatePreviewEmptyState()
        }
        else
        {
            let alert: NSAlert = NSAlert()
            alert.messageText = ""
            alert.informativeText = "The image could not be loaded."
            alert.alertStyle = NSAlert.Style.warning
            alert.addButton(withTitle: "OK")
            alert.runModal()
        }
    }
    
    
    //------------------------------------------------------------------
    // mouseDragged
    //------------------------------------------------------------------
    
    override func mouseDragged(with event: NSEvent)
    {
        if ( event.locationInWindow.x < boxImage.frame.origin.x || event.locationInWindow.x > boxImage.frame.origin.x + boxImage.frame.size.width ||
            event.locationInWindow.y < boxImage.frame.origin.y || event.locationInWindow.y > boxImage.frame.origin.y + boxImage.frame.size.height )
        {
            return
        }
        
        if ( customViewImage.frame.size.width - imageView.frame.size.width <= imageView.frame.origin.x + event.deltaX && imageView.frame.origin.x + event.deltaX <= 0 )
        {
            imageView.frame.origin.x = imageView.frame.origin.x + event.deltaX
        }
        
        if ( customViewImage.frame.size.height - imageView.frame.size.height <= imageView.frame.origin.y - event.deltaY && imageView.frame.origin.y - event.deltaY <= 0 )
        {
            imageView.frame.origin.y = imageView.frame.origin.y - event.deltaY
        }
    }
    
    
    //------------------------------------------------------------------
    // windowDidResize
    //------------------------------------------------------------------
    
    func windowDidResize(_ notification: Notification)
    {
        if ( imageView.image == nil ||
            imageView.frame.width < customViewImage.frame.width || imageView.frame.height < customViewImage.frame.height ||
            customViewImage.frame.size.width > imageView.frame.origin.x + imageView.frame.size.width || imageView.frame.origin.x > 0 ||
            customViewImage.frame.size.height > imageView.frame.origin.y + imageView.frame.size.height || imageView.frame.origin.y > 0 )
        {
            ResetZoom()
        }
    }
    
    
    //------------------------------------------------------------------
    // windowDidEnterFullScreen
    //------------------------------------------------------------------
    
    func windowDidEnterFullScreen(_ notification: Notification)
    {
        ResetZoom()
    }
    
    
    //------------------------------------------------------------------
    // windowDidExitFullScreen
    //------------------------------------------------------------------
    
    func windowDidExitFullScreen(_ notification: Notification)
    {
        ResetZoom()
    }
    
    
    //------------------------------------------------------------------
    // windowShouldClose
    //------------------------------------------------------------------
    
    func windowShouldClose(_ sender: NSWindow) -> Bool
    {
        if ( self.view.window?.title.last == "*" )
        {
            let alert: NSAlert = NSAlert()
            alert.messageText = ""
            alert.informativeText = "You have unsaved changes that will be lost. Are you sure you want to exit the application?"
            alert.alertStyle = NSAlert.Style.warning
            alert.addButton(withTitle: "Yes")
            alert.addButton(withTitle: "No")
            let res = alert.runModal()
            
            if res == NSApplication.ModalResponse.alertSecondButtonReturn
            {
                return false
            }
        }
        
        return true
    }
    
    
    //------------------------------------------------------------------
    // DragPerformed
    //------------------------------------------------------------------
    
    @objc func DragPerformed(_ notification: Notification)
    {
        let userInfo : [String:String] = (notification as NSNotification).userInfo as! [String:String]
        
        let path = userInfo["path"]
        
        if ( path != nil )
        {
            originalImagePath = path!
            originalImageName = (NSURL(fileURLWithPath: path!).deletingPathExtension?.lastPathComponent)!
            originalImageSize = (ImageTools.BringImageToActualSize(NSImage(contentsOfFile: path!)!, url: URL(fileURLWithPath: path!) as NSURL).size)
            currentImage = ImageTools.BringImageToActualSize(NSImage(contentsOfFile: path!)!, url: URL(fileURLWithPath: path!) as NSURL)
            
            imageView.image = ImageTools.BringImageToActualSize(NSImage(contentsOfFile: path!)!, url: URL(fileURLWithPath: path!) as NSURL)
            buttonSaveImage.isEnabled = true
            
            stateImagesPath.removeAll()
            
            SaveState()
            currenState = 0
            
            needToSaveState = false
            ResetZoom()
            UpdateImageEffect()
            UpdatePreviewEmptyState()
        }
        else
        {
            let alert: NSAlert = NSAlert()
            alert.messageText = ""
            alert.informativeText = "The image could not be loaded."
            alert.alertStyle = NSAlert.Style.warning
            alert.addButton(withTitle: "OK")
            alert.runModal()
        }
        
    }
    
    
    //------------------------------------------------------------------
    // OnAppQuit
    //------------------------------------------------------------------
    
    @IBAction func OnAppQuit(_ sender: AnyObject)
    {
        if ( self.view.window?.title.last == "*" )
        {
            let alert: NSAlert = NSAlert()
            alert.messageText = ""
            alert.informativeText = "You have unsaved changes that will be lost. Are you sure you want to exit the application?"
            alert.alertStyle = NSAlert.Style.warning
            alert.addButton(withTitle: "Yes")
            alert.addButton(withTitle: "No")
            let res = alert.runModal()
            
            if res == NSApplication.ModalResponse.alertSecondButtonReturn
            {
                return
            }
        }
        
        NSApplication.shared.terminate(self)
    }
    
    
    //------------------------------------------------------------------
    // OnFileNew
    //------------------------------------------------------------------
    
    @IBAction func OnFileNew(_ sender: AnyObject)
    {
        if ( self.view.window?.title.last == "*" )
        {
            let alert: NSAlert = NSAlert()
            alert.messageText = ""
            alert.informativeText = "You have unsaved changes that will be lost. Continue?"
            alert.alertStyle = NSAlert.Style.warning
            alert.addButton(withTitle: "Yes")
            alert.addButton(withTitle: "No")
            let res = alert.runModal()
            
            if res == NSApplication.ModalResponse.alertSecondButtonReturn
            {
                return
            }
        }
        
        ResetInterface()
        currentProfilePath = String()
        self.view.window?.title = "ImageForge Studio"
    }
    
    
    //------------------------------------------------------------------
    // OnSaveProfile
    //------------------------------------------------------------------
    
    @IBAction func OnSaveProfile(_ sender: AnyObject)
    {
        if ( self.view.window?.title.last == "*" )
        {
            if ( currentProfilePath.isEmpty )
            {
                OnSaveProfileAs(self)
            }
            else
            {
                SaveProfile()
            }
        }
    }
    
    
    //------------------------------------------------------------------
    // OnSaveProfileAs
    //------------------------------------------------------------------
    
    @IBAction func OnSaveProfileAs(_ sender: AnyObject)
    {
        let saveProjectDialog: NSSavePanel = NSSavePanel()
        saveProjectDialog.isExtensionHidden = false
        saveProjectDialog.allowedFileTypes = ["imp"]
        saveProjectDialog.nameFieldStringValue = "profile.imp"
        if ( UserDefaults.standard.object(forKey: "SaveLastProfilePath") != nil )
        {
            saveProjectDialog.directoryURL = URL(fileURLWithPath: UserDefaults.standard.object(forKey: "SaveLastProfilePath") as! String, isDirectory: true)
        }
        
        let opt = saveProjectDialog.runModal()
        
        if ( opt == NSApplication.ModalResponse.cancel )
        {
            return
        }
        
        UserDefaults.standard.set(saveProjectDialog.url?.deletingLastPathComponent().path, forKey: "SaveLastProfilePath")
        UserDefaults.standard.synchronize()
        
        currentProfilePath = (saveProjectDialog.url?.path)!
        
        SaveProfile()
    }
    
    
    //------------------------------------------------------------------
    // OnLoadProfile
    //------------------------------------------------------------------
    
    @IBAction func OnLoadProfile(_ sender: AnyObject)
    {
        if ( self.view.window?.title.last == "*" )
        {
            let alert: NSAlert = NSAlert()
            alert.messageText = ""
            alert.informativeText = "You have unsaved changes that will be lost. Continue?"
            alert.alertStyle = NSAlert.Style.warning
            alert.addButton(withTitle: "Yes")
            alert.addButton(withTitle: "No")
            let res = alert.runModal()
            
            if res == NSApplication.ModalResponse.alertSecondButtonReturn
            {
                return
            }
        }
        
        let selectImageDialog: NSOpenPanel = NSOpenPanel()
        selectImageDialog.allowsMultipleSelection = false
        selectImageDialog.canChooseDirectories = false
        selectImageDialog.canCreateDirectories = false
        selectImageDialog.canChooseFiles = true
        selectImageDialog.allowedFileTypes = ["imp"]
        if ( UserDefaults.standard.object(forKey: "SaveImageLastProfilePath") != nil )
        {
            selectImageDialog.directoryURL = URL(fileURLWithPath: UserDefaults.standard.object(forKey: "SaveImageLastProfilePath") as! String, isDirectory: true)
        }
        
        let opt = selectImageDialog.runModal()
        
        if ( opt == NSApplication.ModalResponse.cancel )
        {
            return
        }
        
        UserDefaults.standard.set(selectImageDialog.url?.deletingLastPathComponent().path, forKey: "SaveImageLastProfilePath")
        UserDefaults.standard.synchronize()
        
        let path = selectImageDialog.url?.path
        
        // Ne asiguram ca a fost ales un profil
        if ( path != nil )
        {
            currentProfilePath = path!
            var data = String()
            
            do
            {
                data = try String(contentsOfFile: currentProfilePath)
            }
            catch
            {
                let alert: NSAlert = NSAlert()
                alert.messageText = ""
                alert.informativeText = "Could not load profile."
                alert.alertStyle = NSAlert.Style.warning
                alert.addButton(withTitle: "OK")
                alert.runModal()
                
                return
            }
            
            let settings = data.components(separatedBy: CharacterSet.newlines)
            
            if ( settings.count != 110 && settings.count != 111 && settings.count != 145 )
            {
                let alert: NSAlert = NSAlert()
                alert.messageText = ""
                alert.informativeText = "Could not load profile."
                alert.alertStyle = NSAlert.Style.warning
                alert.addButton(withTitle: "OK")
                alert.runModal()
                
                return
            }
            
            if ( settings.count == 110 )
            {
                sliderBrightness.floatValue = Float(settings[0])!
                sliderExposure.floatValue = Float(settings[1])!
                sliderContrast.floatValue = Float(settings[2])!
                sliderSaturation.floatValue = Float(settings[3])!
                sliderGamma.floatValue = Float(settings[4])!
                sliderHue.floatValue = Float(settings[5])!
                sliderRed.floatValue = Float(settings[6])!
                sliderGreen.floatValue = Float(settings[7])!
                sliderBlue.floatValue = Float(settings[8])!
                
                checkBlackWhite.state = convertToNSControlStateValue(Int(settings[9])!)
                checkSepia.state = convertToNSControlStateValue(Int(settings[10])!)
                sliderSepiaIntensity.floatValue = Float(settings[11])!
                checkCartoon.state = convertToNSControlStateValue(Int(settings[12])!)
                sliderCartoonBlur.floatValue = Float(settings[13])!
                sliderCartoonThreshold.floatValue = Float(settings[14])!
                sliderCartoonQuantization.floatValue = Float(settings[15])!
                checkOilPainting.state = convertToNSControlStateValue(Int(settings[16])!)
                sliderOilPaintingIntensity.floatValue = Float(settings[17])!
                checkVignette.state = convertToNSControlStateValue(Int(settings[18])!)
                sliderVignetteRadius.floatValue = Float(settings[19])!
                checkPixellate.state = convertToNSControlStateValue(Int(settings[20])!)
                sliderPixellatePixelSize.floatValue = Float(settings[21])!
                checkHalftone.state = convertToNSControlStateValue(Int(settings[22])!)
                sliderHalftoneDotSize.floatValue = Float(settings[23])!
                
                checkBlur.state = convertToNSControlStateValue(Int(settings[24])!)
                sliderBlurIntensity.floatValue = Float(settings[25])!
                checkCircleBlur.state = convertToNSControlStateValue(Int(settings[26])!)
                sliderCircleBlurIntensity.floatValue = Float(settings[27])!
                sliderCircleBlurRadius.floatValue = Float(settings[28])!
                checkFocusBlur.state = convertToNSControlStateValue(Int(settings[29])!)
                sliderFocusBlurIntensity.floatValue = Float(settings[30])!
                sliderFocusBlurRadius.floatValue = Float(settings[31])!
                sliderFocusBlurEdge.floatValue = Float(settings[32])!
                checkMotionBlur.state = convertToNSControlStateValue(Int(settings[33])!)
                sliderMotionBlurIntensity.floatValue = Float(settings[34])!
                sliderMotionBlurAngle.floatValue = Float(settings[35])!
                checkZoomBlur.state = convertToNSControlStateValue(Int(settings[36])!)
                sliderZoomBlurIntensity.floatValue = Float(settings[37])!
                
                check3DTransform.state = convertToNSControlStateValue(Int(settings[38])!)
                stepper3DTransformM11.floatValue = Float(settings[39])!
                textField3DTransformM11.stringValue = settings[40]
                stepper3DTransformM12.floatValue = Float(settings[41])!
                textField3DTransformM12.stringValue = settings[42]
                stepper3DTransformM13.floatValue = Float(settings[43])!
                textField3DTransformM13.stringValue = settings[44]
                stepper3DTransformM14.floatValue = Float(settings[45])!
                textField3DTransformM14.stringValue = settings[46]
                stepper3DTransformM21.floatValue = Float(settings[47])!
                textField3DTransformM21.stringValue = settings[48]
                stepper3DTransformM22.floatValue = Float(settings[49])!
                textField3DTransformM22.stringValue = settings[50]
                stepper3DTransformM23.floatValue = Float(settings[51])!
                textField3DTransformM23.stringValue = settings[52]
                stepper3DTransformM24.floatValue = Float(settings[53])!
                textField3DTransformM24.stringValue = settings[54]
                stepper3DTransformM31.floatValue = Float(settings[55])!
                textField3DTransformM31.stringValue = settings[56]
                stepper3DTransformM32.floatValue = Float(settings[57])!
                textField3DTransformM32.stringValue = settings[58]
                stepper3DTransformM33.floatValue = Float(settings[59])!
                textField3DTransformM33.stringValue = settings[60]
                stepper3DTransformM34.floatValue = Float(settings[61])!
                textField3DTransformM34.stringValue = settings[62]
                stepper3DTransformM41.floatValue = Float(settings[63])!
                textField3DTransformM41.stringValue = settings[64]
                stepper3DTransformM42.floatValue = Float(settings[65])!
                textField3DTransformM42.stringValue = settings[66]
                stepper3DTransformM43.floatValue = Float(settings[67])!
                textField3DTransformM43.stringValue = settings[68]
                stepper3DTransformM44.floatValue = Float(settings[69])!
                textField3DTransformM44.stringValue = settings[70]
                checkRotate.state = convertToNSControlStateValue(Int(settings[71])!)
                sliderRotateAngle.floatValue = Float(settings[72])!
                checkSwirl.state = convertToNSControlStateValue(Int(settings[73])!)
                sliderSwirlRadius.floatValue = Float(settings[74])!
                sliderSwirlAngle.floatValue = Float(settings[75])!
                checkGlassSphere.state = convertToNSControlStateValue(Int(settings[76])!)
                sliderGlassSphereRadius.floatValue = Float(settings[77])!
                sliderGlassSphereRefraction.floatValue = Float(settings[78])!
                
                checkTextWatermark.state = convertToNSControlStateValue(Int(settings[79])!)
                textFieldText.stringValue = settings[80]
                colorWellTextColor.color = NSColor(red: CGFloat(Float(settings[81])!), green: CGFloat(Float(settings[82])!), blue: CGFloat(Float(settings[83])!), alpha: 1.0 )
                comboTextFontType.selectItem(at: Int(settings[84])!)
                stepperTextFontSize.floatValue = Float(settings[85])!
                textFieldTextFontSize.stringValue = settings[86]
                stepperTextOpacity.floatValue = Float(settings[87])!
                textFieldTextOpacity.stringValue = settings[88]
                checkTextShadow.state = convertToNSControlStateValue(Int(settings[89])!)
                comboTextPosition.selectItem(at: Int(settings[90])!)
                checkTextStroke.state = convertToNSControlStateValue(Int(settings[91])!)
                stepperTextXOffset.floatValue = Float(settings[92])!
                textFieldTextXOffset.stringValue = settings[93]
                stepperTextYOffset.floatValue = Float(settings[94])!
                textFieldTextYOffset.stringValue = settings[95]
                checkImageWatermark.state = convertToNSControlStateValue(Int(settings[96])!)
                textFieldImage.stringValue = settings[97]
                stepperImageScale.floatValue = Float(settings[98])!
                textFieldImageScale.stringValue = settings[99]
                stepperImageOpacity.floatValue = Float(settings[100])!
                textFieldImageOpacity.stringValue = settings[101]
                comboImagePosition.selectItem(at: Int(settings[102])!)
                stepperImageXOffset.floatValue = Float(settings[103])!
                textFieldImageXOffset.stringValue = settings[104]
                stepperImageYOffset.floatValue = Float(settings[105])!
                textFieldImageYOffset.stringValue = settings[106]
                
                if ( Int(settings[107])! == 0 )
                {
                    comboFormat.selectItem(at: 0)
                }
                else if ( Int(settings[107])! == 1 )
                {
                    comboFormat.selectItem(at: 5)
                }
                else if ( Int(settings[107])! == 2 )
                {
                    comboFormat.selectItem(at: 6)
                }
                else if ( Int(settings[107])! == 3 )
                {
                    comboFormat.selectItem(at: 8)
                }
                else if ( Int(settings[107])! == 4 )
                {
                    comboFormat.selectItem(at: 9)
                }
                
                sliderQuality.floatValue = Float(settings[108])!
                
                if ( comboFormat.indexOfSelectedItem == 0 )
                {
                    sliderQuality.isEnabled = true
                }
                else
                {
                    sliderQuality.isEnabled = false
                }
            }
            else if ( settings.count == 111 )
            {
                sliderBrightness.floatValue = Float(settings[0])!
                sliderExposure.floatValue = Float(settings[1])!
                sliderContrast.floatValue = Float(settings[2])!
                sliderSaturation.floatValue = Float(settings[3])!
                sliderGamma.floatValue = Float(settings[4])!
                sliderHue.floatValue = Float(settings[5])!
                sliderRed.floatValue = Float(settings[6])!
                sliderGreen.floatValue = Float(settings[7])!
                sliderBlue.floatValue = Float(settings[8])!
                
                checkBlackWhite.state = convertToNSControlStateValue(Int(settings[9])!)
                checkSepia.state = convertToNSControlStateValue(Int(settings[10])!)
                sliderSepiaIntensity.floatValue = Float(settings[11])!
                checkCartoon.state = convertToNSControlStateValue(Int(settings[12])!)
                sliderCartoonBlur.floatValue = Float(settings[13])!
                sliderCartoonThreshold.floatValue = Float(settings[14])!
                sliderCartoonQuantization.floatValue = Float(settings[15])!
                checkOilPainting.state = convertToNSControlStateValue(Int(settings[16])!)
                sliderOilPaintingIntensity.floatValue = Float(settings[17])!
                checkVignette.state = convertToNSControlStateValue(Int(settings[18])!)
                sliderVignetteRadius.floatValue = Float(settings[19])!
                checkPixellate.state = convertToNSControlStateValue(Int(settings[20])!)
                sliderPixellatePixelSize.floatValue = Float(settings[21])!
                checkHalftone.state = convertToNSControlStateValue(Int(settings[22])!)
                sliderHalftoneDotSize.floatValue = Float(settings[23])!
                
                checkBlur.state = convertToNSControlStateValue(Int(settings[24])!)
                sliderBlurIntensity.floatValue = Float(settings[25])!
                checkCircleBlur.state = convertToNSControlStateValue(Int(settings[26])!)
                sliderCircleBlurIntensity.floatValue = Float(settings[27])!
                sliderCircleBlurRadius.floatValue = Float(settings[28])!
                checkFocusBlur.state = convertToNSControlStateValue(Int(settings[29])!)
                sliderFocusBlurIntensity.floatValue = Float(settings[30])!
                sliderFocusBlurRadius.floatValue = Float(settings[31])!
                sliderFocusBlurEdge.floatValue = Float(settings[32])!
                checkMotionBlur.state = convertToNSControlStateValue(Int(settings[33])!)
                sliderMotionBlurIntensity.floatValue = Float(settings[34])!
                sliderMotionBlurAngle.floatValue = Float(settings[35])!
                checkZoomBlur.state = convertToNSControlStateValue(Int(settings[36])!)
                sliderZoomBlurIntensity.floatValue = Float(settings[37])!
                
                check3DTransform.state = convertToNSControlStateValue(Int(settings[38])!)
                stepper3DTransformM11.floatValue = Float(settings[39])!
                textField3DTransformM11.stringValue = settings[40]
                stepper3DTransformM12.floatValue = Float(settings[41])!
                textField3DTransformM12.stringValue = settings[42]
                stepper3DTransformM13.floatValue = Float(settings[43])!
                textField3DTransformM13.stringValue = settings[44]
                stepper3DTransformM14.floatValue = Float(settings[45])!
                textField3DTransformM14.stringValue = settings[46]
                stepper3DTransformM21.floatValue = Float(settings[47])!
                textField3DTransformM21.stringValue = settings[48]
                stepper3DTransformM22.floatValue = Float(settings[49])!
                textField3DTransformM22.stringValue = settings[50]
                stepper3DTransformM23.floatValue = Float(settings[51])!
                textField3DTransformM23.stringValue = settings[52]
                stepper3DTransformM24.floatValue = Float(settings[53])!
                textField3DTransformM24.stringValue = settings[54]
                stepper3DTransformM31.floatValue = Float(settings[55])!
                textField3DTransformM31.stringValue = settings[56]
                stepper3DTransformM32.floatValue = Float(settings[57])!
                textField3DTransformM32.stringValue = settings[58]
                stepper3DTransformM33.floatValue = Float(settings[59])!
                textField3DTransformM33.stringValue = settings[60]
                stepper3DTransformM34.floatValue = Float(settings[61])!
                textField3DTransformM34.stringValue = settings[62]
                stepper3DTransformM41.floatValue = Float(settings[63])!
                textField3DTransformM41.stringValue = settings[64]
                stepper3DTransformM42.floatValue = Float(settings[65])!
                textField3DTransformM42.stringValue = settings[66]
                stepper3DTransformM43.floatValue = Float(settings[67])!
                textField3DTransformM43.stringValue = settings[68]
                stepper3DTransformM44.floatValue = Float(settings[69])!
                textField3DTransformM44.stringValue = settings[70]
                checkRotate.state = convertToNSControlStateValue(Int(settings[71])!)
                sliderRotateAngle.floatValue = Float(settings[72])!
                checkSwirl.state = convertToNSControlStateValue(Int(settings[73])!)
                sliderSwirlRadius.floatValue = Float(settings[74])!
                sliderSwirlAngle.floatValue = Float(settings[75])!
                checkGlassSphere.state = convertToNSControlStateValue(Int(settings[76])!)
                sliderGlassSphereRadius.floatValue = Float(settings[77])!
                sliderGlassSphereRefraction.floatValue = Float(settings[78])!
                
                checkTextWatermark.state = convertToNSControlStateValue(Int(settings[79])!)
                textFieldText.stringValue = settings[80]
                colorWellTextColor.color = NSColor(red: CGFloat(Float(settings[81])!), green: CGFloat(Float(settings[82])!), blue: CGFloat(Float(settings[83])!), alpha: 1.0 )
                comboTextFontType.selectItem(at: Int(settings[84])!)
                stepperTextFontSize.floatValue = Float(settings[85])!
                textFieldTextFontSize.stringValue = settings[86]
                stepperTextOpacity.floatValue = Float(settings[87])!
                textFieldTextOpacity.stringValue = settings[88]
                checkTextShadow.state = convertToNSControlStateValue(Int(settings[89])!)
                comboTextPosition.selectItem(at: Int(settings[90])!)
                checkTextStroke.state = convertToNSControlStateValue(Int(settings[91])!)
                stepperTextXOffset.floatValue = Float(settings[92])!
                textFieldTextXOffset.stringValue = settings[93]
                stepperTextYOffset.floatValue = Float(settings[94])!
                textFieldTextYOffset.stringValue = settings[95]
                checkImageWatermark.state = convertToNSControlStateValue(Int(settings[96])!)
                textFieldImage.stringValue = settings[97]
                stepperImageScale.floatValue = Float(settings[98])!
                textFieldImageScale.stringValue = settings[99]
                stepperImageOpacity.floatValue = Float(settings[100])!
                textFieldImageOpacity.stringValue = settings[101]
                comboImagePosition.selectItem(at: Int(settings[102])!)
                stepperImageXOffset.floatValue = Float(settings[103])!
                textFieldImageXOffset.stringValue = settings[104]
                stepperImageYOffset.floatValue = Float(settings[105])!
                textFieldImageYOffset.stringValue = settings[106]
                
                comboFormat.selectItem(at: Int(settings[107])!)
                sliderQuality.floatValue = Float(settings[108])!
                checkKeepExifInfo.state = convertToNSControlStateValue(Int(settings[109])!)
                
                if ( comboFormat.indexOfSelectedItem == 0 || comboFormat.indexOfSelectedItem == 1 || comboFormat.indexOfSelectedItem == 2 || comboFormat.indexOfSelectedItem == 3 || comboFormat.indexOfSelectedItem == 4 )
                {
                    sliderQuality.isEnabled = true
                }
                else
                {
                    sliderQuality.isEnabled = false
                }
            }
            else if ( settings.count == 145 )
            {
                sliderBrightness.floatValue = Float(settings[0])!
                sliderExposure.floatValue = Float(settings[1])!
                sliderContrast.floatValue = Float(settings[2])!
                sliderSaturation.floatValue = Float(settings[3])!
                sliderGamma.floatValue = Float(settings[4])!
                sliderHue.floatValue = Float(settings[5])!
                sliderRed.floatValue = Float(settings[6])!
                sliderGreen.floatValue = Float(settings[7])!
                sliderBlue.floatValue = Float(settings[8])!
                
                checkBlackWhite.state = convertToNSControlStateValue(Int(settings[9])!)
                checkSepia.state = convertToNSControlStateValue(Int(settings[10])!)
                sliderSepiaIntensity.floatValue = Float(settings[11])!
                checkCartoon.state = convertToNSControlStateValue(Int(settings[12])!)
                sliderCartoonBlur.floatValue = Float(settings[13])!
                sliderCartoonThreshold.floatValue = Float(settings[14])!
                sliderCartoonQuantization.floatValue = Float(settings[15])!
                checkOilPainting.state = convertToNSControlStateValue(Int(settings[16])!)
                sliderOilPaintingIntensity.floatValue = Float(settings[17])!
                checkVignette.state = convertToNSControlStateValue(Int(settings[18])!)
                sliderVignetteRadius.floatValue = Float(settings[19])!
                checkPixellate.state = convertToNSControlStateValue(Int(settings[20])!)
                sliderPixellatePixelSize.floatValue = Float(settings[21])!
                checkHalftone.state = convertToNSControlStateValue(Int(settings[22])!)
                sliderHalftoneDotSize.floatValue = Float(settings[23])!
                
                checkBlur.state = convertToNSControlStateValue(Int(settings[24])!)
                sliderBlurIntensity.floatValue = Float(settings[25])!
                checkCircleBlur.state = convertToNSControlStateValue(Int(settings[26])!)
                sliderCircleBlurIntensity.floatValue = Float(settings[27])!
                sliderCircleBlurRadius.floatValue = Float(settings[28])!
                checkFocusBlur.state = convertToNSControlStateValue(Int(settings[29])!)
                sliderFocusBlurIntensity.floatValue = Float(settings[30])!
                sliderFocusBlurRadius.floatValue = Float(settings[31])!
                sliderFocusBlurEdge.floatValue = Float(settings[32])!
                checkMotionBlur.state = convertToNSControlStateValue(Int(settings[33])!)
                sliderMotionBlurIntensity.floatValue = Float(settings[34])!
                sliderMotionBlurAngle.floatValue = Float(settings[35])!
                checkZoomBlur.state = convertToNSControlStateValue(Int(settings[36])!)
                sliderZoomBlurIntensity.floatValue = Float(settings[37])!
                
                check3DTransform.state = convertToNSControlStateValue(Int(settings[38])!)
                stepper3DTransformM11.floatValue = Float(settings[39])!
                textField3DTransformM11.stringValue = settings[40]
                stepper3DTransformM12.floatValue = Float(settings[41])!
                textField3DTransformM12.stringValue = settings[42]
                stepper3DTransformM13.floatValue = Float(settings[43])!
                textField3DTransformM13.stringValue = settings[44]
                stepper3DTransformM14.floatValue = Float(settings[45])!
                textField3DTransformM14.stringValue = settings[46]
                stepper3DTransformM21.floatValue = Float(settings[47])!
                textField3DTransformM21.stringValue = settings[48]
                stepper3DTransformM22.floatValue = Float(settings[49])!
                textField3DTransformM22.stringValue = settings[50]
                stepper3DTransformM23.floatValue = Float(settings[51])!
                textField3DTransformM23.stringValue = settings[52]
                stepper3DTransformM24.floatValue = Float(settings[53])!
                textField3DTransformM24.stringValue = settings[54]
                stepper3DTransformM31.floatValue = Float(settings[55])!
                textField3DTransformM31.stringValue = settings[56]
                stepper3DTransformM32.floatValue = Float(settings[57])!
                textField3DTransformM32.stringValue = settings[58]
                stepper3DTransformM33.floatValue = Float(settings[59])!
                textField3DTransformM33.stringValue = settings[60]
                stepper3DTransformM34.floatValue = Float(settings[61])!
                textField3DTransformM34.stringValue = settings[62]
                stepper3DTransformM41.floatValue = Float(settings[63])!
                textField3DTransformM41.stringValue = settings[64]
                stepper3DTransformM42.floatValue = Float(settings[65])!
                textField3DTransformM42.stringValue = settings[66]
                stepper3DTransformM43.floatValue = Float(settings[67])!
                textField3DTransformM43.stringValue = settings[68]
                stepper3DTransformM44.floatValue = Float(settings[69])!
                textField3DTransformM44.stringValue = settings[70]
                checkRotate.state = convertToNSControlStateValue(Int(settings[71])!)
                sliderRotateAngle.floatValue = Float(settings[72])!
                checkSwirl.state = convertToNSControlStateValue(Int(settings[73])!)
                sliderSwirlRadius.floatValue = Float(settings[74])!
                sliderSwirlAngle.floatValue = Float(settings[75])!
                checkGlassSphere.state = convertToNSControlStateValue(Int(settings[76])!)
                sliderGlassSphereRadius.floatValue = Float(settings[77])!
                sliderGlassSphereRefraction.floatValue = Float(settings[78])!
                
                checkTextWatermark.state = convertToNSControlStateValue(Int(settings[79])!)
                textFieldText.stringValue = settings[80]
                colorWellTextColor.color = NSColor(red: CGFloat(Float(settings[81])!), green: CGFloat(Float(settings[82])!), blue: CGFloat(Float(settings[83])!), alpha: 1.0 )
                comboTextFontType.selectItem(at: Int(settings[84])!)
                stepperTextFontSize.floatValue = Float(settings[85])!
                textFieldTextFontSize.stringValue = settings[86]
                stepperTextOpacity.floatValue = Float(settings[87])!
                textFieldTextOpacity.stringValue = settings[88]
                checkTextShadow.state = convertToNSControlStateValue(Int(settings[89])!)
                comboTextPosition.selectItem(at: Int(settings[90])!)
                checkTextStroke.state = convertToNSControlStateValue(Int(settings[91])!)
                stepperTextXOffset.floatValue = Float(settings[92])!
                textFieldTextXOffset.stringValue = settings[93]
                stepperTextYOffset.floatValue = Float(settings[94])!
                textFieldTextYOffset.stringValue = settings[95]
                checkImageWatermark.state = convertToNSControlStateValue(Int(settings[96])!)
                textFieldImage.stringValue = settings[97]
                stepperImageScale.floatValue = Float(settings[98])!
                textFieldImageScale.stringValue = settings[99]
                stepperImageOpacity.floatValue = Float(settings[100])!
                textFieldImageOpacity.stringValue = settings[101]
                comboImagePosition.selectItem(at: Int(settings[102])!)
                stepperImageXOffset.floatValue = Float(settings[103])!
                textFieldImageXOffset.stringValue = settings[104]
                stepperImageYOffset.floatValue = Float(settings[105])!
                textFieldImageYOffset.stringValue = settings[106]
                
                comboFormat.selectItem(at: Int(settings[107])!)
                sliderQuality.floatValue = Float(settings[108])!
                checkKeepExifInfo.state = convertToNSControlStateValue(Int(settings[109])!)
                
                if ( comboFormat.indexOfSelectedItem == 0 || comboFormat.indexOfSelectedItem == 1 || comboFormat.indexOfSelectedItem == 2 || comboFormat.indexOfSelectedItem == 3 || comboFormat.indexOfSelectedItem == 4 )
                {
                    sliderQuality.isEnabled = true
                }
                else
                {
                    sliderQuality.isEnabled = false
                }
                
                //Version 1.3
                comboBlackAndWhite.selectItem(at: Int(settings[110])!)
                checkColor.state = convertToNSControlStateValue(Int(settings[111])!)
                comboColor.selectItem(at: Int(settings[112])!)
                checkPolkaDot.state = convertToNSControlStateValue(Int(settings[113])!)
                sliderPolkaDot.floatValue = Float(settings[114])!
                textFieldCircleBlurCenterX.stringValue = settings[115]
                stepperCircleBlurCenterX.floatValue = Float(settings[116])!
                textFieldCircleBlurCenterY.stringValue = settings[117]
                stepperCircleBlurCenterY.floatValue = Float(settings[118])!
                textFieldFocusBlurCenterX.stringValue = settings[119]
                stepperFocusBlurCenterX.floatValue = Float(settings[120])!
                textFieldFocusBlurCenterY.stringValue = settings[121]
                stepperFocusBlurCenterY.floatValue = Float(settings[122])!
                textFieldFocusBlurAspect.stringValue = settings[123]
                stepperFocusBlurAspect.floatValue = Float(settings[124])!
                radioAutoCrop.state = convertToNSControlStateValue(Int(settings[125])!)
                comboAutoCropFormat.selectItem(at: Int(settings[126])!)
                radioCustomCrop.state = convertToNSControlStateValue(Int(settings[127])!)
                comboOriginCorner.selectItem(at: Int(settings[128])!)
                radioCustomCropPercents.state = convertToNSControlStateValue(Int(settings[129])!)
                textFieldCustomCropPercentsOriginX.stringValue = settings[130]
                stepperCustomCropPercentsOriginX.floatValue = Float(settings[131])!
                textFieldCustomCropPercentsOriginY.stringValue = settings[132]
                stepperCustomCropPercentsOriginY.floatValue = Float(settings[133])!
                textFieldCustomCropPercentsWidth.stringValue = settings[134]
                stepperCustomCropPercentsWidth.floatValue = Float(settings[135])!
                textFieldCustomCropPercentsHeight.stringValue = settings[136]
                stepperCustomCropPercentsHeight.floatValue = Float(settings[137])!
                radioCustomCropPixels.state = convertToNSControlStateValue(Int(settings[138])!)
                textFieldCustomCropPixelsOriginX.stringValue = settings[139]
                textFieldCustomCropPixelsOriginY.stringValue = settings[140]
                textFieldCustomCropPixelsWidth.stringValue = settings[141]
                textFieldCustomCropPixelsHeight.stringValue = settings[142]
                checkCropPreview.state = convertToNSControlStateValue(Int(settings[143])!)
            }
            
            if ( sliderQuality.floatValue > 1 )
            {
                labelQuality.stringValue = String(Int(floor(Double(sliderQuality.floatValue))))
            }
            else
            {
                labelQuality.stringValue = "1"
            }
            
            stateImagesPath.removeAll()
            
            SaveState()
            currenState = 0
            
            needToSaveState = false
            logo = NSImage()
            UpdateImageEffect()
            self.view.window?.title = "ImageForge Studio - " + String(URL(fileURLWithPath: currentProfilePath).lastPathComponent.dropLast(4))
        }
    }
    
    
    //------------------------------------------------------------------
    // OnHowToRotateImages
    //------------------------------------------------------------------
    
    @IBAction func OnHowToRotateImages(_ sender: AnyObject)
    {
        if let url = URL(string: "https://www.youtube.com/watch?v=gGeEnWyK4Is")
        {
            NSWorkspace.shared.open(url)
        }
    }
    
    
    //------------------------------------------------------------------
    // OnHowToAddArtisticEffectsToImages
    //------------------------------------------------------------------
    
    @IBAction func OnHowToAddArtisticEffectsToImages(_ sender: AnyObject)
    {
        if let url = URL(string: "https://www.youtube.com/watch?v=fwNFcqcS_pw")
        {
            NSWorkspace.shared.open(url)
        }
    }
    
    
    //------------------------------------------------------------------
    // OnUndo
    //------------------------------------------------------------------
    
    @IBAction func OnUndo(_ sender: Any)
    {
        if ( currenState <= 0 )
        {
            return
        }
        
        currenState = currenState - 1
        LoadState(data: stateImagesPath[currenState])
    }
    
    
    //------------------------------------------------------------------
    // OnRedo
    //------------------------------------------------------------------
    
    @IBAction func OnRedo(_ sender: Any)
    {
        if ( stateImagesPath.count <= 1 || currenState == stateImagesPath.count - 1 )
        {
            return
        }
        
        currenState = currenState + 1
        LoadState(data: stateImagesPath[currenState])
    }
    
    
    //------------------------------------------------------------------
    // OnZoomIn
    //------------------------------------------------------------------
    
    @IBAction func OnZoomIn(_ sender: Any)
    {
        if ( imageView.image == nil )
        {
            return
        }
        
        let imageViewOldWidth = imageView.frame.size.width
        let imageViewOldHeight = imageView.frame.size.height
        
        // Facem zoom in la imagine
        let zoomInFactor:CGFloat = 1.1
        let currentScale = imageView.frame.size.width / customViewImage.frame.size.width
        let newScale = currentScale * zoomInFactor
        
        if (newScale < 1.0)
        {
            imageView.frame.size.width = customViewImage.frame.size.width
            imageView.frame.size.height = customViewImage.frame.size.height
        }
        else if (newScale > 10.0)
        {
            imageView.frame.size.width = customViewImage.frame.size.width * 10
            imageView.frame.size.height = customViewImage.frame.size.height * 10
        }
        else
        {
            imageView.frame.size.width = imageView.frame.size.width * zoomInFactor
            imageView.frame.size.height = imageView.frame.size.height * zoomInFactor
        }
        
        // Recentram imaginea dupa zoom
        let deltaImageViewWidth = imageView.frame.size.width - imageViewOldWidth
        let deltaImageViewHeight = imageView.frame.size.height - imageViewOldHeight
        
        imageView.frame.origin.x = imageView.frame.origin.x - deltaImageViewWidth / 2
        imageView.frame.origin.y = imageView.frame.origin.y - deltaImageViewHeight / 2
        
        RepositionImageInVisibleArea()
    }
    
    
    //------------------------------------------------------------------
    // OnZoomOut
    //------------------------------------------------------------------
    
    @IBAction func OnZoomOut(_ sender: Any)
    {
        if ( imageView.image == nil )
        {
            return
        }
        
        let imageViewOldWidth = imageView.frame.size.width
        let imageViewOldHeight = imageView.frame.size.height
        
        // Facem zoom out la imagine
        let zoomOutFactor:CGFloat = 0.9
        let currentScale = imageView.frame.size.width / customViewImage.frame.size.width
        let newScale = currentScale * zoomOutFactor
        
        if (newScale < 1.0)
        {
            imageView.frame.size.width = customViewImage.frame.size.width
            imageView.frame.size.height = customViewImage.frame.size.height
        }
        else if (newScale > 10.0)
        {
            imageView.frame.size.width = customViewImage.frame.size.width * 10
            imageView.frame.size.height = customViewImage.frame.size.height * 10
        }
        else
        {
            imageView.frame.size.width = imageView.frame.size.width * zoomOutFactor
            imageView.frame.size.height = imageView.frame.size.height * zoomOutFactor
        }
        
        // Recentram imaginea dupa zoom
        let deltaImageViewWidth = imageView.frame.size.width - imageViewOldWidth
        let deltaImageViewHeight = imageView.frame.size.height - imageViewOldHeight
        
        imageView.frame.origin.x = imageView.frame.origin.x - deltaImageViewWidth / 2
        imageView.frame.origin.y = imageView.frame.origin.y - deltaImageViewHeight / 2
        
        RepositionImageInVisibleArea()
    }
    
    
    //------------------------------------------------------------------
    // OnResetZoom
    //------------------------------------------------------------------
    
    @IBAction func OnResetZoom(_ sender: Any)
    {
        if ( imageView.image == nil )
        {
            return
        }
        
        ResetZoom()
    }
    
    
    //------------------------------------------------------------------
    // OnSelectImage
    //------------------------------------------------------------------
    
    @IBAction func OnSelectImage(_ sender: AnyObject)
    {
        let selectImageDialog: NSOpenPanel = NSOpenPanel()
        selectImageDialog.allowsMultipleSelection = false
        selectImageDialog.canChooseDirectories = false
        selectImageDialog.canCreateDirectories = false
        selectImageDialog.canChooseFiles = true
        selectImageDialog.allowedFileTypes = ["jpg","jpeg","jpe","jp2","jpx","png","tiff","tif","gif","bmp","heif","heic"]
        
        if ( UserDefaults.standard.object(forKey: "SelectImageLastPath") != nil )
        {
            selectImageDialog.directoryURL = URL(fileURLWithPath: UserDefaults.standard.object(forKey: "SelectImageLastPath") as! String, isDirectory: true)
        }
        
        let opt = selectImageDialog.runModal()
        
        if ( opt == NSApplication.ModalResponse.cancel )
        {
            return
        }
        
        UserDefaults.standard.set(selectImageDialog.url?.deletingLastPathComponent().path, forKey: "SelectImageLastPath")
        UserDefaults.standard.synchronize()
        
        let path = selectImageDialog.url?.path
        
        // Ne asiguram ca a fost aleasa o imagine
        if ( path != nil )
        {
            originalImagePath = path!
            originalImageName = (NSURL(fileURLWithPath: path!).deletingPathExtension?.lastPathComponent)!
            originalImageSize = (ImageTools.BringImageToActualSize(NSImage(contentsOfFile: path!)!, url: URL(fileURLWithPath: path!) as NSURL).size)
            currentImage = ImageTools.BringImageToActualSize(NSImage(contentsOfFile: path!)!, url: URL(fileURLWithPath: path!) as NSURL)
            
            imageView.image = ImageTools.BringImageToActualSize(NSImage(contentsOfFile: path!)!, url: URL(fileURLWithPath: path!) as NSURL)
            buttonSaveImage.isEnabled = true
            
            stateImagesPath.removeAll()
            
            SaveState()
            currenState = 0
            
            needToSaveState = false
            ResetZoom()
            UpdateImageEffect()
            UpdatePreviewEmptyState()
        }
        else
        {
            let alert: NSAlert = NSAlert()
            alert.messageText = ""
            alert.informativeText = "The image could not be loaded."
            alert.alertStyle = NSAlert.Style.warning
            alert.addButton(withTitle: "OK")
            alert.runModal()
        }
    }
    
    
    //------------------------------------------------------------------
    // ApplyFeatureAccessToInterface
    //------------------------------------------------------------------
    
    func ApplyFeatureAccessToInterface()
    {
        let hasPro = FeatureAccess.shared.hasProEntitlement
        
        if ( tabView.tabViewItems.count >= 6 )
        {
            tabView.tabViewItems[1].label = hasPro ? "Artistic" : "Artistic Pro"
            tabView.tabViewItems[2].label = hasPro ? "Blur" : "Blur Pro"
            tabView.tabViewItems[4].label = hasPro ? "Transform" : "Transform Pro"
            tabView.tabViewItems[5].label = hasPro ? "Watermark" : "Watermark"
        }
        
        checkKeepExifInfo.isEnabled = FeatureAccess.shared.isEnabled(.metadataPreservation)
        if ( checkKeepExifInfo.isEnabled == false )
        {
            checkKeepExifInfo.state = .off
        }
        
        checkKeepExifInfo.toolTip = FeatureAccess.shared.isEnabled(.metadataPreservation)
            ? "Keep the EXIF information and creation date of the original image"
            : "ImageForge Studio Pro keeps EXIF metadata and creation dates during export."
        
        comboFormat.toolTip = hasPro
            ? "Export to standard and professional image formats."
            : "JPG, JPEG, and PNG are included. Professional formats require ImageForge Studio Pro."
        
        checkImageWatermark.toolTip = hasPro
            ? "Add a logo watermark to the image."
            : "Logo watermarking requires ImageForge Studio Pro."
    }
    
    
    //------------------------------------------------------------------
    // ExportRequiresPro
    //------------------------------------------------------------------
    
    func ExportRequiresPro() -> Bool
    {
        if ( FeatureAccess.shared.isEnabled(.professionalExport) )
        {
            return false
        }
        
        let selectedFormat = comboFormat.selectedItem?.title.uppercased() ?? "JPG"
        return selectedFormat != "JPG" && selectedFormat != "JPEG" && selectedFormat != "PNG"
    }
    
    
    //------------------------------------------------------------------
    // EnforceProFeatureSelection
    //------------------------------------------------------------------
    
    func EnforceProFeatureSelection() -> Bool
    {
        if ( FeatureAccess.shared.hasProEntitlement )
        {
            return true
        }
        
        if ( HasEnabledArtisticEffect() )
        {
            DisableArtisticEffects()
            PresentProPrompt(for: .artisticEffects)
            return false
        }
        
        if ( HasEnabledBlurEffect() )
        {
            DisableBlurEffects()
            PresentProPrompt(for: .blurEffects)
            return false
        }
        
        if ( HasEnabledTransformTool() )
        {
            DisableTransformTools()
            PresentProPrompt(for: .transformTools)
            return false
        }
        
        if ( checkImageWatermark.state.rawValue == 1 )
        {
            checkImageWatermark.state = .off
            PresentProPrompt(for: .imageWatermark)
            return false
        }
        
        return true
    }
    
    
    func HasEnabledArtisticEffect() -> Bool
    {
        return checkBlackWhite.state.rawValue == 1 ||
            checkColor.state.rawValue == 1 ||
            checkSepia.state.rawValue == 1 ||
            checkCartoon.state.rawValue == 1 ||
            checkOilPainting.state.rawValue == 1 ||
            checkVignette.state.rawValue == 1 ||
            checkPixellate.state.rawValue == 1 ||
            checkHalftone.state.rawValue == 1 ||
            checkPolkaDot.state.rawValue == 1
    }
    
    
    func DisableArtisticEffects()
    {
        checkBlackWhite.state = .off
        checkColor.state = .off
        checkSepia.state = .off
        checkCartoon.state = .off
        checkOilPainting.state = .off
        checkVignette.state = .off
        checkPixellate.state = .off
        checkHalftone.state = .off
        checkPolkaDot.state = .off
    }
    
    
    func HasEnabledBlurEffect() -> Bool
    {
        return checkBlur.state.rawValue == 1 ||
            checkCircleBlur.state.rawValue == 1 ||
            checkFocusBlur.state.rawValue == 1 ||
            checkMotionBlur.state.rawValue == 1 ||
            checkZoomBlur.state.rawValue == 1
    }
    
    
    func DisableBlurEffects()
    {
        checkBlur.state = .off
        checkCircleBlur.state = .off
        checkFocusBlur.state = .off
        checkMotionBlur.state = .off
        checkZoomBlur.state = .off
    }
    
    
    func HasEnabledTransformTool() -> Bool
    {
        return check3DTransform.state.rawValue == 1 ||
            checkRotate.state.rawValue == 1 ||
            checkSwirl.state.rawValue == 1 ||
            checkGlassSphere.state.rawValue == 1
    }
    
    
    func DisableTransformTools()
    {
        check3DTransform.state = .off
        checkRotate.state = .off
        checkSwirl.state = .off
        checkGlassSphere.state = .off
    }
    
    
    //------------------------------------------------------------------
    // PresentProPrompt
    //------------------------------------------------------------------
    
    func PresentProPrompt(for feature: ImageForgeFeature)
    {
        if ( suppressProPrompt )
        {
            return
        }
        
        suppressProPrompt = true
        
        let alert = NSAlert()
        alert.messageText = "ImageForge Studio Pro"
        alert.informativeText = FeatureAccess.shared.displayName(for: feature) + " is part of Pro. Upgrade to unlock professional export, metadata-safe output, batch processing, premium effects, transforms, and logo watermarking."
        alert.alertStyle = .informational
        alert.addButton(withTitle: "Upgrade")
        alert.addButton(withTitle: "Not Now")
        alert.addButton(withTitle: "Restore")
        
        let result = alert.runModal()
        suppressProPrompt = false
        
        if ( result == NSApplication.ModalResponse.alertFirstButtonReturn )
        {
            PaywallWindowController.show()
        }
        else if ( result == NSApplication.ModalResponse.alertThirdButtonReturn )
        {
            PaywallWindowController.show()
        }
    }
    
    
    func BeginProPurchase()
    {
        if #available(macOS 12.0, *) {
            Task {
                await SubscriptionStore.shared.loadProducts()
                
                guard let product = SubscriptionStore.shared.products.first(where: { $0.id == ImageForgeProducts.yearlyPro }) ?? SubscriptionStore.shared.products.first else {
                    DispatchQueue.main.async {
                        self.PresentStoreUnavailableMessage()
                    }
                    return
                }
                
                let purchased = await SubscriptionStore.shared.purchase(product)
                
                DispatchQueue.main.async {
                    self.ApplyFeatureAccessToInterface()
                    
                    if ( purchased )
                    {
                        let alert = NSAlert()
                        alert.messageText = "ImageForge Studio Pro is active"
                        alert.informativeText = "All professional tools are now unlocked."
                        alert.alertStyle = .informational
                        alert.addButton(withTitle: "OK")
                        alert.runModal()
                    }
                }
            }
        } else {
            PresentStoreUnavailableMessage()
        }
    }
    
    
    func RestoreProPurchase()
    {
        if #available(macOS 12.0, *) {
            Task {
                await SubscriptionStore.shared.restorePurchases()
                
                DispatchQueue.main.async {
                    self.ApplyFeatureAccessToInterface()
                }
            }
        } else {
            PresentStoreUnavailableMessage()
        }
    }
    
    
    func PresentStoreUnavailableMessage()
    {
        let alert = NSAlert()
        alert.messageText = "StoreKit is not ready"
        alert.informativeText = "Configure the ImageForge Studio Pro products in App Store Connect or the local StoreKit configuration file before testing purchases."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
    
    
    //------------------------------------------------------------------
    // OnSaveImage
    //------------------------------------------------------------------
    
    @IBAction func OnSaveImage(_ sender: AnyObject)
    {
        if ( ExportRequiresPro() )
        {
            PresentProPrompt(for: .professionalExport)
            return
        }
        
        if ( checkKeepExifInfo.state.rawValue == 1 && !FeatureAccess.shared.isEnabled(.metadataPreservation) )
        {
            PresentProPrompt(for: .metadataPreservation)
            return
        }
        
        let saveImageDialog: NSSavePanel = NSSavePanel()
        saveImageDialog.isExtensionHidden = false
        saveImageDialog.allowedFileTypes = [(comboFormat.selectedItem?.title.lowercased())!]
        saveImageDialog.nameFieldStringValue = originalImageName + "_processed." + (comboFormat.selectedItem?.title.lowercased())!
        if ( UserDefaults.standard.object(forKey: "SaveImageLastPath") != nil )
        {
            saveImageDialog.directoryURL = URL(fileURLWithPath: UserDefaults.standard.object(forKey: "SaveImageLastPath") as! String, isDirectory: true)
        }
        
        let opt = saveImageDialog.runModal()
        
        if ( opt == NSApplication.ModalResponse.cancel )
        {
            return
        }
        
        UserDefaults.standard.set(saveImageDialog.url?.deletingLastPathComponent().path, forKey: "SaveImageLastPath")
        UserDefaults.standard.synchronize()
        
        let outPath = saveImageDialog.url?.path
        
        do
        {
            try FileManager.default.removeItem(atPath: outPath!)
        }
        catch let error as NSError
        {
            print("Remove failed: \(error)")
        }
        
        // Ne asiguram ca valorile din campuri sunt actualizate
        OnWidthChanged(self)
        OnHeightChanged(self)
        
        let newImage = currentImage
        
        let resizedImage = ImageTools.ResizeImage(newImage, width: CGFloat(textFieldWidth.floatValue), height: CGFloat(textFieldHeight.floatValue))
        
        if ( ImageTools.SaveImage(resizedImage, path: outPath!, format: comboFormat.indexOfSelectedItem, quality: CGFloat(sliderQuality.floatValue / 100)) )
        {
            if ( checkKeepExifInfo.state.rawValue == 1 )
            {
                ImageTools.ChangeImageExif(originalImagePath: originalImagePath, resizedImagePath: outPath!)
            }
            
            let alert: NSAlert = NSAlert()
            alert.messageText = ""
            alert.informativeText = "Image saved successfully."
            alert.alertStyle = NSAlert.Style.informational
            alert.addButton(withTitle: "OK")
            alert.runModal()
            
            // Afisam mesajul de rating daca e cazul dupa prima salvare
            if ( UserDefaults.standard.object(forKey: "ShowRateMessage") != nil )
            {
                let showRateMessage = UserDefaults.standard.object(forKey: "ShowRateMessage") as! String
                
                if ( showRateMessage == "Yes" && self.rateMessageShown == false )
                {
                    let alert: NSAlert = NSAlert()
                    alert.messageText = ""
                    alert.informativeText = "If you enjoy using ImageForge Studio, would you mind taking a moment to rate it? Thanks for your support!"
                    alert.alertStyle = NSAlert.Style.warning
                    alert.addButton(withTitle: "Yes, Rate ImageForge Studio")
                    alert.addButton(withTitle: "Remind me later")
                    alert.addButton(withTitle: "No, Thanks")
                    let res = alert.runModal()
                    
                    if ( res == NSApplication.ModalResponse.alertFirstButtonReturn )
                    {
                        let url  = URL(string: "macappstore://itunes.apple.com/app/id0000000000")
                        NSWorkspace.shared.open(url!)
                        
                        UserDefaults.standard.set("No", forKey: "ShowRateMessage")
                        UserDefaults.standard.synchronize()
                    }
                    else if res == NSApplication.ModalResponse.alertThirdButtonReturn
                    {
                        UserDefaults.standard.set("No", forKey: "ShowRateMessage")
                        UserDefaults.standard.synchronize()
                    }
                    
                    self.rateMessageShown = true
                }
            }
            else
            {
                UserDefaults.standard.set("Yes", forKey: "ShowRateMessage")
                UserDefaults.standard.synchronize()
            }
        }
        else
        {
            let alert: NSAlert = NSAlert()
            alert.messageText = ""
            alert.informativeText = "Could not save the image."
            alert.alertStyle = NSAlert.Style.warning
            alert.addButton(withTitle: "OK")
            alert.runModal()
            
            return
        }
    }
    
    
    //------------------------------------------------------------------
    // OnKeepExifInfoSelected
    //------------------------------------------------------------------
    
    @IBAction func OnKeepExifInfoSelected(_ sender: Any)
    {
        SaveCurrentState()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnBrightnessChanged
    //------------------------------------------------------------------
    
    @IBAction func OnBrightnessChanged(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnExposureChanged
    //------------------------------------------------------------------
    
    @IBAction func OnExposureChanged(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnContrastChanged
    //------------------------------------------------------------------
    
    @IBAction func OnContrastChanged(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnSaturationChanged
    //------------------------------------------------------------------
    
    @IBAction func OnSaturationChanged(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnGammaChanged
    //------------------------------------------------------------------
    
    @IBAction func OnGammaChanged(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnRedChanged
    //------------------------------------------------------------------
    
    @IBAction func OnRedChanged(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnGreenChanged
    //------------------------------------------------------------------
    
    @IBAction func OnGreenChanged(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnBlueChanged
    //------------------------------------------------------------------
    
    @IBAction func OnBlueChanged(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnHueChanged
    //------------------------------------------------------------------
    
    @IBAction func OnHueChanged(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnBlackAndWhiteChecked
    //------------------------------------------------------------------
    
    @IBAction func OnBlackAndWhiteChecked(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnBlackAbdWhiteSelected
    //------------------------------------------------------------------
    
    @IBAction func OnBlackAbdWhiteSelected(_ sender: Any)
    {
        if ( checkBlackWhite.state == .on )
        {
            UpdateImageEffect()
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnColorChecked
    //------------------------------------------------------------------
    
    @IBAction func OnColorChecked(_ sender: Any)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnColorSelected
    //------------------------------------------------------------------
    
    @IBAction func OnColorSelected(_ sender: Any)
    {
        if ( checkColor.state == .on )
        {
            UpdateImageEffect()
            SignalProfileChanges()
        }
    }
    
    //------------------------------------------------------------------
    // OnSepiaChecked
    //------------------------------------------------------------------
    
    @IBAction func OnSepiaChecked(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnSepiaIntensityChanged
    //------------------------------------------------------------------
    
    @IBAction func OnSepiaIntensityChanged(_ sender: AnyObject)
    {
        if ( checkSepia.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnCartoonChecked
    //------------------------------------------------------------------
    
    @IBAction func OnCartoonChecked(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnCartoonBlurChanged
    //------------------------------------------------------------------
    
    @IBAction func OnCartoonBlurChanged(_ sender: AnyObject)
    {
        if ( checkCartoon.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnCartoonThresholdChanged
    //------------------------------------------------------------------
    
    @IBAction func OnCartoonThresholdChanged(_ sender: AnyObject)
    {
        if ( checkCartoon.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnCartoonQuantizationChanged
    //------------------------------------------------------------------
    
    @IBAction func OnCartoonQuantizationChanged(_ sender: AnyObject)
    {
        if ( checkCartoon.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnOilPaintingChecked
    //------------------------------------------------------------------
    
    @IBAction func OnOilPaintingChecked(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnOilPaintingIntensityChanged
    //------------------------------------------------------------------
    
    @IBAction func OnOilPaintingIntensityChanged(_ sender: AnyObject)
    {
        if ( checkOilPainting.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnVignetteChecked
    //------------------------------------------------------------------
    
    @IBAction func OnVignetteChecked(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnVignetteRadiusChanged
    //------------------------------------------------------------------
    
    @IBAction func OnVignetteRadiusChanged(_ sender: AnyObject)
    {
        if ( checkVignette.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnPixellateChecked
    //------------------------------------------------------------------
    
    @IBAction func OnPixellateChecked(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnPixellatePixelSizeChanged
    //------------------------------------------------------------------
    
    @IBAction func OnPixellatePixelSizeChanged(_ sender: AnyObject)
    {
        if ( checkPixellate.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnHalftoneChecked
    //------------------------------------------------------------------
    
    @IBAction func OnHalftoneChecked(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnHalftoneDotSizeChanged
    //------------------------------------------------------------------
    
    @IBAction func OnHalftoneDotSizeChanged(_ sender: AnyObject)
    {
        if ( checkHalftone.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnPolkaDotChecked
    //------------------------------------------------------------------
    
    @IBAction func OnPolkaDotChecked(_ sender: Any)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnPolkaDotSizeChanged
    //------------------------------------------------------------------
    
    @IBAction func OnPolkaDotSizeChanged(_ sender: Any)
    {
        if ( checkPolkaDot.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnBlurChecked
    //------------------------------------------------------------------
    
    @IBAction func OnBlurChecked(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnBlurIntensityChanged
    //------------------------------------------------------------------
    
    @IBAction func OnBlurIntensityChanged(_ sender: AnyObject)
    {
        if ( checkBlur.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnCircleBlurChecked
    //------------------------------------------------------------------
    
    @IBAction func OnCircleBlurChecked(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnCircleBlurIntensityChanged
    //------------------------------------------------------------------
    
    @IBAction func OnCircleBlurIntensityChanged(_ sender: AnyObject)
    {
        if ( checkCircleBlur.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnCircleBlurRadiusChanged
    //------------------------------------------------------------------
    
    @IBAction func OnCircleBlurRadiusChanged(_ sender: AnyObject)
    {
        if ( checkCircleBlur.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnTextFieldCircleBlurCenterXChanged
    //------------------------------------------------------------------
    
    @IBAction func OnTextFieldCircleBlurCenterXChanged(_ sender: Any)
    {
        if ( Int(textFieldCircleBlurCenterX.stringValue) != nil )
        {
            if ( textFieldCircleBlurCenterX.floatValue < 0 )
            {
                textFieldCircleBlurCenterX.stringValue = "0"
            }
            else if ( textFieldCircleBlurCenterX.floatValue > 100 )
            {
                textFieldCircleBlurCenterX.stringValue = "100"
            }
        }
        else
        {
            textFieldCircleBlurCenterX.stringValue = "50"
        }
        
        stepperCircleBlurCenterX.floatValue = textFieldCircleBlurCenterX.floatValue
        
        if ( checkCircleBlur.state.rawValue == 1 )
        {
                UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnStepperCircleBlurCenterXChanged
    //------------------------------------------------------------------
    
    @IBAction func OnStepperCircleBlurCenterXChanged(_ sender: Any)
    {
        if ( (textFieldCircleBlurCenterX.floatValue != 100 || stepperCircleBlurCenterX.floatValue != 100) && (textFieldCircleBlurCenterX.floatValue != 0 || stepperCircleBlurCenterX.floatValue != 0) )
        {
            textFieldCircleBlurCenterX.floatValue = stepperCircleBlurCenterX.floatValue
            
            if ( checkCircleBlur.state.rawValue == 1 )
            {
                if ( timerPreview != nil )
                {
                    timerPreview.invalidate()
                }
                
                timerPreview = Timer.scheduledTimer( timeInterval: 0.2, target: self, selector: #selector(ViewController.UpdateImageEffect), userInfo: nil, repeats: false )
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnTextFieldCircleBlurCenterYChanged
    //------------------------------------------------------------------
    
    @IBAction func OnTextFieldCircleBlurCenterYChanged(_ sender: Any)
    {
        if ( Int(textFieldCircleBlurCenterY.stringValue) != nil )
        {
            if ( textFieldCircleBlurCenterY.floatValue < 0 )
            {
                textFieldCircleBlurCenterY.stringValue = "0"
            }
            else if ( textFieldCircleBlurCenterY.floatValue > 100 )
            {
                textFieldCircleBlurCenterY.stringValue = "100"
            }
        }
        else
        {
            textFieldCircleBlurCenterY.stringValue = "50"
        }
        
        stepperCircleBlurCenterY.floatValue = textFieldCircleBlurCenterY.floatValue
        
        if ( checkCircleBlur.state.rawValue == 1 )
        {
                UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnStepperCircleBlurCenterYChanged
    //------------------------------------------------------------------
    
    @IBAction func OnStepperCircleBlurCenterYChanged(_ sender: Any)
    {
        if ( (textFieldCircleBlurCenterY.floatValue != 100 || stepperCircleBlurCenterY.floatValue != 100) && (textFieldCircleBlurCenterY.floatValue != 0 || stepperCircleBlurCenterY.floatValue != 0) )
        {
            textFieldCircleBlurCenterY.floatValue = stepperCircleBlurCenterY.floatValue
            
            if ( checkCircleBlur.state.rawValue == 1 )
            {
                if ( timerPreview != nil )
                {
                    timerPreview.invalidate()
                }
                
                timerPreview = Timer.scheduledTimer( timeInterval: 0.2, target: self, selector: #selector(ViewController.UpdateImageEffect), userInfo: nil, repeats: false )
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnFocusBlurChecked
    //------------------------------------------------------------------
    
    @IBAction func OnFocusBlurChecked(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnFocusBlurIntensityChanged
    //------------------------------------------------------------------
    
    @IBAction func OnFocusBlurIntensityChanged(_ sender: AnyObject)
    {
        if ( checkFocusBlur.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnFocusBlurRadiusChanged
    //------------------------------------------------------------------
    
    @IBAction func OnFocusBlurRadiusChanged(_ sender: AnyObject)
    {
        if ( checkFocusBlur.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnFocusBlurEdgeChanged
    //------------------------------------------------------------------
    
    @IBAction func OnFocusBlurEdgeChanged(_ sender: AnyObject)
    {
        if ( checkFocusBlur.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnTextFieldFocusBlurCenterXChanged
    //------------------------------------------------------------------
    
    @IBAction func OnTextFieldFocusBlurCenterXChanged(_ sender: Any)
    {
        if ( Int(textFieldFocusBlurCenterX.stringValue) != nil )
        {
            if ( textFieldFocusBlurCenterX.floatValue < 0 )
            {
                textFieldFocusBlurCenterX.stringValue = "0"
            }
            else if ( textFieldFocusBlurCenterX.floatValue > 100 )
            {
                textFieldFocusBlurCenterX.stringValue = "100"
            }
        }
        else
        {
            textFieldFocusBlurCenterX.stringValue = "50"
        }
        
        stepperFocusBlurCenterX.floatValue = textFieldFocusBlurCenterX.floatValue
        
        if ( checkFocusBlur.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnStepperFocusBlurCenterXChanged
    //------------------------------------------------------------------
    
    @IBAction func OnStepperFocusBlurCenterXChanged(_ sender: Any)
    {
        if ( (textFieldFocusBlurCenterX.floatValue != 100 || stepperFocusBlurCenterX.floatValue != 100) && (textFieldFocusBlurCenterX.floatValue != 0 || stepperFocusBlurCenterX.floatValue != 0) )
        {
            textFieldFocusBlurCenterX.floatValue = stepperFocusBlurCenterX.floatValue
            
            
            if ( checkFocusBlur.state.rawValue == 1 )
            {
                if ( timerPreview != nil )
                {
                    timerPreview.invalidate()
                }
                
                timerPreview = Timer.scheduledTimer( timeInterval: 0.2, target: self, selector: #selector(ViewController.UpdateImageEffect), userInfo: nil, repeats: false )
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnTextFieldFocusBlurCenterYChanged
    //------------------------------------------------------------------
    
    @IBAction func OnTextFieldFocusBlurCenterYChanged(_ sender: Any)
    {
        if ( Int(textFieldFocusBlurCenterY.stringValue) != nil )
        {
            if ( textFieldFocusBlurCenterY.floatValue < 0 )
            {
                textFieldFocusBlurCenterY.stringValue = "0"
            }
            else if ( textFieldFocusBlurCenterY.floatValue > 100 )
            {
                textFieldFocusBlurCenterY.stringValue = "100"
            }
        }
        else
        {
            textFieldFocusBlurCenterY.stringValue = "50"
        }
        
        stepperFocusBlurCenterY.floatValue = textFieldFocusBlurCenterY.floatValue
        
        if ( checkFocusBlur.state.rawValue == 1 )
        {
                UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnStepperFocusBlurCenterYChanged
    //------------------------------------------------------------------
    
    @IBAction func OnStepperFocusBlurCenterYChanged(_ sender: Any)
    {
        if ( (textFieldFocusBlurCenterY.floatValue != 100 || stepperFocusBlurCenterY.floatValue != 100) && (textFieldFocusBlurCenterY.floatValue != 0 || stepperFocusBlurCenterY.floatValue != 0) )
        {
            textFieldFocusBlurCenterY.floatValue = stepperFocusBlurCenterY.floatValue
            
            if ( checkFocusBlur.state.rawValue == 1 )
            {
                if ( timerPreview != nil )
                {
                    timerPreview.invalidate()
                }
                
                timerPreview = Timer.scheduledTimer( timeInterval: 0.2, target: self, selector: #selector(ViewController.UpdateImageEffect), userInfo: nil, repeats: false )
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnStepperFocusBlurAspectChanged
    //------------------------------------------------------------------
    
    @IBAction func OnTextFieldFocusBlurAspectChanged(_ sender: Any)
    {
        
        if ( Float(textFieldFocusBlurAspect.stringValue) != nil )
        {
            if ( textFieldFocusBlurAspect.floatValue < 0.5 )
            {
                textFieldFocusBlurAspect.stringValue = "0.5"
            }
            else if ( textFieldFocusBlurAspect.floatValue > 1.8 )
            {
                textFieldFocusBlurAspect.stringValue = "1.8"
            }
        }
        else
        {
            textFieldFocusBlurAspect.stringValue = "1"
        }
        
        stepperFocusBlurAspect.floatValue = textFieldFocusBlurAspect.floatValue * 10
        
        if ( checkFocusBlur.state.rawValue == 1 )
        {

                UpdateImageEffect()
        }
        SignalProfileChanges()
        
    }
    
    
    //------------------------------------------------------------------
    // OnStepperFocusBlurAspectChanged
    //------------------------------------------------------------------
    
    @IBAction func OnStepperFocusBlurAspectChanged(_ sender: Any)
    {
        if ( (textFieldFocusBlurAspect.stringValue != "1.8" || stepperFocusBlurAspect.floatValue != 18) && (textFieldFocusBlurAspect.stringValue != "0.5" || stepperFocusBlurAspect.floatValue != 5) )
        {
            textFieldFocusBlurAspect.stringValue = String(format: "%.1f",stepperFocusBlurAspect.floatValue / 10)
            
            
            if ( checkFocusBlur.state.rawValue == 1 )
            {
                if ( timerPreview != nil )
                {
                    timerPreview.invalidate()
                }
                
                timerPreview = Timer.scheduledTimer( timeInterval: 0.2, target: self, selector: #selector(ViewController.UpdateImageEffect), userInfo: nil, repeats: false )
            }
            
            SignalProfileChanges()
            
        }
    }
    
    
    //------------------------------------------------------------------
    // OnMotionBlurChecked
    //------------------------------------------------------------------
    
    @IBAction func OnMotionBlurChecked(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnMotionBlurIntensityChanged
    //------------------------------------------------------------------
    
    @IBAction func OnMotionBlurIntensityChanged(_ sender: AnyObject)
    {
        if ( checkMotionBlur.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnMotionBlurAngleChanged
    //------------------------------------------------------------------
    
    @IBAction func OnMotionBlurAngleChanged(_ sender: AnyObject)
    {
        if ( checkMotionBlur.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnZoomBlurChecked
    //------------------------------------------------------------------
    
    @IBAction func OnZoomBlurChecked(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnZoomBlurIntensityChanged
    //------------------------------------------------------------------
    
    @IBAction func OnZoomBlurIntensityChanged(_ sender: AnyObject)
    {
        if ( checkZoomBlur.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnAutoCropSelected
    //------------------------------------------------------------------
    
    @IBAction func OnAutoCropSelected(_ sender: Any)
    {
        radioCustomCrop.state = .off
        
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnAutoCropFormatSelected
    //------------------------------------------------------------------
    
    @IBAction func OnAutoCropFormatSelected(_ sender: Any)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnCustomCropSelected
    //------------------------------------------------------------------
    
    @IBAction func OnCustomCropSelected(_ sender: Any)
    {
        radioAutoCrop.state = .off
        
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnOriginCornerSelected
    //------------------------------------------------------------------
    
    @IBAction func OnOriginCornerSelected(_ sender: Any)
    {

        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnCustomCropPixelsSelected
    //------------------------------------------------------------------
    
    @IBAction func OnCustomCropPixelsSelected(_ sender: Any)
    {
        radioCustomCropPercents.state = .off
        
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnCustomCropPixelsOriginXChanged
    //------------------------------------------------------------------
    
    @IBAction func OnCustomCropPixelsOriginXChanged(_ sender: Any)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnCustomCropPixelsOriginYChanged
    //------------------------------------------------------------------
    
    @IBAction func OnCustomCropPixelsOriginYChanged(_ sender: Any)
    {
        
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnCustomCropPixelsWidthChanged
    //------------------------------------------------------------------
    
    @IBAction func OnCustomCropPixelsWidthChanged(_ sender: Any)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnCustomCropPixelsHeightChanged
    //------------------------------------------------------------------
    
    @IBAction func OnCustomCropPixelsHeightChanged(_ sender: Any)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnCustomCropPercentsSelected
    //------------------------------------------------------------------
    
    @IBAction func OnCustomCropPercentsSelected(_ sender: Any)
    {
        radioCustomCropPixels.state = .off

        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnStepperCustomCropPercentsOriginXChanged
    //------------------------------------------------------------------
    
    @IBAction func OnStepperCustomCropPercentsOriginXChanged(_ sender: Any)
    {
        textFieldCustomCropPercentsOriginX.floatValue = stepperCustomCropPercentsOriginX.floatValue
        
        if ( timerPreview != nil )
        {
            timerPreview.invalidate()
        }

        timerPreview = Timer(timeInterval: 0.5, target: self, selector: #selector(ViewController.UpdateImageEffect), userInfo: nil, repeats: false)
        
        RunLoop.current.add(timerPreview, forMode: RunLoop.Mode.common)
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnStepperCustomCropPercentsOriginYChanged
    //------------------------------------------------------------------
    
    @IBAction func OnStepperCustomCropPercentsOriginYChanged(_ sender: Any)
    {
        textFieldCustomCropPercentsOriginY.floatValue = stepperCustomCropPercentsOriginY.floatValue
        if ( timerPreview != nil )
        {
            timerPreview.invalidate()
        }

        timerPreview = Timer(timeInterval: 0.5, target: self, selector: #selector(ViewController.UpdateImageEffect), userInfo: nil, repeats: false)
        
        RunLoop.current.add(timerPreview, forMode: RunLoop.Mode.common)
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnStepperCustomCropPercentsWidthChanged
    //------------------------------------------------------------------
    
    @IBAction func OnStepperCustomCropPercentsWidthChanged(_ sender: Any)
    {
        textFieldCustomCropPercentsWidth.floatValue = stepperCustomCropPercentsWidth.floatValue
        if ( timerPreview != nil )
        {
            timerPreview.invalidate()
        }
        
        timerPreview = Timer(timeInterval: 0.5, target: self, selector: #selector(ViewController.UpdateImageEffect), userInfo: nil, repeats: false)
        
        RunLoop.current.add(timerPreview, forMode: RunLoop.Mode.common)
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnStepperCustomCropPercentsHeightChanged
    //------------------------------------------------------------------
    
    @IBAction func OnStepperCustomCropPercentsHeightChanged(_ sender: Any)
    {
        textFieldCustomCropPercentsHeight.floatValue = stepperCustomCropPercentsHeight.floatValue
        if ( timerPreview != nil )
        {
            timerPreview.invalidate()
        }
        

        timerPreview = Timer(timeInterval: 0.5, target: self, selector: #selector(ViewController.UpdateImageEffect), userInfo: nil, repeats: false)
        
        RunLoop.current.add(timerPreview, forMode: RunLoop.Mode.common)
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnCropPreviewSelected
    //------------------------------------------------------------------
    
    @IBAction func OnCropPreviewSelected(_ sender: Any)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnCropReset
    //------------------------------------------------------------------
    
    
    @IBAction func OnCropReset(_ sender: Any)
    {
        radioAutoCrop.state = .off
        comboAutoCropFormat.selectItem(at: 0)
        radioCustomCrop.state = .on
        comboOriginCorner.selectItem(at: 0)
        radioCustomCropPixels.state = .off
        radioCustomCropPercents.state = .on
        textFieldCustomCropPixelsOriginX.floatValue = 0
        textFieldCustomCropPixelsOriginY.floatValue = 0
        textFieldCustomCropPixelsWidth.floatValue = 0
        textFieldCustomCropPixelsHeight.floatValue = 0
        textFieldCustomCropPercentsOriginX.floatValue = 0
        textFieldCustomCropPercentsOriginY.floatValue = 0
        stepperCustomCropPercentsOriginX.floatValue = 0
        stepperCustomCropPercentsOriginY.floatValue = 0
        textFieldCustomCropPercentsWidth.floatValue = 100
        textFieldCustomCropPercentsHeight.floatValue = 100
        stepperCustomCropPercentsWidth.floatValue = 100
        stepperCustomCropPercentsHeight.floatValue = 100
        checkCropPreview.state = .off
        
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // On3DTransformChecked
    //------------------------------------------------------------------
    
    @IBAction func On3DTransformChecked(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // On3DMatrixM11Changed
    //------------------------------------------------------------------
    
    @IBAction func On3DMatrixM11Changed(_ sender: AnyObject)
    {
        textField3DTransformM11.stringValue = FloatToFormattedString(stepper3DTransformM11.floatValue)
        
        if ( check3DTransform.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // On3DMatrixM12Changed
    //------------------------------------------------------------------
    
    @IBAction func On3DMatrixM12Changed(_ sender: AnyObject)
    {
        textField3DTransformM12.stringValue = FloatToFormattedString(stepper3DTransformM12.floatValue)
        
        if ( check3DTransform.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // On3DMatrixM13Changed
    //------------------------------------------------------------------
    
    @IBAction func On3DMatrixM13Changed(_ sender: AnyObject)
    {
        textField3DTransformM13.stringValue = FloatToFormattedString(stepper3DTransformM13.floatValue)
        
        if ( check3DTransform.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // On3DMatrixM14Changed
    //------------------------------------------------------------------
    
    @IBAction func On3DMatrixM14Changed(_ sender: AnyObject)
    {
        textField3DTransformM14.stringValue = FloatToFormattedString(stepper3DTransformM14.floatValue)
        
        if ( check3DTransform.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // On3DMatrixM21Changed
    //------------------------------------------------------------------
    
    @IBAction func On3DMatrixM21Changed(_ sender: AnyObject)
    {
        textField3DTransformM21.stringValue = FloatToFormattedString(stepper3DTransformM21.floatValue)
        
        if ( check3DTransform.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // On3DMatrixM22Changed
    //------------------------------------------------------------------
    
    @IBAction func On3DMatrixM22Changed(_ sender: AnyObject)
    {
        textField3DTransformM22.stringValue = FloatToFormattedString(stepper3DTransformM22.floatValue)
        
        if ( check3DTransform.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // On3DMatrixM23Changed
    //------------------------------------------------------------------
    
    @IBAction func On3DMatrixM23Changed(_ sender: AnyObject)
    {
        textField3DTransformM23.stringValue = FloatToFormattedString(stepper3DTransformM23.floatValue)
        
        if ( check3DTransform.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // On3DMatrixM24Changed
    //------------------------------------------------------------------
    
    @IBAction func On3DMatrixM24Changed(_ sender: AnyObject)
    {
        textField3DTransformM24.stringValue = FloatToFormattedString(stepper3DTransformM24.floatValue)
        
        if ( check3DTransform.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // On3DMatrixM31Changed
    //------------------------------------------------------------------
    
    @IBAction func On3DMatrixM31Changed(_ sender: AnyObject)
    {
        textField3DTransformM31.stringValue = FloatToFormattedString(stepper3DTransformM31.floatValue)
        
        if ( check3DTransform.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // On3DMatrixM32Changed
    //------------------------------------------------------------------
    
    @IBAction func On3DMatrixM32Changed(_ sender: AnyObject)
    {
        textField3DTransformM32.stringValue = FloatToFormattedString(stepper3DTransformM32.floatValue)
        
        if ( check3DTransform.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // On3DMatrixM33Changed
    //------------------------------------------------------------------
    
    @IBAction func On3DMatrixM33Changed(_ sender: AnyObject)
    {
        textField3DTransformM33.stringValue = FloatToFormattedString(stepper3DTransformM33.floatValue)
        
        if ( check3DTransform.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // On3DMatrixM34Changed
    //------------------------------------------------------------------
    
    @IBAction func On3DMatrixM34Changed(_ sender: AnyObject)
    {
        textField3DTransformM34.stringValue = FloatToFormattedString(stepper3DTransformM34.floatValue)
        
        if ( check3DTransform.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // On3DMatrixM41Changed
    //------------------------------------------------------------------
    
    @IBAction func On3DMatrixM41Changed(_ sender: AnyObject)
    {
        textField3DTransformM41.stringValue = FloatToFormattedString(stepper3DTransformM41.floatValue)
        
        if ( check3DTransform.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // On3DMatrixM42Changed
    //------------------------------------------------------------------
    
    @IBAction func On3DMatrixM42Changed(_ sender: AnyObject)
    {
        textField3DTransformM42.stringValue = FloatToFormattedString(stepper3DTransformM42.floatValue)
        
        if ( check3DTransform.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // On3DMatrixM43Changed
    //------------------------------------------------------------------
    
    @IBAction func On3DMatrixM43Changed(_ sender: AnyObject)
    {
        textField3DTransformM43.stringValue = FloatToFormattedString(stepper3DTransformM43.floatValue)
        
        if ( check3DTransform.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // On3DMatrixM44Changed
    //------------------------------------------------------------------
    
    @IBAction func On3DMatrixM44Changed(_ sender: AnyObject)
    {
        textField3DTransformM44.stringValue = FloatToFormattedString(stepper3DTransformM44.floatValue)
        
        if ( check3DTransform.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnRotateChecked
    //------------------------------------------------------------------
    
    @IBAction func OnRotateChecked(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnRotateAngleChanged
    //------------------------------------------------------------------
    
    @IBAction func OnRotateAngleChanged(_ sender: AnyObject)
    {
        if ( checkRotate.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnSwirlChecked
    //------------------------------------------------------------------
    
    @IBAction func OnSwirlChecked(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnSwirlRadiusChanged
    //------------------------------------------------------------------
    
    @IBAction func OnSwirlRadiusChanged(_ sender: AnyObject)
    {
        if ( checkSwirl.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnSwirlAngleChanged
    //------------------------------------------------------------------
    
    @IBAction func OnSwirlAngleChanged(_ sender: AnyObject)
    {
        if ( checkSwirl.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnGlassSphereChecked
    //------------------------------------------------------------------
    
    @IBAction func OnGlassSphereChecked(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnGlassSphereRadiusChanged
    //------------------------------------------------------------------
    
    @IBAction func OnGlassSphereRadiusChanged(_ sender: AnyObject)
    {
        if ( checkGlassSphere.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnGlassSphereRefractionChanged
    //------------------------------------------------------------------
    
    @IBAction func OnGlassSphereRefractionChanged(_ sender: AnyObject)
    {
        if ( checkGlassSphere.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnTextWatermarkChecked
    //------------------------------------------------------------------
    
    @IBAction func OnTextWatermarkChecked(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnTextChanged
    //------------------------------------------------------------------
    
    @IBAction func OnTextChanged(_ sender: Any)
    {
        if ( checkTextWatermark.state.rawValue == 1 )
        {
            if ( textFieldText.stringValue != stateImagesPath[currenState].components(separatedBy: CharacterSet.newlines)[80] )
            {
                UpdateImageEffect()
            }
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnTextColorChanged
    //------------------------------------------------------------------
    
    @IBAction func OnTextColorChanged(_ sender: AnyObject)
    {
        if ( checkTextWatermark.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnTextFontTypeSelected
    //------------------------------------------------------------------
    
    @IBAction func OnTextFontTypeSelected(_ sender: AnyObject)
    {
        if ( checkTextWatermark.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnTextFieldTextFontSizeChanged
    //------------------------------------------------------------------
    
    @IBAction func OnTextFieldTextFontSizeChanged(_ sender: AnyObject)
    {
        stepperTextFontSize.floatValue = textFieldTextFontSize.floatValue
        
        if ( checkTextWatermark.state.rawValue == 1 )
        {
            if ( textFieldTextFontSize.stringValue != stateImagesPath[currenState].components(separatedBy: CharacterSet.newlines)[86] )
            {
                UpdateImageEffect()
            }
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnStepperTextFontSizeChanged
    //------------------------------------------------------------------
    
    @IBAction func OnStepperTextFontSizeChanged(_ sender: AnyObject)
    {
        textFieldTextFontSize.floatValue = stepperTextFontSize.floatValue
        
        if ( checkTextWatermark.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnTextFieldTextOpacityChanged
    //------------------------------------------------------------------
    
    @IBAction func OnTextFieldTextOpacityChanged(_ sender: AnyObject)
    {
        stepperTextOpacity.floatValue = textFieldTextOpacity.floatValue
        
        if ( checkTextWatermark.state.rawValue == 1 )
        {
            if ( textFieldTextOpacity.stringValue != stateImagesPath[currenState].components(separatedBy: CharacterSet.newlines)[88] )
            {
                UpdateImageEffect()
            }
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnStepperTextOpacityChanged
    //------------------------------------------------------------------
    
    @IBAction func OnStepperTextOpacityChanged(_ sender: AnyObject)
    {
        textFieldTextOpacity.floatValue = stepperTextOpacity.floatValue
        
        if ( checkTextWatermark.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnTextShadowChecked
    //------------------------------------------------------------------
    
    @IBAction func OnTextShadowChecked(_ sender: AnyObject)
    {
        if ( checkTextWatermark.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnTextPositionSelected
    //------------------------------------------------------------------
    
    @IBAction func OnTextPositionSelected(_ sender: AnyObject)
    {
        if ( checkTextWatermark.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnTextStrokeChecked
    //------------------------------------------------------------------
    
    @IBAction func OnTextStrokeChecked(_ sender: AnyObject)
    {
        if ( checkTextWatermark.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnTextFieldTextXOffsetChanged
    //------------------------------------------------------------------
    
    @IBAction func OnTextFieldTextXOffsetChanged(_ sender: AnyObject)
    {
        stepperTextXOffset.floatValue = textFieldTextXOffset.floatValue
        
        if ( checkTextWatermark.state.rawValue == 1 )
        {
            if ( textFieldTextXOffset.stringValue != stateImagesPath[currenState].components(separatedBy: CharacterSet.newlines)[93] )
            {
                UpdateImageEffect()
            }
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnStepperTextXOffsetChanged
    //------------------------------------------------------------------
    
    @IBAction func OnStepperTextXOffsetChanged(_ sender: AnyObject)
    {
        textFieldTextXOffset.floatValue = stepperTextXOffset.floatValue
        
        if ( checkTextWatermark.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnTextFieldTextYOffsetChanged
    //------------------------------------------------------------------
    
    @IBAction func OnTextFieldTextYOffsetChanged(_ sender: AnyObject)
    {
        stepperTextYOffset.floatValue = textFieldTextYOffset.floatValue
        
        if ( checkTextWatermark.state.rawValue == 1 )
        {
            if ( textFieldTextYOffset.stringValue != stateImagesPath[currenState].components(separatedBy: CharacterSet.newlines)[95] )
            {
                UpdateImageEffect()
            }
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnStepperTextYOffsetChanged
    //------------------------------------------------------------------
    
    @IBAction func OnStepperTextYOffsetChanged(_ sender: AnyObject)
    {
        textFieldTextYOffset.floatValue = stepperTextYOffset.floatValue
        
        if ( checkTextWatermark.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnImageWatermarkChecked
    //------------------------------------------------------------------
    
    @IBAction func OnImageWatermarkChecked(_ sender: AnyObject)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnSelectLogo
    //------------------------------------------------------------------
    
    @IBAction func OnSelectLogo(_ sender: AnyObject)
    {
        let selectImageDialog: NSOpenPanel = NSOpenPanel()
        selectImageDialog.allowsMultipleSelection = false
        selectImageDialog.canChooseDirectories = false
        selectImageDialog.canCreateDirectories = false
        selectImageDialog.canChooseFiles = true
        selectImageDialog.allowedFileTypes = ["png","jpg","jpeg"]
        
        if ( UserDefaults.standard.object(forKey: "SelectLogoLastPath") != nil )
        {
            selectImageDialog.directoryURL = URL(fileURLWithPath: UserDefaults.standard.object(forKey: "SelectLogoLastPath") as! String, isDirectory: true)
        }
        
        let opt = selectImageDialog.runModal()
        
        if ( opt == NSApplication.ModalResponse.cancel )
        {
            return
        }
        
        UserDefaults.standard.set(selectImageDialog.url?.deletingLastPathComponent().path, forKey: "SelectLogoLastPath")
        UserDefaults.standard.synchronize()
        
        let path = selectImageDialog.url?.path
        
        // Ne asiguram ca a fost aleasa o imagine
        if ( path != nil )
        {
            logo = ImageTools.BringImageToActualSize(NSImage(contentsOfFile: path!)!, url: URL(fileURLWithPath: path!) as NSURL)
            textFieldImage.stringValue = URL(fileURLWithPath: path!).lastPathComponent
            
            if ( checkImageWatermark.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
        }
    }
    
    
    //------------------------------------------------------------------
    // OnTextFieldImageScaleChanged
    //------------------------------------------------------------------
    
    @IBAction func OnTextFieldImageScaleChanged(_ sender: AnyObject)
    {
        stepperImageScale.floatValue = textFieldImageScale.floatValue
        
        if ( checkImageWatermark.state.rawValue == 1 )
        {
            if ( textFieldImageScale.stringValue != stateImagesPath[currenState].components(separatedBy: CharacterSet.newlines)[99] )
            {
                UpdateImageEffect()
            }
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnStepperImageScaleChanged
    //------------------------------------------------------------------
    
    @IBAction func OnStepperImageScaleChanged(_ sender: AnyObject)
    {
        textFieldImageScale.floatValue = stepperImageScale.floatValue
        
        if ( checkImageWatermark.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnTextFieldImageOpacityChanged
    //------------------------------------------------------------------
    
    @IBAction func OnTextFieldImageOpacityChanged(_ sender: AnyObject)
    {
        stepperImageOpacity.floatValue = textFieldImageOpacity.floatValue
        
        if ( checkImageWatermark.state.rawValue == 1 )
        {
            if ( textFieldImageOpacity.stringValue != stateImagesPath[currenState].components(separatedBy: CharacterSet.newlines)[101] )
            {
                UpdateImageEffect()
            }
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnStepperImageOpacityChanged
    //------------------------------------------------------------------
    
    @IBAction func OnStepperImageOpacityChanged(_ sender: AnyObject)
    {
        textFieldImageOpacity.floatValue = stepperImageOpacity.floatValue
        
        if ( checkImageWatermark.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnImagePositionSelected
    //------------------------------------------------------------------
    
    @IBAction func OnImagePositionSelected(_ sender: AnyObject)
    {
        if ( checkImageWatermark.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnTextFieldImageXOffsetChanged
    //------------------------------------------------------------------
    
    @IBAction func OnTextFieldImageXOffsetChanged(_ sender: AnyObject)
    {
        stepperImageXOffset.floatValue = textFieldImageXOffset.floatValue
        
        if ( checkImageWatermark.state.rawValue == 1 )
        {
            if ( textFieldImageXOffset.stringValue != stateImagesPath[currenState].components(separatedBy: CharacterSet.newlines)[104] )
            {
                UpdateImageEffect()
            }
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnStepperImageXOffsetChanged
    //------------------------------------------------------------------
    
    @IBAction func OnStepperImageXOffsetChanged(_ sender: AnyObject)
    {
        textFieldImageXOffset.floatValue = stepperImageXOffset.floatValue
        
        if ( checkImageWatermark.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnTextFieldImageYOffsetChanged
    //------------------------------------------------------------------
    
    @IBAction func OnTextFieldImageYOffsetChanged(_ sender: AnyObject)
    {
        stepperImageYOffset.floatValue = textFieldImageYOffset.floatValue
        
        if ( checkImageWatermark.state.rawValue == 1 )
        {
            if ( textFieldImageYOffset.stringValue != stateImagesPath[currenState].components(separatedBy: CharacterSet.newlines)[106] )
            {
                UpdateImageEffect()
            }
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnStepperImageYOffsetChanged
    //------------------------------------------------------------------
    
    @IBAction func OnStepperImageYOffsetChanged(_ sender: AnyObject)
    {
        textFieldImageYOffset.floatValue = stepperImageYOffset.floatValue
        
        if ( checkImageWatermark.state.rawValue == 1 )
        {
            UpdateImageEffect()
        }
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnResetAdjustments
    //------------------------------------------------------------------
    
    @IBAction func OnResetAdjustments(_ sender: AnyObject)
    {
        if ( sliderBrightness.floatValue != 0 || sliderExposure.floatValue != 0 || sliderContrast.floatValue != 1.0 || sliderSaturation.floatValue != 1.0 || sliderGamma.floatValue != 1.0 || sliderHue.floatValue != 0 || sliderRed.floatValue != 1.0 || sliderGreen.floatValue != 1.0 || sliderBlue.floatValue != 1.0 )
        {
            sliderBrightness.floatValue = 0
            sliderExposure.floatValue = 0
            sliderContrast.floatValue = 1.0
            sliderSaturation.floatValue = 1.0
            sliderGamma.floatValue = 1.0
            sliderHue.floatValue = 0
            sliderRed.floatValue = 1.0
            sliderGreen.floatValue = 1.0
            sliderBlue.floatValue = 1.0
            
            UpdateImageEffect()
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnResetSepia
    //------------------------------------------------------------------
    
    @IBAction func OnResetSepia(_ sender: AnyObject)
    {
        if ( sliderSepiaIntensity.floatValue != 1.0 )
        {
            sliderSepiaIntensity.floatValue = 1.0
            
            if ( checkSepia.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnResetCartoon
    //------------------------------------------------------------------
    
    @IBAction func OnResetCartoon(_ sender: AnyObject)
    {
        if ( sliderCartoonBlur.floatValue != 2.0 || sliderCartoonThreshold.floatValue != 0.2 || sliderCartoonQuantization.floatValue != 10.0 )
        {
            sliderCartoonBlur.floatValue = 2.0
            sliderCartoonThreshold.floatValue = 0.2
            sliderCartoonQuantization.floatValue = 10.0
            
            if ( checkCartoon.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnResetOilPainting
    //------------------------------------------------------------------
    
    @IBAction func OnResetOilPainting(_ sender: AnyObject)
    {
        if ( sliderOilPaintingIntensity.floatValue != 4.0 )
        {
            sliderOilPaintingIntensity.floatValue = 4.0
            
            if ( checkOilPainting.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnResetVignette
    //------------------------------------------------------------------
    
    @IBAction func OnResetVignette(_ sender: AnyObject)
    {
        if ( sliderVignetteRadius.floatValue != 0 )
        {
            sliderVignetteRadius.floatValue = 0
            
            if ( checkVignette.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnResetPixellate
    //------------------------------------------------------------------
    
    @IBAction func OnResetPixellate(_ sender: AnyObject)
    {
        if ( sliderPixellatePixelSize.floatValue != 0.02 )
        {
            sliderPixellatePixelSize.floatValue = 0.02
            
            if ( checkPixellate.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnResetHalftone
    //------------------------------------------------------------------
    
    @IBAction func OnResetHalftone(_ sender: AnyObject)
    {
        if ( sliderHalftoneDotSize.floatValue != 0.02 )
        {
            sliderHalftoneDotSize.floatValue = 0.02
            
            if ( checkHalftone.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnResetPolkaDot
    //------------------------------------------------------------------
    
    @IBAction func OnResetPolkaDot(_ sender: Any)
    {
        if ( sliderPolkaDot.floatValue != 0.1 )
        {
            sliderPolkaDot.floatValue = 0.1
            
            if ( checkPolkaDot.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
            SignalProfileChanges()
        }

    }
    
    //------------------------------------------------------------------
    // OnResetBlur
    //------------------------------------------------------------------
    
    @IBAction func OnResetBlur(_ sender: AnyObject)
    {
        if ( sliderBlurIntensity.floatValue != 35.0 )
        {
            sliderBlurIntensity.floatValue = 35.0
            
            if ( checkBlur.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnResetCircleBlur
    //------------------------------------------------------------------
    
    @IBAction func OnResetCircleBlur(_ sender: AnyObject)
    {
        if ( sliderCircleBlurIntensity.floatValue != 15.0 || sliderCircleBlurRadius.floatValue != 0.2 ||
            stepperCircleBlurCenterX.floatValue != 50.0 ||
            stepperCircleBlurCenterY.floatValue != 50.0)
        {
            sliderCircleBlurIntensity.floatValue = 15.0
            sliderCircleBlurRadius.floatValue = 0.2
            textFieldCircleBlurCenterX.floatValue = 50.0
            stepperCircleBlurCenterX.floatValue = 50.0
            textFieldCircleBlurCenterY.floatValue = 50.0
            stepperCircleBlurCenterY.floatValue = 50.0
            
            if ( checkCircleBlur.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnResetFocusBlur
    //------------------------------------------------------------------
    
    @IBAction func OnResetFocusBlur(_ sender: AnyObject)
    {
        if ( sliderFocusBlurIntensity.floatValue != 25.0 || sliderFocusBlurRadius.floatValue != 0.6 || sliderFocusBlurEdge.floatValue != 0.4 || stepperFocusBlurCenterX.floatValue != 50.0 || stepperFocusBlurCenterY.floatValue != 50.0 || stepperFocusBlurAspect.floatValue != 10.0)
        {
            sliderFocusBlurIntensity.floatValue = 25.0
            sliderFocusBlurRadius.floatValue = 0.6
            sliderFocusBlurEdge.floatValue = 0.4
            
            textFieldFocusBlurCenterX.floatValue = 50.0
            stepperFocusBlurCenterX.floatValue = 50.0
            textFieldFocusBlurCenterY.floatValue = 50.0
            stepperFocusBlurCenterY.floatValue = 50.0
            textFieldFocusBlurAspect.floatValue = 1.0
            stepperFocusBlurAspect.floatValue = 10.0
            
            if ( checkFocusBlur.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnResetMotionBlur
    //------------------------------------------------------------------
    
    @IBAction func OnResetMotionBlur(_ sender: AnyObject)
    {
        if ( sliderMotionBlurIntensity.floatValue != 40.0 || sliderMotionBlurAngle.floatValue != 0 )
        {
            sliderMotionBlurIntensity.floatValue = 40.0
            sliderMotionBlurAngle.floatValue = 0
            
            if ( checkMotionBlur.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnResetZoomBlur
    //------------------------------------------------------------------
    
    @IBAction func OnResetZoomBlur(_ sender: AnyObject)
    {
        if ( sliderZoomBlurIntensity.floatValue != 1.0 )
        {
            sliderZoomBlurIntensity.floatValue = 1.0
            
            if ( checkZoomBlur.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnReset3DTransform
    //------------------------------------------------------------------
    
    @IBAction func OnReset3DTransform(_ sender: AnyObject)
    {
        if ( stepper3DTransformM11.floatValue != 1 || stepper3DTransformM12.floatValue != 0 || stepper3DTransformM13.floatValue != 0 || stepper3DTransformM14.floatValue != 0 || stepper3DTransformM21.floatValue != 0 || stepper3DTransformM22.floatValue != 1 || stepper3DTransformM23.floatValue != 0 || stepper3DTransformM24.floatValue != 0 || stepper3DTransformM31.floatValue != 0 || stepper3DTransformM32.floatValue != 0 || stepper3DTransformM33.floatValue != 1 || stepper3DTransformM34.floatValue != 0 || stepper3DTransformM41.floatValue != 0 || stepper3DTransformM42.floatValue != 0 || stepper3DTransformM43.floatValue != 0 || stepper3DTransformM44.floatValue != 1 )
        {
            textField3DTransformM11.stringValue = "1.00"
            textField3DTransformM12.stringValue = "0"
            textField3DTransformM13.stringValue = "0"
            textField3DTransformM14.stringValue = "0"
            textField3DTransformM21.stringValue = "0"
            textField3DTransformM22.stringValue = "1.00"
            textField3DTransformM23.stringValue = "0"
            textField3DTransformM24.stringValue = "0"
            textField3DTransformM31.stringValue = "0"
            textField3DTransformM32.stringValue = "0"
            textField3DTransformM33.stringValue = "1.00"
            textField3DTransformM34.stringValue = "0"
            textField3DTransformM41.stringValue = "0"
            textField3DTransformM42.stringValue = "0"
            textField3DTransformM43.stringValue = "0"
            textField3DTransformM44.stringValue = "1.00"
            stepper3DTransformM11.floatValue = 1
            stepper3DTransformM12.floatValue = 0
            stepper3DTransformM13.floatValue = 0
            stepper3DTransformM14.floatValue = 0
            stepper3DTransformM21.floatValue = 0
            stepper3DTransformM22.floatValue = 1
            stepper3DTransformM23.floatValue = 0
            stepper3DTransformM24.floatValue = 0
            stepper3DTransformM31.floatValue = 0
            stepper3DTransformM32.floatValue = 0
            stepper3DTransformM33.floatValue = 1
            stepper3DTransformM34.floatValue = 0
            stepper3DTransformM41.floatValue = 0
            stepper3DTransformM42.floatValue = 0
            stepper3DTransformM43.floatValue = 0
            stepper3DTransformM44.floatValue = 1
            
            if ( check3DTransform.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnResetRotate
    //------------------------------------------------------------------
    
    @IBAction func OnResetRotate(_ sender: AnyObject)
    {
        if ( sliderRotateAngle.floatValue != 0 )
        {
            sliderRotateAngle.floatValue = 0
            
            if ( checkRotate.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnResetSwirl
    //------------------------------------------------------------------
    
    @IBAction func OnResetSwirl(_ sender: AnyObject)
    {
        if ( sliderSwirlRadius.floatValue != 0.5 || sliderSwirlAngle.floatValue != 1.0 )
        {
            sliderSwirlRadius.floatValue = 0.5
            sliderSwirlAngle.floatValue = 1.0
            
            if ( checkSwirl.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnResetGlassSphere
    //------------------------------------------------------------------
    
    @IBAction func OnResetGlassSphere(_ sender: AnyObject)
    {
        if ( sliderGlassSphereRadius.floatValue != 0.25 || sliderGlassSphereRefraction.floatValue != 0.71 )
        {
            sliderGlassSphereRadius.floatValue = 0.25
            sliderGlassSphereRefraction.floatValue = 0.71
            
            if ( checkGlassSphere.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnResetTextWatermark
    //------------------------------------------------------------------
    
    @IBAction func OnResetTextWatermark(_ sender: AnyObject)
    {
        if ( textFieldText.stringValue != "Copyright © ImageForge Studio" || colorWellTextColor.color != NSColor.white || comboTextFontType.indexOfSelectedItem != 12 || textFieldTextFontSize.floatValue != 80 || stepperTextFontSize.floatValue != 80 || textFieldTextOpacity.floatValue != 70 || stepperTextOpacity.floatValue != 70 || checkTextShadow.state.rawValue != 0 || comboTextPosition.indexOfSelectedItem != 0 || checkTextStroke.state.rawValue != 0 || textFieldTextXOffset.floatValue != 0 || stepperTextXOffset.floatValue != 0 || textFieldTextYOffset.floatValue != 0 || stepperTextYOffset.floatValue != 0 )
        {
            textFieldText.stringValue = "Copyright © ImageForge Studio"
            colorWellTextColor.color = NSColor.white
            comboTextFontType.selectItem(at: 12)
            textFieldTextFontSize.floatValue = 80
            stepperTextFontSize.floatValue = 80
            textFieldTextOpacity.floatValue = 70
            stepperTextOpacity.floatValue = 70
            checkTextShadow.state = convertToNSControlStateValue(0)
            comboTextPosition.selectItem(at: 0)
            checkTextStroke.state = convertToNSControlStateValue(0)
            textFieldTextXOffset.floatValue = 0
            stepperTextXOffset.floatValue = 0
            textFieldTextYOffset.floatValue = 0
            stepperTextYOffset.floatValue = 0
            
            if ( checkTextWatermark.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnResetImageWatermark
    //------------------------------------------------------------------
    
    @IBAction func OnResetImageWatermark(_ sender: AnyObject)
    {
        if ( textFieldImage.stringValue != "" || textFieldImageScale.floatValue != 100 || stepperImageScale.floatValue != 100 || textFieldImageOpacity.floatValue != 70 || stepperImageOpacity.floatValue != 70 || comboImagePosition.indexOfSelectedItem != 1 || textFieldImageXOffset.floatValue != 0 || stepperImageXOffset.floatValue != 0 || textFieldImageYOffset.floatValue != 0 || stepperImageYOffset.floatValue != 0 )
        {
            textFieldImage.stringValue = ""
            logo = NSImage()
            textFieldImageScale.floatValue = 100
            stepperImageScale.floatValue = 100
            textFieldImageOpacity.floatValue = 70
            stepperImageOpacity.floatValue = 70
            comboImagePosition.selectItem(at: 1)
            textFieldImageXOffset.floatValue = 0
            stepperImageXOffset.floatValue = 0
            textFieldImageYOffset.floatValue = 0
            stepperImageYOffset.floatValue = 0
            
            if ( checkImageWatermark.state.rawValue == 1 )
            {
                UpdateImageEffect()
            }
            SignalProfileChanges()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnFormatSelected
    //------------------------------------------------------------------
    
    @IBAction func OnFormatSelected(_ sender: AnyObject)
    {
        if ( ExportRequiresPro() )
        {
            PresentProPrompt(for: .professionalExport)
            comboFormat.selectItem(withTitle: "JPG")
        }
        
        if ( comboFormat.indexOfSelectedItem == 0 || comboFormat.indexOfSelectedItem == 1 || comboFormat.indexOfSelectedItem == 2 || comboFormat.indexOfSelectedItem == 3 || comboFormat.indexOfSelectedItem == 4 )
        {
            sliderQuality.isEnabled = true
        }
        else
        {
            sliderQuality.isEnabled = false
        }
        
        SaveCurrentState()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnQualityChanged
    //------------------------------------------------------------------
    
    @IBAction func OnQualityChanged(_ sender: AnyObject)
    {
        if ( sliderQuality.floatValue > 1 )
        {
            labelQuality.stringValue = String(Int(floor(Double(sliderQuality.floatValue))))
        }
        else
        {
            labelQuality.stringValue = "1"
        }
        SaveCurrentState()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // OnWidthChanged
    //------------------------------------------------------------------
    
    @IBAction func OnWidthChanged(_ sender: AnyObject)
    {
        if ( imageView.image != nil )
        {
            if ( checkKeepAspect.state.rawValue == 1 )
            {
                var imageAspectRatio : Float = 1.0
                
                if ( originalImageSize.width > 0 && originalImageSize.height > 0 )
                {
                    imageAspectRatio = Float((self.currentImage.size.width) / (self.currentImage.size.height))
                }
                
                textFieldHeight.stringValue = String(Int(round(textFieldWidth.floatValue / imageAspectRatio)))
            }
            SaveCurrentState()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnHeightChanged
    //------------------------------------------------------------------
    
    @IBAction func OnHeightChanged(_ sender: AnyObject)
    {
        if ( imageView.image != nil )
        {
            if ( checkKeepAspect.state.rawValue == 1 )
            {
                var imageAspectRatio : Float = 1.0
                
                if ( originalImageSize.width > 0 && originalImageSize.height > 0 )
                {
                    imageAspectRatio = Float((self.currentImage.size.width) / (self.currentImage.size.height))
                }
                
                textFieldWidth.stringValue = String(Int(round(textFieldHeight.floatValue * imageAspectRatio)))
            }
            SaveCurrentState()
        }
    }
    
    
    //------------------------------------------------------------------
    // OnKeepAspectChecked
    //------------------------------------------------------------------
    
    @IBAction func OnKeepAspectChecked(_ sender: AnyObject)
    {
        if ( checkKeepAspect.state.rawValue == 0 )
        {
            let alert: NSAlert = NSAlert()
            alert.messageText = ""
            alert.informativeText = "NOTE: Deactivating this option can result in a distorted output image."
            alert.alertStyle = NSAlert.Style.informational
            alert.addButton(withTitle: "OK")
            alert.runModal()
        }
        SaveCurrentState()
    }
    
    
    //------------------------------------------------------------------
    // OnResetWidthHeight
    //------------------------------------------------------------------
    
    @IBAction func OnResetWidthHeight(_ sender: AnyObject)
    {
        if ( Float(textFieldWidth.stringValue) != Float(originalImageSize.width) || Float(textFieldHeight.stringValue) != Float(originalImageSize.height) )
        {
            UpdateImageSize()
            SaveCurrentState()
        }
    }
    
    
    //------------------------------------------------------------------
    // ResetInterface
    //------------------------------------------------------------------
    
    func ResetInterface()
    {
        originalImagePath = String()
        currentImage = NSImage()
        originalImageName = String()
        originalImageSize = NSSize()
        logo = NSImage()
        
        tabView.selectTabViewItem(at: 0)
        lastSelectedTab = 0
        
        sliderBrightness.floatValue = 0
        sliderExposure.floatValue = 0
        sliderContrast.floatValue = 1.0
        sliderSaturation.floatValue = 1.0
        sliderGamma.floatValue = 1.0
        sliderHue.floatValue = 0
        sliderRed.floatValue = 1.0
        sliderGreen.floatValue = 1.0
        sliderBlue.floatValue = 1.0
        
        checkTextWatermark.state = convertToNSControlStateValue(0)
        textFieldText.stringValue = "Copyright © ImageForge Studio"
        colorWellTextColor.color = NSColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
        comboTextFontType.selectItem(at: 12)
        textFieldTextFontSize.floatValue = 80
        stepperTextFontSize.floatValue = 80
        textFieldTextOpacity.floatValue = 70
        stepperTextOpacity.floatValue = 70
        checkTextShadow.state = convertToNSControlStateValue(0)
        comboTextPosition.selectItem(at: 0)
        checkTextStroke.state = convertToNSControlStateValue(0)
        textFieldTextXOffset.floatValue = 0
        stepperTextXOffset.floatValue = 0
        textFieldTextYOffset.floatValue = 0
        stepperTextYOffset.floatValue = 0
        checkImageWatermark.state = convertToNSControlStateValue(0)
        textFieldImage.stringValue = ""
        textFieldImageScale.floatValue = 100
        stepperImageScale.floatValue = 100
        textFieldImageOpacity.floatValue = 70
        stepperImageOpacity.floatValue = 70
        comboImagePosition.selectItem(at: 1)
        textFieldImageXOffset.floatValue = 0
        stepperImageXOffset.floatValue = 0
        textFieldImageYOffset.floatValue = 0
        stepperImageYOffset.floatValue = 0
        
        checkBlackWhite.state = convertToNSControlStateValue(0)
        comboBlackAndWhite.selectItem(at: 0)
        checkColor.state = .off
        comboColor.selectItem(at: 0)
        checkSepia.state = convertToNSControlStateValue(0)
        sliderSepiaIntensity.floatValue = 1.0
        checkCartoon.state = convertToNSControlStateValue(0)
        sliderCartoonBlur.floatValue = 2.0
        sliderCartoonThreshold.floatValue = 0.2
        sliderCartoonQuantization.floatValue = 10.0
        checkOilPainting.state = convertToNSControlStateValue(0)
        sliderOilPaintingIntensity.floatValue = 4.0
        checkVignette.state = convertToNSControlStateValue(0)
        sliderVignetteRadius.floatValue = 0
        checkPixellate.state = convertToNSControlStateValue(0)
        sliderPixellatePixelSize.floatValue = 0.02
        checkHalftone.state = convertToNSControlStateValue(0)
        sliderHalftoneDotSize.floatValue = 0.02
        checkPolkaDot.state = .off
        sliderPolkaDot.floatValue = 0.1
        
        checkBlur.state = convertToNSControlStateValue(0)
        sliderBlurIntensity.floatValue = 35.0
        checkCircleBlur.state = convertToNSControlStateValue(0)
        sliderCircleBlurIntensity.floatValue = 15.0
        sliderCircleBlurRadius.floatValue = 0.2
        textFieldCircleBlurCenterX.floatValue = 50.0
        stepperCircleBlurCenterX.floatValue = 50.0
        textFieldCircleBlurCenterY.floatValue = 50.0
        stepperCircleBlurCenterY.floatValue = 50.0
        checkFocusBlur.state = convertToNSControlStateValue(0)
        sliderFocusBlurIntensity.floatValue = 25.0
        sliderFocusBlurRadius.floatValue = 0.6
        sliderFocusBlurEdge.floatValue = 0.4
        textFieldFocusBlurCenterX.floatValue = 50.0
        stepperFocusBlurCenterX.floatValue = 50.0
        textFieldFocusBlurCenterY.floatValue = 50.0
        stepperFocusBlurCenterY.floatValue = 50.0
        textFieldFocusBlurAspect.floatValue = 1.0
        stepperFocusBlurAspect.floatValue = 10.0
        checkMotionBlur.state = convertToNSControlStateValue(0)
        sliderMotionBlurIntensity.floatValue = 40.0
        sliderMotionBlurAngle.floatValue = 0
        checkZoomBlur.state = convertToNSControlStateValue(0)
        sliderZoomBlurIntensity.floatValue = 1.0
        
        radioAutoCrop.state = .off
        comboAutoCropFormat.selectItem(at: 0)
        radioCustomCrop.state = .on
        comboOriginCorner.selectItem(at: 0)
        radioCustomCropPixels.state = .off
        radioCustomCropPercents.state = .on
        textFieldCustomCropPixelsOriginX.floatValue = 0
        textFieldCustomCropPixelsOriginY.floatValue = 0
        textFieldCustomCropPixelsWidth.floatValue = 0
        textFieldCustomCropPixelsHeight.floatValue = 0
        textFieldCustomCropPercentsOriginX.floatValue = 0
        textFieldCustomCropPercentsOriginY.floatValue = 0
        stepperCustomCropPercentsOriginX.floatValue = 0
        stepperCustomCropPercentsOriginY.floatValue = 0
        textFieldCustomCropPercentsWidth.floatValue = 100
        textFieldCustomCropPercentsHeight.floatValue = 100
        stepperCustomCropPercentsWidth.floatValue = 100
        stepperCustomCropPercentsHeight.floatValue = 100
        checkCropPreview.state = .off
        
        check3DTransform.state = convertToNSControlStateValue(0)
        textField3DTransformM11.stringValue = "1.00"
        textField3DTransformM12.stringValue = "0"
        textField3DTransformM13.stringValue = "0"
        textField3DTransformM14.stringValue = "0"
        textField3DTransformM21.stringValue = "0"
        textField3DTransformM22.stringValue = "1.00"
        textField3DTransformM23.stringValue = "0"
        textField3DTransformM24.stringValue = "0"
        textField3DTransformM31.stringValue = "0"
        textField3DTransformM32.stringValue = "0"
        textField3DTransformM33.stringValue = "1.00"
        textField3DTransformM34.stringValue = "0"
        textField3DTransformM41.stringValue = "0"
        textField3DTransformM42.stringValue = "0"
        textField3DTransformM43.stringValue = "0"
        textField3DTransformM44.stringValue = "1.00"
        stepper3DTransformM11.floatValue = 1
        stepper3DTransformM12.floatValue = 0
        stepper3DTransformM13.floatValue = 0
        stepper3DTransformM14.floatValue = 0
        stepper3DTransformM21.floatValue = 0
        stepper3DTransformM22.floatValue = 1
        stepper3DTransformM23.floatValue = 0
        stepper3DTransformM24.floatValue = 0
        stepper3DTransformM31.floatValue = 0
        stepper3DTransformM32.floatValue = 0
        stepper3DTransformM33.floatValue = 1
        stepper3DTransformM34.floatValue = 0
        stepper3DTransformM41.floatValue = 0
        stepper3DTransformM42.floatValue = 0
        stepper3DTransformM43.floatValue = 0
        stepper3DTransformM44.floatValue = 1
        checkRotate.state = convertToNSControlStateValue(0)
        sliderRotateAngle.floatValue = 0
        checkSwirl.state = convertToNSControlStateValue(0)
        sliderSwirlRadius.floatValue = 0.5
        sliderSwirlAngle.floatValue = 1.0
        checkGlassSphere.state = convertToNSControlStateValue(0)
        sliderGlassSphereRadius.floatValue = 0.25
        sliderGlassSphereRefraction.floatValue = 0.71
        
        comboFormat.selectItem(at: 0)
        sliderQuality.isEnabled = true
        sliderQuality.floatValue = 80
        labelQuality.stringValue = "80"
        checkKeepAspect.state = convertToNSControlStateValue(1)
        checkKeepExifInfo.state = FeatureAccess.shared.isEnabled(.metadataPreservation) ? .on : .off
        ApplyFeatureAccessToInterface()
        
        buttonSaveImage.isEnabled = false
        progressIndicator.isHidden = true
        
        imageView.image = NSImage()
        UpdatePreviewEmptyState()
        UpdateImageSize()
    }
    
    
    //------------------------------------------------------------------
    // SaveProfile
    //------------------------------------------------------------------
    
    func SaveProfile()
    {
        do
        {
            try FileManager.default.removeItem(atPath: currentProfilePath)
        }
        catch let error as NSError
        {
            print("Remove failed: \(error)")
        }
        
        var text = String()
        text = text + String(sliderBrightness.floatValue) + "\n"
        text = text + String(sliderExposure.floatValue) + "\n"
        text = text + String(sliderContrast.floatValue) + "\n"
        text = text + String(sliderSaturation.floatValue) + "\n"
        text = text + String(sliderGamma.floatValue) + "\n"
        text = text + String(sliderHue.floatValue) + "\n"
        text = text + String(sliderRed.floatValue) + "\n"
        text = text + String(sliderGreen.floatValue) + "\n"
        text = text + String(sliderBlue.floatValue) + "\n"
        
        text = text + String(checkBlackWhite.state.rawValue) + "\n"
        text = text + String(checkSepia.state.rawValue) + "\n"
        text = text + String(sliderSepiaIntensity.floatValue) + "\n"
        text = text + String(checkCartoon.state.rawValue) + "\n"
        text = text + String(sliderCartoonBlur.floatValue) + "\n"
        text = text + String(sliderCartoonThreshold.floatValue) + "\n"
        text = text + String(sliderCartoonQuantization.floatValue) + "\n"
        text = text + String(checkOilPainting.state.rawValue) + "\n"
        text = text + String(sliderOilPaintingIntensity.floatValue) + "\n"
        text = text + String(checkVignette.state.rawValue) + "\n"
        text = text + String(sliderVignetteRadius.floatValue) + "\n"
        text = text + String(checkPixellate.state.rawValue) + "\n"
        text = text + String(sliderPixellatePixelSize.floatValue) + "\n"
        text = text + String(checkHalftone.state.rawValue) + "\n"
        text = text + String(sliderHalftoneDotSize.floatValue) + "\n"
        
        text = text + String(checkBlur.state.rawValue) + "\n"
        text = text + String(sliderBlurIntensity.floatValue) + "\n"
        text = text + String(checkCircleBlur.state.rawValue) + "\n"
        text = text + String(sliderCircleBlurIntensity.floatValue) + "\n"
        text = text + String(sliderCircleBlurRadius.floatValue) + "\n"
        text = text + String(checkFocusBlur.state.rawValue) + "\n"
        text = text + String(sliderFocusBlurIntensity.floatValue) + "\n"
        text = text + String(sliderFocusBlurRadius.floatValue) + "\n"
        text = text + String(sliderFocusBlurEdge.floatValue) + "\n"
        text = text + String(checkMotionBlur.state.rawValue) + "\n"
        text = text + String(sliderMotionBlurIntensity.floatValue) + "\n"
        text = text + String(sliderMotionBlurAngle.floatValue) + "\n"
        text = text + String(checkZoomBlur.state.rawValue) + "\n"
        text = text + String(sliderZoomBlurIntensity.floatValue) + "\n"
        
        text = text + String(check3DTransform.state.rawValue) + "\n"
        text = text + String(stepper3DTransformM11.floatValue) + "\n"
        text = text + textField3DTransformM11.stringValue + "\n"
        text = text + String(stepper3DTransformM12.floatValue) + "\n"
        text = text + textField3DTransformM12.stringValue + "\n"
        text = text + String(stepper3DTransformM13.floatValue) + "\n"
        text = text + textField3DTransformM13.stringValue + "\n"
        text = text + String(stepper3DTransformM14.floatValue) + "\n"
        text = text + textField3DTransformM14.stringValue + "\n"
        text = text + String(stepper3DTransformM21.floatValue) + "\n"
        text = text + textField3DTransformM21.stringValue + "\n"
        text = text + String(stepper3DTransformM22.floatValue) + "\n"
        text = text + textField3DTransformM22.stringValue + "\n"
        text = text + String(stepper3DTransformM23.floatValue) + "\n"
        text = text + textField3DTransformM23.stringValue + "\n"
        text = text + String(stepper3DTransformM24.floatValue) + "\n"
        text = text + textField3DTransformM24.stringValue + "\n"
        text = text + String(stepper3DTransformM31.floatValue) + "\n"
        text = text + textField3DTransformM31.stringValue + "\n"
        text = text + String(stepper3DTransformM32.floatValue) + "\n"
        text = text + textField3DTransformM32.stringValue + "\n"
        text = text + String(stepper3DTransformM33.floatValue) + "\n"
        text = text + textField3DTransformM33.stringValue + "\n"
        text = text + String(stepper3DTransformM34.floatValue) + "\n"
        text = text + textField3DTransformM34.stringValue + "\n"
        text = text + String(stepper3DTransformM41.floatValue) + "\n"
        text = text + textField3DTransformM41.stringValue + "\n"
        text = text + String(stepper3DTransformM42.floatValue) + "\n"
        text = text + textField3DTransformM42.stringValue + "\n"
        text = text + String(stepper3DTransformM43.floatValue) + "\n"
        text = text + textField3DTransformM43.stringValue + "\n"
        text = text + String(stepper3DTransformM44.floatValue) + "\n"
        text = text + textField3DTransformM44.stringValue + "\n"
        text = text + String(checkRotate.state.rawValue) + "\n"
        text = text + String(sliderRotateAngle.floatValue) + "\n"
        text = text + String(checkSwirl.state.rawValue) + "\n"
        text = text + String(sliderSwirlRadius.floatValue) + "\n"
        text = text + String(sliderSwirlAngle.floatValue) + "\n"
        text = text + String(checkGlassSphere.state.rawValue) + "\n"
        text = text + String(sliderGlassSphereRadius.floatValue) + "\n"
        text = text + String(sliderGlassSphereRefraction.floatValue) + "\n"
        
        text = text + String(checkTextWatermark.state.rawValue) + "\n"
        text = text + textFieldText.stringValue + "\n"
        text = text + String(describing: colorWellTextColor.color.usingColorSpaceName(NSColorSpaceName.calibratedRGB)!.redComponent) + "\n"
        text = text + String(describing: colorWellTextColor.color.usingColorSpaceName(NSColorSpaceName.calibratedRGB)!.greenComponent) + "\n"
        text = text + String(describing: colorWellTextColor.color.usingColorSpaceName(NSColorSpaceName.calibratedRGB)!.blueComponent) + "\n"
        text = text + String(comboTextFontType.indexOfSelectedItem) + "\n"
        text = text + String(stepperTextFontSize.floatValue) + "\n"
        text = text + textFieldTextFontSize.stringValue + "\n"
        text = text + String(stepperTextOpacity.floatValue) + "\n"
        text = text + textFieldTextOpacity.stringValue + "\n"
        text = text + String(checkTextShadow.state.rawValue) + "\n"
        text = text + String(comboTextPosition.indexOfSelectedItem) + "\n"
        text = text + String(checkTextStroke.state.rawValue) + "\n"
        text = text + String(stepperTextXOffset.floatValue) + "\n"
        text = text + textFieldTextXOffset.stringValue + "\n"
        text = text + String(stepperTextYOffset.floatValue) + "\n"
        text = text + textFieldTextYOffset.stringValue + "\n"
        text = text + String(checkImageWatermark.state.rawValue) + "\n"
        text = text + textFieldImage.stringValue + "\n"
        text = text + String(stepperImageScale.floatValue) + "\n"
        text = text + textFieldImageScale.stringValue + "\n"
        text = text + String(stepperImageOpacity.floatValue) + "\n"
        text = text + textFieldImageOpacity.stringValue + "\n"
        text = text + String(comboImagePosition.indexOfSelectedItem) + "\n"
        text = text + String(stepperImageXOffset.floatValue) + "\n"
        text = text + textFieldImageXOffset.stringValue + "\n"
        text = text + String(stepperImageYOffset.floatValue) + "\n"
        text = text + textFieldImageYOffset.stringValue + "\n"
        
        text = text + String(comboFormat.indexOfSelectedItem) + "\n"
        text = text + String(sliderQuality.floatValue) + "\n"
        text = text + String(checkKeepExifInfo.state.rawValue) + "\n"
        
        //Version 1.3
        text = text + String(comboBlackAndWhite.indexOfSelectedItem) + "\n"
        text = text + String(checkColor.state.rawValue) + "\n"
        text = text + String(comboColor.indexOfSelectedItem) + "\n"
        text = text + String(checkPolkaDot.state.rawValue) + "\n"
        text = text + String(sliderPolkaDot.floatValue) + "\n"
        text = text + textFieldCircleBlurCenterX.stringValue + "\n"
        text = text + String(stepperCircleBlurCenterX.floatValue) + "\n"
        text = text + textFieldCircleBlurCenterY.stringValue + "\n"
        text = text + String(stepperCircleBlurCenterY.floatValue) + "\n"
        text = text + textFieldFocusBlurCenterX.stringValue + "\n"
        text = text + String(stepperFocusBlurCenterX.floatValue) + "\n"
        text = text + textFieldFocusBlurCenterY.stringValue + "\n"
        text = text + String(stepperFocusBlurCenterY.floatValue) + "\n"
        text = text + textFieldFocusBlurAspect.stringValue + "\n"
        text = text + String(stepperFocusBlurAspect.floatValue) + "\n"
        text = text + String(radioAutoCrop.state.rawValue) + "\n"
        text = text + String(comboAutoCropFormat.indexOfSelectedItem) + "\n"
        text = text + String(radioCustomCrop.state.rawValue) + "\n"
        text = text + String(comboOriginCorner.indexOfSelectedItem) + "\n"
        text = text + String(radioCustomCropPercents.state.rawValue) + "\n"
        text = text + textFieldCustomCropPercentsOriginX.stringValue + "\n"
        text = text + String(stepperCustomCropPercentsOriginX.floatValue) + "\n"
        text = text + textFieldCustomCropPercentsOriginY.stringValue + "\n"
        text = text + String(stepperCustomCropPercentsOriginY.floatValue) + "\n"
        text = text + textFieldCustomCropPercentsWidth.stringValue + "\n"
        text = text + String(stepperCustomCropPercentsWidth.floatValue) + "\n"
        text = text + textFieldCustomCropPercentsHeight.stringValue + "\n"
        text = text + String(stepperCustomCropPercentsHeight.floatValue) + "\n"
        text = text + String(radioCustomCropPixels.state.rawValue) + "\n"
        text = text + textFieldCustomCropPixelsOriginX.stringValue + "\n"
        text = text + textFieldCustomCropPixelsOriginY.stringValue + "\n"
        text = text + textFieldCustomCropPixelsWidth.stringValue + "\n"
        text = text + textFieldCustomCropPixelsHeight.stringValue + "\n"
        text = text + String(checkCropPreview.state.rawValue) + "\n"
        
        do
        {
            try text.write(toFile: currentProfilePath, atomically: true, encoding: String.Encoding.utf8)
        }
        catch
        {
            let alert: NSAlert = NSAlert()
            alert.messageText = ""
            alert.informativeText = "Could not save profile."
            alert.alertStyle = NSAlert.Style.warning
            alert.addButton(withTitle: "OK")
            alert.runModal()
            
            return
        }
        
        self.view.window?.title = "ImageForge Studio - " + String(URL(fileURLWithPath: currentProfilePath).lastPathComponent.dropLast(4))
    }
    
    
    //------------------------------------------------------------------
    // SignalProfileChanges
    //------------------------------------------------------------------
    
    func SignalProfileChanges()
    {
        if ( self.view.window?.title.last != "*" )
        {
            self.view.window?.title = (self.view.window?.title)! + "*"
        }
    }
    
    
    //------------------------------------------------------------------
    // UpdateImageEffect
    //------------------------------------------------------------------
    
    @objc func UpdateImageEffect()
    {
        if ( updating == false )
        {
            updating = true
            
            if ( EnforceProFeatureSelection() == false )
            {
                updating = false
                return
            }
            
            if ( Int((imageView.image?.size.width)!) <= 0 || Int((imageView.image?.size.height)!) <= 0 )
            {
                updating = false
                return
            }
            
            let originalImage = ImageTools.BringImageToActualSize(NSImage(contentsOfFile: originalImagePath)!, url: URL(fileURLWithPath: originalImagePath) as NSURL)
            
            var autoCropRect: NSRect
            var originX: CGFloat = 0
            var originY: CGFloat = 0
            var width: CGFloat = 0
            var height: CGFloat = 0
            
            // Auto Crop
            if ( radioAutoCrop.state == .on )
            {
                autoCropRect = ImageTools.CalculateAutoCropRectangle(image: originalImage, format: comboAutoCropFormat.indexOfSelectedItem)
                originX = autoCropRect.origin.x
                originY = autoCropRect.origin.y
                width = autoCropRect.size.width
                height = autoCropRect.size.height
            }
                
                // Custom Crop
            else if ( radioCustomCrop.state == .on )
            {
                // Pixels
                if ( radioCustomCropPixels.state == .on )
                {
                    originX = CGFloat(textFieldCustomCropPixelsOriginX.floatValue)
                    originY = CGFloat(textFieldCustomCropPixelsOriginY.floatValue)
                    width = CGFloat(textFieldCustomCropPixelsWidth.floatValue)
                    height = CGFloat(textFieldCustomCropPixelsHeight.floatValue)
                }
                    
                    // Percents
                else if ( radioCustomCropPercents.state == .on )
                {
                    originX = CGFloat(round(textFieldCustomCropPercentsOriginX.floatValue * Float(originalImage.size.width) / 100))
                    originY = CGFloat(round(textFieldCustomCropPercentsOriginY.floatValue * Float(originalImage.size.height) / 100))
                    width = CGFloat(round(textFieldCustomCropPercentsWidth.floatValue * Float(originalImage.size.width) / 100))
                    height = CGFloat(round(textFieldCustomCropPercentsHeight.floatValue * Float(originalImage.size.height) / 100))
                }
            }
            
            let brightness = self.sliderBrightness.floatValue
            let contrast = self.sliderContrast.floatValue
            let saturation = self.sliderSaturation.floatValue
            let exposure = self.sliderExposure.floatValue
            let gamma = self.sliderGamma.floatValue
            let hue = sliderHue.floatValue
            let red = sliderRed.floatValue
            let green = sliderGreen.floatValue
            let blue = sliderBlue.floatValue
            let blackAndWhiteState = checkBlackWhite.state.rawValue
            let blackAndWhiteEffectName = comboBlackAndWhite.title
            let colorState = checkColor.state.rawValue
            let colorEffectName = comboColor.title
            let sepiaState = self.checkSepia.state.rawValue
            let sepiaIntensity = self.sliderSepiaIntensity.floatValue
            let cartoonState = self.checkCartoon.state.rawValue
            let cartoonBlur = self.sliderCartoonBlur.floatValue
            let cartoonTreshold = self.sliderCartoonThreshold.floatValue
            let cartoonQuantization = self.sliderCartoonQuantization.floatValue
            let oilPaintingState = self.checkOilPainting.state.rawValue
            let oilPaintingIntensity = self.sliderOilPaintingIntensity.floatValue
            let vignetteState = self.checkVignette.state.rawValue
            let vignetteRadius = self.sliderVignetteRadius.floatValue
            let pixellateState = self.checkPixellate.state.rawValue
            let pixelatePixelSize = self.sliderPixellatePixelSize.floatValue
            let halftoneState = self.checkHalftone.state.rawValue
            let halfToneDotSize = self.sliderHalftoneDotSize.floatValue
            let polkaDotState = self.checkPolkaDot.state.rawValue
            let polkaDotSize = self.sliderPolkaDot.floatValue
            let blurState = self.checkBlur.state.rawValue
            let blurIntensity = self.sliderBlurIntensity.floatValue
            let circleBlur = self.checkCircleBlur.state.rawValue
            let circleBlurIntensity = self.sliderCircleBlurIntensity.floatValue
            let circleBlurRadius = self.sliderCircleBlurRadius.floatValue
            let focusBlurState = self.checkFocusBlur.state.rawValue
            let focusBlurIntensity = self.sliderFocusBlurIntensity.floatValue
            let focusBlurRadius = self.sliderFocusBlurRadius.floatValue
            let focusBlurEdge = self.sliderFocusBlurEdge.floatValue
            let motionBlurState = self.checkMotionBlur.state.rawValue
            let motionBlurIntensity = self.sliderMotionBlurIntensity.floatValue
            let motionBlurAngle = self.sliderMotionBlurAngle.floatValue
            let zoomBlurState = self.checkZoomBlur.state.rawValue
            let zoomBlurIntensity = self.sliderZoomBlurIntensity.floatValue
            let originCorner = self.comboOriginCorner.indexOfSelectedItem
            let transformState = self.check3DTransform.state.rawValue
            let transformM11 = self.stepper3DTransformM11.floatValue
            let transformM12 = self.stepper3DTransformM12.floatValue
            let transformM13 = self.stepper3DTransformM13.floatValue
            let transformM14 = self.stepper3DTransformM14.floatValue
            let transformM21 = self.stepper3DTransformM21.floatValue
            let transformM22 = self.stepper3DTransformM22.floatValue
            let transformM23 = self.stepper3DTransformM23.floatValue
            let transformM24 = self.stepper3DTransformM24.floatValue
            let transformM31 = self.stepper3DTransformM31.floatValue
            let transformM32 = self.stepper3DTransformM32.floatValue
            let transformM33 = self.stepper3DTransformM33.floatValue
            let transformM34 = self.stepper3DTransformM34.floatValue
            let transformM41 = self.stepper3DTransformM41.floatValue
            let transformM42 = self.stepper3DTransformM42.floatValue
            let transformM43 = self.stepper3DTransformM43.floatValue
            let transformM44 = self.stepper3DTransformM44.floatValue
            let rotateState = self.checkRotate.state.rawValue
            let rotateAngle = self.sliderRotateAngle.floatValue
            let swirlState = self.checkSwirl.state.rawValue
            let swirlRadius = self.sliderSwirlRadius.floatValue
            let swirlAngle = self.sliderSwirlAngle.floatValue
            let glassSphereState = self.checkGlassSphere.state.rawValue
            let glassSphereRadius = self.sliderGlassSphereRadius.floatValue
            let glassSphereRefraction = self.sliderGlassSphereRefraction.floatValue
            let textWatermarkState = self.checkTextWatermark.state.rawValue
            let textShadowState = self.checkTextShadow.state.rawValue
            let textStrokeState = self.checkTextStroke.state.rawValue
            let text = self.textFieldText.stringValue
            let textSize = self.stepperTextFontSize.floatValue
            let textColor = self.colorWellTextColor.color
            let indexOfPosition = self.comboTextPosition.indexOfSelectedItem
            let yOffset = self.stepperTextYOffset.floatValue
            let xOffset = self.stepperTextXOffset.floatValue
            let textOpacity = self.stepperTextOpacity.floatValue
            let imageScale = self.stepperImageScale.floatValue
            let imagePosition = self.comboImagePosition.indexOfSelectedItem
            let imageYOffset = self.stepperImageYOffset.floatValue
            let imageXOffset = self.stepperImageXOffset.floatValue
            let imageOpacity = self.stepperImageOpacity.floatValue
            let imageWatermarkState = self.checkImageWatermark.state.rawValue
            let textFontType = comboTextFontType.indexOfSelectedItem
            let focusBlurCenterX = self.textFieldFocusBlurCenterX.floatValue
            let focusBlurCenterY = self.textFieldFocusBlurCenterY.floatValue
            let focusBlurAspect = self.textFieldFocusBlurAspect.floatValue
            let circleBlurCenterX = self.textFieldCircleBlurCenterX.floatValue
            let circleBlurCenterY = self.textFieldCircleBlurCenterY.floatValue
            let cropPreviewState = checkCropPreview.state
            
            //pornim indicatorulde progres
            progressIndicator.isHidden = false
            progressIndicator.startAnimation(self)
            
            
            
            DispatchQueue.global().async
            {
                var newImage = originalImage
                var cropImage = NSImage()
                
                if ( self.initialVal.brightness != brightness )
                {
                    newImage = ImageTools.BrightnessImage(newImage, brightness: brightness)
                }
                if ( self.initialVal.contrast != contrast )
                {
                    newImage = ImageTools.ContrastImage(newImage, contrast: contrast)
                }
                if ( self.initialVal.saturation != saturation )
                {
                    newImage = ImageTools.SaturationImage(newImage, saturation: saturation)
                }
                if ( self.initialVal.exposure != exposure )
                {
                    newImage = ImageTools.ExposureImage(newImage, exposure:  exposure)
                }
                if ( self.initialVal.gamma != gamma )
                {
                    newImage = ImageTools.GammaImage(newImage, gamma: gamma)
                }
                if ( self.initialVal.hue != hue )
                {
                    newImage = ImageTools.HueImage(newImage, hue: hue)
                }
                if ( self.initialVal.red != red || self.initialVal.green != green || self.initialVal.blue != blue )
                {
                    newImage = ImageTools.RGBImage(newImage, red: red, green: green, blue: blue)
                }

                if ( blackAndWhiteState == 1 )
                {
                    newImage = ImageTools.ApplyEffectOnImage(image: newImage, effectName: blackAndWhiteEffectName)
                }
                if ( colorState == 1 )
                {
                    newImage = ImageTools.ApplyEffectOnImage(image: newImage, effectName: colorEffectName)
                }

                if ( sepiaState == 1 )
                {
                    newImage = ImageTools.SepiaImage(newImage, intensity: sepiaIntensity)
                }
                
                if ( cartoonState == 1 )
                {
                    newImage = ImageTools.CartoonImage(newImage, blurRadiusInPixels: cartoonBlur, threshold: cartoonTreshold,
                                                       quantizationLevels: cartoonQuantization)
                }

                if ( oilPaintingState == 1 )
                {
                    newImage = ImageTools.OilPaintImage(newImage, radius: UInt(oilPaintingIntensity))
                }
                
                if ( vignetteState == 1 )
                {
                    newImage = ImageTools.VignetteImage(newImage, offset: vignetteRadius)
                }
                
                if ( pixellateState == 1 )
                {
                    newImage = ImageTools.PixelateImage(newImage, fractionalWidthOfAPixel: pixelatePixelSize)
                }
                
                if ( halftoneState == 1 )
                {
                    newImage = ImageTools.HalftoneImage(newImage, fractionalWidthOfAPixel: halfToneDotSize)
                }
                
                if ( polkaDotState == 1 )
                {
                    newImage = ImageTools.PolkaDotImage(newImage, fractionalWidthOfAPixel: polkaDotSize / 10)
                }

                if ( blurState == 1 )
                {
                    newImage = ImageTools.BlurImage(newImage, blurRadiusInPixels: blurIntensity)
                }
                
                
                if ( circleBlur == 1 )
                {
                    newImage = ImageTools.CircleBlurImage(newImage, blurSize: circleBlurIntensity,
                                                          blurCenterX: circleBlurCenterX / 100,
                                                          blurCenterY: circleBlurCenterY / 100,
                                                          blurRadius: circleBlurRadius)
                }
                
                if ( focusBlurState == 1 )
                {
                    newImage = ImageTools.FocusBlurImage(newImage, blurRadiusInPixels: focusBlurIntensity,
                                                         excludedBlurSize: focusBlurEdge,
                                                         excludedCircleCenterX: focusBlurCenterX / 100,
                                                         excludedCircleCenterY: focusBlurCenterY / 100,
                                                         excludedCircleRadius: focusBlurRadius,
                                                         aspectRatio: focusBlurAspect)
                }
                
                if ( motionBlurState == 1 )
                {
                    newImage = ImageTools.MotionBlurImage(newImage, blurSize: motionBlurIntensity, blurAngle: motionBlurAngle)
                }
                
                if ( zoomBlurState == 1 )
                {
                    newImage = ImageTools.ZoomBlurImage(newImage, blurSize: zoomBlurIntensity)
                }
                
                if ( cropPreviewState == .on )
                {
                    cropImage = ImageTools.DrawCropRectangleOnImage(image: originalImage, originX: originX, originY: originY, width: width, height: height, originCorner: originCorner)
                }
                
                // Workaround pentru comportamentul ciudat al GPUImage pe retina care
                // dubleaza dimensiunile imaginii dupa aplicarea unui efect grafic
                if ( newImage.size.width != originalImage.size.width || newImage.size.height != originalImage.size.height )
                {
                    newImage = ImageTools.ResizeImage(newImage, width: originalImage.size.width, height: originalImage.size.height)
                }
                
                newImage = ImageTools.AntiAliasImage(newImage)
                
                newImage = ImageTools.CropImage(newImage, originX: originX, originY: originY, width: width, height: height, originCorner: originCorner)
                
                if ( transformState == 1 )
                {
                    newImage = ImageTools.TransformImage(newImage, transform3D: CATransform3D(m11: CGFloat(transformM11),
                                                                                              m12: CGFloat(transformM12),
                                                                                              m13: CGFloat(transformM13),
                                                                                              m14: CGFloat(transformM14),
                                                                                              m21: CGFloat(transformM21),
                                                                                              m22: CGFloat(transformM22),
                                                                                              m23: CGFloat(transformM23),
                                                                                              m24: CGFloat(transformM24),
                                                                                              m31: CGFloat(transformM31),
                                                                                              m32: CGFloat(transformM32),
                                                                                              m33: CGFloat(transformM33),
                                                                                              m34: CGFloat(transformM34),
                                                                                              m41: CGFloat(transformM41),
                                                                                              m42: CGFloat(transformM42),
                                                                                              m43: CGFloat(transformM43),
                                                                                              m44: CGFloat(transformM44)))
                }
                

                if ( rotateState == 1 )
                {
                    newImage = ImageTools.RotateImage(newImage, degrees: CGFloat(rotateAngle))
                }
                
                if ( swirlState == 1 )
                {
                    newImage = ImageTools.SwirlImage(newImage, radius: swirlRadius, angle: swirlAngle)
                }
                
                if ( glassSphereState == 1 )
                {
                    newImage = ImageTools.GlassSphereImage(newImage, radius: glassSphereRadius, refractiveIndex: glassSphereRefraction)
                }
                
                if ( textWatermarkState == 1 )
                {
                    var useShadow:Bool
                    
                    if ( textShadowState == 0 )
                    {
                        useShadow = false
                    }
                    else
                    {
                        useShadow = true
                    }
                    
                    var useStroke:Bool
                    
                    if ( textStrokeState == 0 )
                    {
                        useStroke = false
                    }
                    else
                    {
                        useStroke = true
                    }
                    
                    
                    
                    newImage = ImageTools.TextWatermarkImageRaw(newImage, text: text, textFontType: self.GetTextFontType(textFontTypeIndex: textFontType),
                                                             textFontSize: CGFloat(textSize), textColor: textColor,
                                                             position: indexOfPosition, verticalOffset: CGFloat(yOffset),
                                                             horizontalOffset: CGFloat(xOffset), opacity: CGFloat(textOpacity / 100),
                                                             useShadow: useShadow, useStroke: useStroke)
                }
                
                if ( imageWatermarkState == 1 )
                {
                    newImage = ImageTools.LogoWatermarkImageRaw(newImage, logo: self.logo, scale: CGFloat(imageScale / 100),
                                                             position: imagePosition, verticalOffset: CGFloat(imageYOffset),
                                                             horizontalOffset: CGFloat(imageXOffset), opacity: CGFloat(imageOpacity / 100))
                }
                
                
                
                // Updatam interfata
                DispatchQueue.main.async
                {
                    self.updating = false
                    
                    if ( self.selectionChanged == true )
                    {
                        self.selectionChanged = false
                        self.UpdateImageEffect()
                    }
                    else
                    {
                        self.progressIndicator.stopAnimation(self)
                        self.progressIndicator.isHidden = true
                        self.currentImage = newImage
                        if ( cropPreviewState == .on )
                        {
                            self.imageView.image = cropImage
                            if ( self.originalImageSize.width <= 0 || self.originalImageSize.height <= 0 )
                            {
                                self.textFieldWidth.stringValue = "0"
                                self.textFieldHeight.stringValue = "0"
                            }
                            else
                            {
                                self.textFieldWidth.stringValue = String(Int(self.currentImage.size.width))
                                self.textFieldHeight.stringValue = String(Int(self.currentImage.size.height))
                            }
                        }
                        else
                        {
                            self.imageView.image = newImage
                            self.UpdateImageSize()
                        }
                        
                        
                        self.SaveCurrentState()
                    }
                }
            }
        }
        else
        {
            selectionChanged = true
        }
    }
    
    
    //------------------------------------------------------------------
    // UpdateCropPreview
    //------------------------------------------------------------------
    
    @objc func UpdateCropPreview()
    {
        if ( currentImage.size.width <= 0 || currentImage.size.height <= 0 )
        {
            return
        }
        
        let originalImage = ImageTools.BringImageToActualSize(NSImage(contentsOfFile: originalImagePath)!, url: URL(fileURLWithPath: originalImagePath) as NSURL)
        
        var autoCropRect: NSRect
        var originX: CGFloat = 0
        var originY: CGFloat = 0
        var width: CGFloat = 0
        var height: CGFloat = 0
        
        // Auto Crop
        if ( radioAutoCrop.state == .on )
        {
            autoCropRect = ImageTools.CalculateAutoCropRectangle(image: originalImage, format: comboAutoCropFormat.indexOfSelectedItem)
            originX = autoCropRect.origin.x
            originY = autoCropRect.origin.y
            width = autoCropRect.size.width
            height = autoCropRect.size.height
        }
            
            // Custom Crop
        else if ( radioCustomCrop.state == .on )
        {
            // Pixels
            if ( radioCustomCropPixels.state == .on )
            {
                originX = CGFloat(textFieldCustomCropPixelsOriginX.floatValue)
                originY = CGFloat(textFieldCustomCropPixelsOriginY.floatValue)
                width = CGFloat(textFieldCustomCropPixelsWidth.floatValue)
                height = CGFloat(textFieldCustomCropPixelsHeight.floatValue)
            }
                
                // Percents
            else if ( radioCustomCropPercents.state == .on )
            {
                originX = CGFloat(round(textFieldCustomCropPercentsOriginX.floatValue * Float(originalImage.size.width) / 100))
                originY = CGFloat(round(textFieldCustomCropPercentsOriginY.floatValue * Float(originalImage.size.height) / 100))
                width = CGFloat(round(textFieldCustomCropPercentsWidth.floatValue * Float(originalImage.size.width) / 100))
                height = CGFloat(round(textFieldCustomCropPercentsHeight.floatValue * Float(originalImage.size.height) / 100))
            }
        }
        
        let indexOfSelectedItem = self.comboOriginCorner.indexOfSelectedItem
        
        DispatchQueue.global().async
            {
                let image = ImageTools.DrawCropRectangleOnImage(image: originalImage, originX: originX, originY: originY, width: width, height: height, originCorner: indexOfSelectedItem)
                
                DispatchQueue.main.async
                {
                        self.imageView.image = image
                }
        }
        
        if ( originalImageSize.width <= 0 || originalImageSize.height <= 0 )
        {
            textFieldWidth.stringValue = "0"
            textFieldHeight.stringValue = "0"
        }
        else
        {
            textFieldWidth.stringValue = String(Int(width))
            textFieldHeight.stringValue = String(Int(height))
        }
    }
    
    
    //------------------------------------------------------------------
    // UpdateImageSize
    //------------------------------------------------------------------
    
    func UpdateImageSize()
    {
        if ( originalImageSize.width <= 0 || originalImageSize.height <= 0 )
        {
            textFieldWidth.stringValue = "0"
            textFieldHeight.stringValue = "0"
        }
        else
        {
            textFieldWidth.stringValue = String(Int((self.imageView.image?.size.width)!))
            textFieldHeight.stringValue = String(Int((self.imageView.image?.size.height)!))
        }
    }
    
    
    //------------------------------------------------------------------
    // RepositionImageInVisibleArea
    //------------------------------------------------------------------
    
    func RepositionImageInVisibleArea()
    {
        if ( customViewImage.frame.size.width - imageView.frame.size.width > imageView.frame.origin.x )
        {
            imageView.frame.origin.x = customViewImage.frame.size.width - imageView.frame.size.width
        }
        
        if ( imageView.frame.origin.x > 0 )
        {
            imageView.frame.origin.x = 0
        }
        
        if ( customViewImage.frame.size.height - imageView.frame.size.height > imageView.frame.origin.y )
        {
            imageView.frame.origin.y = customViewImage.frame.size.height - imageView.frame.size.height
        }
        
        if ( imageView.frame.origin.y > 0 )
        {
            imageView.frame.origin.y = 0
        }
    }
    
    
    //------------------------------------------------------------------
    // ResetZoom
    //------------------------------------------------------------------
    
    func ResetZoom()
    {
        imageView.frame.size.width = customViewImage.frame.size.width
        imageView.frame.size.height = customViewImage.frame.size.height
        
        RepositionImageInVisibleArea()
    }
    
    
    //------------------------------------------------------------------
    // LoadState
    //------------------------------------------------------------------
    
    func LoadState(data:String)
    {
        let settings = data.components(separatedBy: CharacterSet.newlines)
        
        if ( settings.count != 148 )
        {
            return
        }
        
        sliderBrightness.floatValue = Float(settings[0])!
        sliderExposure.floatValue = Float(settings[1])!
        sliderContrast.floatValue = Float(settings[2])!
        sliderSaturation.floatValue = Float(settings[3])!
        sliderGamma.floatValue = Float(settings[4])!
        sliderHue.floatValue = Float(settings[5])!
        sliderRed.floatValue = Float(settings[6])!
        sliderGreen.floatValue = Float(settings[7])!
        sliderBlue.floatValue = Float(settings[8])!
        
        checkBlackWhite.state = convertToNSControlStateValue(Int(settings[9])!)
        checkSepia.state = convertToNSControlStateValue(Int(settings[10])!)
        sliderSepiaIntensity.floatValue = Float(settings[11])!
        checkCartoon.state = convertToNSControlStateValue(Int(settings[12])!)
        sliderCartoonBlur.floatValue = Float(settings[13])!
        sliderCartoonThreshold.floatValue = Float(settings[14])!
        sliderCartoonQuantization.floatValue = Float(settings[15])!
        checkOilPainting.state = convertToNSControlStateValue(Int(settings[16])!)
        sliderOilPaintingIntensity.floatValue = Float(settings[17])!
        checkVignette.state = convertToNSControlStateValue(Int(settings[18])!)
        sliderVignetteRadius.floatValue = Float(settings[19])!
        checkPixellate.state = convertToNSControlStateValue(Int(settings[20])!)
        sliderPixellatePixelSize.floatValue = Float(settings[21])!
        checkHalftone.state = convertToNSControlStateValue(Int(settings[22])!)
        sliderHalftoneDotSize.floatValue = Float(settings[23])!
        
        checkBlur.state = convertToNSControlStateValue(Int(settings[24])!)
        sliderBlurIntensity.floatValue = Float(settings[25])!
        checkCircleBlur.state = convertToNSControlStateValue(Int(settings[26])!)
        sliderCircleBlurIntensity.floatValue = Float(settings[27])!
        sliderCircleBlurRadius.floatValue = Float(settings[28])!
        checkFocusBlur.state = convertToNSControlStateValue(Int(settings[29])!)
        sliderFocusBlurIntensity.floatValue = Float(settings[30])!
        sliderFocusBlurRadius.floatValue = Float(settings[31])!
        sliderFocusBlurEdge.floatValue = Float(settings[32])!
        checkMotionBlur.state = convertToNSControlStateValue(Int(settings[33])!)
        sliderMotionBlurIntensity.floatValue = Float(settings[34])!
        sliderMotionBlurAngle.floatValue = Float(settings[35])!
        checkZoomBlur.state = convertToNSControlStateValue(Int(settings[36])!)
        sliderZoomBlurIntensity.floatValue = Float(settings[37])!
        
        check3DTransform.state = convertToNSControlStateValue(Int(settings[38])!)
        stepper3DTransformM11.floatValue = Float(settings[39])!
        textField3DTransformM11.stringValue = settings[40]
        stepper3DTransformM12.floatValue = Float(settings[41])!
        textField3DTransformM12.stringValue = settings[42]
        stepper3DTransformM13.floatValue = Float(settings[43])!
        textField3DTransformM13.stringValue = settings[44]
        stepper3DTransformM14.floatValue = Float(settings[45])!
        textField3DTransformM14.stringValue = settings[46]
        stepper3DTransformM21.floatValue = Float(settings[47])!
        textField3DTransformM21.stringValue = settings[48]
        stepper3DTransformM22.floatValue = Float(settings[49])!
        textField3DTransformM22.stringValue = settings[50]
        stepper3DTransformM23.floatValue = Float(settings[51])!
        textField3DTransformM23.stringValue = settings[52]
        stepper3DTransformM24.floatValue = Float(settings[53])!
        textField3DTransformM24.stringValue = settings[54]
        stepper3DTransformM31.floatValue = Float(settings[55])!
        textField3DTransformM31.stringValue = settings[56]
        stepper3DTransformM32.floatValue = Float(settings[57])!
        textField3DTransformM32.stringValue = settings[58]
        stepper3DTransformM33.floatValue = Float(settings[59])!
        textField3DTransformM33.stringValue = settings[60]
        stepper3DTransformM34.floatValue = Float(settings[61])!
        textField3DTransformM34.stringValue = settings[62]
        stepper3DTransformM41.floatValue = Float(settings[63])!
        textField3DTransformM41.stringValue = settings[64]
        stepper3DTransformM42.floatValue = Float(settings[65])!
        textField3DTransformM42.stringValue = settings[66]
        stepper3DTransformM43.floatValue = Float(settings[67])!
        textField3DTransformM43.stringValue = settings[68]
        stepper3DTransformM44.floatValue = Float(settings[69])!
        textField3DTransformM44.stringValue = settings[70]
        checkRotate.state = convertToNSControlStateValue(Int(settings[71])!)
        sliderRotateAngle.floatValue = Float(settings[72])!
        checkSwirl.state = convertToNSControlStateValue(Int(settings[73])!)
        sliderSwirlRadius.floatValue = Float(settings[74])!
        sliderSwirlAngle.floatValue = Float(settings[75])!
        checkGlassSphere.state = convertToNSControlStateValue(Int(settings[76])!)
        sliderGlassSphereRadius.floatValue = Float(settings[77])!
        sliderGlassSphereRefraction.floatValue = Float(settings[78])!
        
        checkTextWatermark.state = convertToNSControlStateValue(Int(settings[79])!)
        textFieldText.stringValue = settings[80]
        colorWellTextColor.color = NSColor(red: CGFloat(Float(settings[81])!), green: CGFloat(Float(settings[82])!), blue: CGFloat(Float(settings[83])!), alpha: 1.0 )
        comboTextFontType.selectItem(at: Int(settings[84])!)
        stepperTextFontSize.floatValue = Float(settings[85])!
        textFieldTextFontSize.stringValue = settings[86]
        stepperTextOpacity.floatValue = Float(settings[87])!
        textFieldTextOpacity.stringValue = settings[88]
        checkTextShadow.state = convertToNSControlStateValue(Int(settings[89])!)
        comboTextPosition.selectItem(at: Int(settings[90])!)
        checkTextStroke.state = convertToNSControlStateValue(Int(settings[91])!)
        stepperTextXOffset.floatValue = Float(settings[92])!
        textFieldTextXOffset.stringValue = settings[93]
        stepperTextYOffset.floatValue = Float(settings[94])!
        textFieldTextYOffset.stringValue = settings[95]
        checkImageWatermark.state = convertToNSControlStateValue(Int(settings[96])!)
        textFieldImage.stringValue = settings[97]
        stepperImageScale.floatValue = Float(settings[98])!
        textFieldImageScale.stringValue = settings[99]
        stepperImageOpacity.floatValue = Float(settings[100])!
        textFieldImageOpacity.stringValue = settings[101]
        comboImagePosition.selectItem(at: Int(settings[102])!)
        stepperImageXOffset.floatValue = Float(settings[103])!
        textFieldImageXOffset.stringValue = settings[104]
        stepperImageYOffset.floatValue = Float(settings[105])!
        textFieldImageYOffset.stringValue = settings[106]
        
        comboFormat.selectItem(at: Int(settings[107])!)
        sliderQuality.floatValue = Float(settings[108])!
        textFieldWidth.stringValue = settings[109]
        
        
        comboBlackAndWhite.selectItem(at: Int(settings[110])!)
        checkColor.state = convertToNSControlStateValue(Int(settings[111])!)
        comboColor.selectItem(at: Int(settings[112])!)
        checkPolkaDot.state = convertToNSControlStateValue(Int(settings[113])!)
        sliderPolkaDot.floatValue = Float(settings[114])!
        textFieldCircleBlurCenterX.stringValue = settings[115]
        stepperCircleBlurCenterX.floatValue = Float(settings[116])!
        textFieldCircleBlurCenterY.stringValue = settings[117]
        stepperCircleBlurCenterY.floatValue = Float(settings[118])!
        textFieldFocusBlurCenterX.stringValue = settings[119]
        stepperFocusBlurCenterX.floatValue = Float(settings[120])!
        textFieldFocusBlurCenterY.stringValue = settings[121]
        stepperFocusBlurCenterY.floatValue = Float(settings[122])!
        textFieldFocusBlurAspect.stringValue = settings[123]
        stepperFocusBlurAspect.floatValue = Float(settings[124])!
        radioAutoCrop.state = convertToNSControlStateValue(Int(settings[125])!)
        comboAutoCropFormat.selectItem(at: Int(settings[126])!)
        radioCustomCrop.state = convertToNSControlStateValue(Int(settings[127])!)
        comboOriginCorner.selectItem(at: Int(settings[128])!)
        radioCustomCropPercents.state = convertToNSControlStateValue(Int(settings[129])!)
        textFieldCustomCropPercentsOriginX.stringValue = settings[130]
        stepperCustomCropPercentsOriginX.floatValue = Float(settings[131])!
        textFieldCustomCropPercentsOriginY.stringValue = settings[132]
        stepperCustomCropPercentsOriginY.floatValue = Float(settings[133])!
        textFieldCustomCropPercentsWidth.stringValue = settings[134]
        stepperCustomCropPercentsWidth.floatValue = Float(settings[135])!
        textFieldCustomCropPercentsHeight.stringValue = settings[136]
        stepperCustomCropPercentsHeight.floatValue = Float(settings[137])!
        radioCustomCropPixels.state = convertToNSControlStateValue(Int(settings[138])!)
        textFieldCustomCropPixelsOriginX.stringValue = settings[139]
        textFieldCustomCropPixelsOriginY.stringValue = settings[140]
        textFieldCustomCropPixelsWidth.stringValue = settings[141]
        textFieldCustomCropPixelsHeight.stringValue = settings[142]
        checkCropPreview.state = convertToNSControlStateValue(Int(settings[143])!)
        textFieldHeight.stringValue = settings[144]
        checkKeepAspect.state = convertToNSControlStateValue(Int(settings[145])!)
        checkKeepExifInfo.state = convertToNSControlStateValue(Int(settings[146])!)
        
        if ( comboFormat.indexOfSelectedItem == 0 )
        {
            sliderQuality.isEnabled = true
        }
        else
        {
            sliderQuality.isEnabled = false
        }
        
        if ( sliderQuality.floatValue > 1 )
        {
            labelQuality.stringValue = String(Int(floor(Double(sliderQuality.floatValue))))
        }
        else
        {
            labelQuality.stringValue = "1"
        }
        
        needToSaveState = false
        UpdateImageEffect()
    }
    
    
    //------------------------------------------------------------------
    // SaveState
    //------------------------------------------------------------------
    
    func SaveState()
    {
        var text = String()
        text = text + String(sliderBrightness.floatValue) + "\n"
        text = text + String(sliderExposure.floatValue) + "\n"
        text = text + String(sliderContrast.floatValue) + "\n"
        text = text + String(sliderSaturation.floatValue) + "\n"
        text = text + String(sliderGamma.floatValue) + "\n"
        text = text + String(sliderHue.floatValue) + "\n"
        text = text + String(sliderRed.floatValue) + "\n"
        text = text + String(sliderGreen.floatValue) + "\n"
        text = text + String(sliderBlue.floatValue) + "\n"
        
        text = text + String(checkBlackWhite.state.rawValue) + "\n"
        text = text + String(checkSepia.state.rawValue) + "\n"
        text = text + String(sliderSepiaIntensity.floatValue) + "\n"
        text = text + String(checkCartoon.state.rawValue) + "\n"
        text = text + String(sliderCartoonBlur.floatValue) + "\n"
        text = text + String(sliderCartoonThreshold.floatValue) + "\n"
        text = text + String(sliderCartoonQuantization.floatValue) + "\n"
        text = text + String(checkOilPainting.state.rawValue) + "\n"
        text = text + String(sliderOilPaintingIntensity.floatValue) + "\n"
        text = text + String(checkVignette.state.rawValue) + "\n"
        text = text + String(sliderVignetteRadius.floatValue) + "\n"
        text = text + String(checkPixellate.state.rawValue) + "\n"
        text = text + String(sliderPixellatePixelSize.floatValue) + "\n"
        text = text + String(checkHalftone.state.rawValue) + "\n"
        text = text + String(sliderHalftoneDotSize.floatValue) + "\n"
        
        text = text + String(checkBlur.state.rawValue) + "\n"
        text = text + String(sliderBlurIntensity.floatValue) + "\n"
        text = text + String(checkCircleBlur.state.rawValue) + "\n"
        text = text + String(sliderCircleBlurIntensity.floatValue) + "\n"
        text = text + String(sliderCircleBlurRadius.floatValue) + "\n"
        text = text + String(checkFocusBlur.state.rawValue) + "\n"
        text = text + String(sliderFocusBlurIntensity.floatValue) + "\n"
        text = text + String(sliderFocusBlurRadius.floatValue) + "\n"
        text = text + String(sliderFocusBlurEdge.floatValue) + "\n"
        text = text + String(checkMotionBlur.state.rawValue) + "\n"
        text = text + String(sliderMotionBlurIntensity.floatValue) + "\n"
        text = text + String(sliderMotionBlurAngle.floatValue) + "\n"
        text = text + String(checkZoomBlur.state.rawValue) + "\n"
        text = text + String(sliderZoomBlurIntensity.floatValue) + "\n"
        
        text = text + String(check3DTransform.state.rawValue) + "\n"
        text = text + String(stepper3DTransformM11.floatValue) + "\n"
        text = text + textField3DTransformM11.stringValue + "\n"
        text = text + String(stepper3DTransformM12.floatValue) + "\n"
        text = text + textField3DTransformM12.stringValue + "\n"
        text = text + String(stepper3DTransformM13.floatValue) + "\n"
        text = text + textField3DTransformM13.stringValue + "\n"
        text = text + String(stepper3DTransformM14.floatValue) + "\n"
        text = text + textField3DTransformM14.stringValue + "\n"
        text = text + String(stepper3DTransformM21.floatValue) + "\n"
        text = text + textField3DTransformM21.stringValue + "\n"
        text = text + String(stepper3DTransformM22.floatValue) + "\n"
        text = text + textField3DTransformM22.stringValue + "\n"
        text = text + String(stepper3DTransformM23.floatValue) + "\n"
        text = text + textField3DTransformM23.stringValue + "\n"
        text = text + String(stepper3DTransformM24.floatValue) + "\n"
        text = text + textField3DTransformM24.stringValue + "\n"
        text = text + String(stepper3DTransformM31.floatValue) + "\n"
        text = text + textField3DTransformM31.stringValue + "\n"
        text = text + String(stepper3DTransformM32.floatValue) + "\n"
        text = text + textField3DTransformM32.stringValue + "\n"
        text = text + String(stepper3DTransformM33.floatValue) + "\n"
        text = text + textField3DTransformM33.stringValue + "\n"
        text = text + String(stepper3DTransformM34.floatValue) + "\n"
        text = text + textField3DTransformM34.stringValue + "\n"
        text = text + String(stepper3DTransformM41.floatValue) + "\n"
        text = text + textField3DTransformM41.stringValue + "\n"
        text = text + String(stepper3DTransformM42.floatValue) + "\n"
        text = text + textField3DTransformM42.stringValue + "\n"
        text = text + String(stepper3DTransformM43.floatValue) + "\n"
        text = text + textField3DTransformM43.stringValue + "\n"
        text = text + String(stepper3DTransformM44.floatValue) + "\n"
        text = text + textField3DTransformM44.stringValue + "\n"
        text = text + String(checkRotate.state.rawValue) + "\n"
        text = text + String(sliderRotateAngle.floatValue) + "\n"
        text = text + String(checkSwirl.state.rawValue) + "\n"
        text = text + String(sliderSwirlRadius.floatValue) + "\n"
        text = text + String(sliderSwirlAngle.floatValue) + "\n"
        text = text + String(checkGlassSphere.state.rawValue) + "\n"
        text = text + String(sliderGlassSphereRadius.floatValue) + "\n"
        text = text + String(sliderGlassSphereRefraction.floatValue) + "\n"
        
        text = text + String(checkTextWatermark.state.rawValue) + "\n"
        text = text + textFieldText.stringValue + "\n"
        text = text + String(describing: colorWellTextColor.color.usingColorSpaceName(NSColorSpaceName.calibratedRGB)!.redComponent) + "\n"
        text = text + String(describing: colorWellTextColor.color.usingColorSpaceName(NSColorSpaceName.calibratedRGB)!.greenComponent) + "\n"
        text = text + String(describing: colorWellTextColor.color.usingColorSpaceName(NSColorSpaceName.calibratedRGB)!.blueComponent) + "\n"
        text = text + String(comboTextFontType.indexOfSelectedItem) + "\n"
        text = text + String(stepperTextFontSize.floatValue) + "\n"
        text = text + textFieldTextFontSize.stringValue + "\n"
        text = text + String(stepperTextOpacity.floatValue) + "\n"
        text = text + textFieldTextOpacity.stringValue + "\n"
        text = text + String(checkTextShadow.state.rawValue) + "\n"
        text = text + String(comboTextPosition.indexOfSelectedItem) + "\n"
        text = text + String(checkTextStroke.state.rawValue) + "\n"
        text = text + String(stepperTextXOffset.floatValue) + "\n"
        text = text + textFieldTextXOffset.stringValue + "\n"
        text = text + String(stepperTextYOffset.floatValue) + "\n"
        text = text + textFieldTextYOffset.stringValue + "\n"
        text = text + String(checkImageWatermark.state.rawValue) + "\n"
        text = text + textFieldImage.stringValue + "\n"
        text = text + String(stepperImageScale.floatValue) + "\n"
        text = text + textFieldImageScale.stringValue + "\n"
        text = text + String(stepperImageOpacity.floatValue) + "\n"
        text = text + textFieldImageOpacity.stringValue + "\n"
        text = text + String(comboImagePosition.indexOfSelectedItem) + "\n"
        text = text + String(stepperImageXOffset.floatValue) + "\n"
        text = text + textFieldImageXOffset.stringValue + "\n"
        text = text + String(stepperImageYOffset.floatValue) + "\n"
        text = text + textFieldImageYOffset.stringValue + "\n"
        
        text = text + String(comboFormat.indexOfSelectedItem) + "\n"
        text = text + String(sliderQuality.floatValue) + "\n"
        text = text + textFieldWidth.stringValue + "\n"

        
        //Version 1.3
        text = text + String(comboBlackAndWhite.indexOfSelectedItem) + "\n"
        text = text + String(checkColor.state.rawValue) + "\n"
        text = text + String(comboColor.indexOfSelectedItem) + "\n"
        text = text + String(checkPolkaDot.state.rawValue) + "\n"
        text = text + String(sliderPolkaDot.floatValue) + "\n"
        text = text + textFieldCircleBlurCenterX.stringValue + "\n"
        text = text + String(stepperCircleBlurCenterX.floatValue) + "\n"
        text = text + textFieldCircleBlurCenterY.stringValue + "\n"
        text = text + String(stepperCircleBlurCenterY.floatValue) + "\n"
        text = text + textFieldFocusBlurCenterX.stringValue + "\n"
        text = text + String(stepperFocusBlurCenterX.floatValue) + "\n"
        text = text + textFieldFocusBlurCenterY.stringValue + "\n"
        text = text + String(stepperFocusBlurCenterY.floatValue) + "\n"
        text = text + textFieldFocusBlurAspect.stringValue + "\n"
        text = text + String(stepperFocusBlurAspect.floatValue) + "\n"
        text = text + String(radioAutoCrop.state.rawValue) + "\n"
        text = text + String(comboAutoCropFormat.indexOfSelectedItem) + "\n"
        text = text + String(radioCustomCrop.state.rawValue) + "\n"
        text = text + String(comboOriginCorner.indexOfSelectedItem) + "\n"
        text = text + String(radioCustomCropPercents.state.rawValue) + "\n"
        text = text + textFieldCustomCropPercentsOriginX.stringValue + "\n"
        text = text + String(stepperCustomCropPercentsOriginX.floatValue) + "\n"
        text = text + textFieldCustomCropPercentsOriginY.stringValue + "\n"
        text = text + String(stepperCustomCropPercentsOriginY.floatValue) + "\n"
        text = text + textFieldCustomCropPercentsWidth.stringValue + "\n"
        text = text + String(stepperCustomCropPercentsHeight.floatValue) + "\n"
        text = text + textFieldCustomCropPercentsHeight.stringValue + "\n"
        text = text + String(stepperCustomCropPercentsWidth.floatValue) + "\n"
        text = text + String(radioCustomCropPixels.state.rawValue) + "\n"
        text = text + textFieldCustomCropPixelsOriginX.stringValue + "\n"
        text = text + textFieldCustomCropPixelsOriginY.stringValue + "\n"
        text = text + textFieldCustomCropPixelsWidth.stringValue + "\n"
        text = text + textFieldCustomCropPixelsHeight.stringValue + "\n"
        text = text + String(checkCropPreview.state.rawValue) + "\n"
        text = text + textFieldHeight.stringValue + "\n"
        text = text + String(checkKeepAspect.state.rawValue) + "\n"
        text = text + String(checkKeepExifInfo.state.rawValue) + "\n"
        
        stateImagesPath.append(text)
    }
    
    
    //------------------------------------------------------------------
    // SaveCurrentState
    //------------------------------------------------------------------
    
    func SaveCurrentState()
    {
        if ( needToSaveState == true )
        {
            if ( currenState < numberOfStates )
            {
                if ( currenState < stateImagesPath.count - 1 )
                {
                    for i in ((currenState + 1)...(stateImagesPath.count - 1)).reversed()
                    {
                        stateImagesPath.remove(at: i)
                    }
                }
                
                SaveState()
                currenState = currenState + 1
            }
            else
            {
                SaveState()
                stateImagesPath.remove(at: 0)
            }
        }
        
        needToSaveState = true
    }
    
    
    //------------------------------------------------------------------
    // GetTextFontType
    //------------------------------------------------------------------
    
    func GetTextFontType(textFontTypeIndex: Int) -> String
    {
        var textFontType = String()
        
        if ( textFontTypeIndex == 0 )
        {
            textFontType = "American Typewriter"
        }
        else if ( textFontTypeIndex == 1 )
        {
            textFontType = "Arial"
        }
        else if ( textFontTypeIndex == 2 )
        {
            textFontType = "Chalkduster"
        }
        else if ( textFontTypeIndex == 3 )
        {
            textFontType = "Comic Sans MS"
        }
        else if ( textFontTypeIndex == 4 )
        {
            textFontType = "Copperplate"
        }
        else if ( textFontTypeIndex == 5 )
        {
            textFontType = "Didot"
        }
        else if ( textFontTypeIndex == 6 )
        {
            textFontType = "Futura"
        }
        else if ( textFontTypeIndex == 7 )
        {
            textFontType = "Geneva"
        }
        else if ( textFontTypeIndex == 8 )
        {
            textFontType = "Georgia"
        }
        else if ( textFontTypeIndex == 9 )
        {
            textFontType = "Gill Sans"
        }
        else if ( textFontTypeIndex == 10 )
        {
            textFontType = "Helvetica"
        }
        else if ( textFontTypeIndex == 11 )
        {
            textFontType = "Impact"
        }
        else if ( textFontTypeIndex == 12 )
        {
            textFontType = "Marker Felt"
        }
        else if ( textFontTypeIndex == 13 )
        {
            textFontType = "Monaco"
        }
        else if ( textFontTypeIndex == 14 )
        {
            textFontType = "Optima"
        }
        else if ( textFontTypeIndex == 15 )
        {
            textFontType = "Papyrus"
        }
        else if ( textFontTypeIndex == 16 )
        {
            textFontType = "Skia"
        }
        else if ( textFontTypeIndex == 17 )
        {
            textFontType = "Times New Roman"
        }
        else if ( textFontTypeIndex == 18 )
        {
            textFontType = "Trebuchet MS"
        }
        else if ( textFontTypeIndex == 19 )
        {
            textFontType = "Verdana"
        }
        else if ( textFontTypeIndex == 20 )
        {
            textFontType = "Segoe UI"
        }
        
        var fontExists = false
        
        for font in NSFontManager.shared.availableFontFamilies
        {
            if ( textFontType == font )
            {
                fontExists = true
                break
            }
        }
        
        if ( fontExists )
        {
            return textFontType
        }
        else
        {
            return NSFontManager.shared.availableFontFamilies[0]
        }
    }
    
    
    //------------------------------------------------------------------
    // FloatToFormattedString
    //------------------------------------------------------------------
    
    func FloatToFormattedString(_ number: Float) -> String
    {
        if ( 0.001 > number && number > -0.001 )
        {
            return "0"
        }
        else
        {
            return String(format: "%.2f", number)
        }
    }
    
    
    //------------------------------------------------------------------
    // controlTextDidChange
    //------------------------------------------------------------------
    
    func controlTextDidChange(_ obj: Notification)
    {
        UpdateImageEffect()
        SignalProfileChanges()
    }
    
    
    //------------------------------------------------------------------
    // tabView
    //------------------------------------------------------------------
    
    func tabView(_ tabView: NSTabView, didSelect tabViewItem: NSTabViewItem?)
    {
        if ( tabView.indexOfTabViewItem(tabViewItem!) != 3 )
        {
            if ( self.lastSelectedTab == 3 && self.checkCropPreview.state == .on )
            {
                self.checkCropPreview.state = .off
                self.UpdateImageEffect()
            }
        }
        
        self.lastSelectedTab = tabView.indexOfTabViewItem(tabViewItem!)
    }
}

// Helper function inserted by Swift 4.2 migrator.
fileprivate func convertToNSControlStateValue(_ input: Int) -> NSControl.StateValue {
	return NSControl.StateValue(rawValue: input)
}

struct initialValues
{
    let brightness: Float = 0
    let exposure: Float = 0
    let contrast: Float = 1.0
    let saturation: Float = 1.0
    let gamma: Float = 1.0
    let hue: Float = 0
    let red: Float = 1.0
    let green: Float = 1.0
    let blue: Float = 1.0
}
