//
//  ImageTools.swift
//  ImageForge Studio
//
//  Created by Cezar Popescu on 17/07/16.
//  Copyright © 2016 Cezar Popescu. All rights reserved.
//

import Cocoa
import GPUImage


//==================================================================
// ImageTools
//==================================================================

class ImageTools: NSObject
{
    //------------------------------------------------------------------
    // TransformImage
    //------------------------------------------------------------------
    
    static func TransformImage(_ image:NSImage, transform3D: CATransform3D) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageTransformFilter()
        stillImageFilter.transform3D = transform3D
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // SwirlImage
    //------------------------------------------------------------------
    
    static func SwirlImage(_ image:NSImage, radius:Float, angle:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageSwirlFilter()
        stillImageFilter.radius = (CGFloat)(radius)
        stillImageFilter.angle = (CGFloat)(angle)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // GlassSphereImage
    //------------------------------------------------------------------
    
    static func GlassSphereImage(_ image:NSImage, radius:Float, refractiveIndex:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageGlassSphereFilter()
        stillImageFilter.radius = (CGFloat)(radius)
        stillImageFilter.refractiveIndex = (CGFloat)(refractiveIndex)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // BlurImage
    //------------------------------------------------------------------
    
    static func BlurImage(_ image:NSImage, blurRadiusInPixels:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageGaussianBlurFilter()
        stillImageFilter.blurRadiusInPixels = (CGFloat)(blurRadiusInPixels)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // CircleBlurImage
    //------------------------------------------------------------------
    
    @objc static func CircleBlurImage(_ image:NSImage, blurSize:Float, blurCenterX:Float, blurCenterY:Float, blurRadius:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageGaussianBlurPositionFilter()
        stillImageFilter.blurSize = (CGFloat)(blurSize)
        stillImageFilter.blurCenter = CGPoint(x: (CGFloat)(blurCenterX), y: (CGFloat)(blurCenterY))
        stillImageFilter.blurRadius = (CGFloat)(blurRadius)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // FocusBlurImage
    //------------------------------------------------------------------
    
    @objc static func FocusBlurImage(_ image:NSImage, blurRadiusInPixels: Float, excludedBlurSize: Float, excludedCircleCenterX:Float, excludedCircleCenterY:Float, excludedCircleRadius:Float, aspectRatio: Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageGaussianSelectiveBlurFilter()
        stillImageFilter.blurRadiusInPixels = CGFloat(blurRadiusInPixels)
        stillImageFilter.excludeBlurSize = CGFloat(excludedBlurSize)
        stillImageFilter.excludeCirclePoint = CGPoint(x: (CGFloat)(excludedCircleCenterX), y: (CGFloat)(excludedCircleCenterY))
        stillImageFilter.excludeCircleRadius = CGFloat(excludedCircleRadius)
        stillImageFilter.aspectRatio = CGFloat(aspectRatio) / ( image.size.width / image.size.height)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // MotionBlurImage
    //------------------------------------------------------------------
    
    static func MotionBlurImage(_ image:NSImage, blurSize:Float, blurAngle:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageMotionBlurFilter()
        stillImageFilter.blurSize = (CGFloat)(blurSize)
        stillImageFilter.blurAngle = (CGFloat)(blurAngle)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // ZoomBlurImage
    //------------------------------------------------------------------
    
    static func ZoomBlurImage(_ image:NSImage, blurSize:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageZoomBlurFilter()
        stillImageFilter.blurSize = (CGFloat)(blurSize)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // SepiaImage
    //------------------------------------------------------------------
    
    static func SepiaImage(_ image:NSImage, intensity:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageSepiaFilter()
        stillImageFilter.intensity = (CGFloat)(intensity)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // VignetteImage
    //------------------------------------------------------------------
    
    static func VignetteImage(_ image:NSImage, offset:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageVignetteFilter()
        stillImageFilter.vignetteStart = 0.5 + (CGFloat)(offset)
        stillImageFilter.vignetteEnd = 0.75 + (CGFloat)(offset)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // OilPaintImage
    //------------------------------------------------------------------
    
    static func OilPaintImage(_ image:NSImage, radius:UInt) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageKuwaharaFilter()
        stillImageFilter.radius = radius
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // PixelateImage
    //------------------------------------------------------------------
    
    static func PixelateImage(_ image:NSImage, fractionalWidthOfAPixel:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImagePixellateFilter()
        stillImageFilter.fractionalWidthOfAPixel = (CGFloat)(fractionalWidthOfAPixel)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // HalftoneImage
    //------------------------------------------------------------------
    
    static func HalftoneImage(_ image:NSImage, fractionalWidthOfAPixel:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageHalftoneFilter()
        stillImageFilter.fractionalWidthOfAPixel = (CGFloat)(fractionalWidthOfAPixel)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // PolkaDotImage
    //------------------------------------------------------------------
    
    static func PolkaDotImage(_ image:NSImage, fractionalWidthOfAPixel:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImagePolkaDotFilter()
        stillImageFilter.fractionalWidthOfAPixel = (CGFloat)(fractionalWidthOfAPixel)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // ApplyEffectOnImage
    //------------------------------------------------------------------
    
    static func ApplyEffectOnImage(image: NSImage, effectName: String) -> NSImage
    {
        let imageData = image.tiffRepresentation!
        let imageToProcess = CIImage(data: imageData)
        let filter = CIFilter(name: "CIPhotoEffect" + effectName)
        filter?.setValue(imageToProcess, forKey: kCIInputImageKey)
        let resultImage = filter?.value(forKey: "outputImage") as! CIImage
        let processedImage = NSImage(cgImage: CIContext(options:nil).createCGImage(resultImage, from:resultImage.extent)!, size: image.size)
        
        return processedImage
    }
    
    
    //------------------------------------------------------------------
    // CartoonImage
    //------------------------------------------------------------------
    
    static func CartoonImage(_ image:NSImage, blurRadiusInPixels:Float, threshold:Float, quantizationLevels:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageSmoothToonFilter()
        stillImageFilter.blurRadiusInPixels = (CGFloat)(blurRadiusInPixels)
        stillImageFilter.threshold = (CGFloat)(threshold)
        stillImageFilter.quantizationLevels = (CGFloat)(quantizationLevels)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // GrayscaleImage
    //------------------------------------------------------------------
    
    static func GrayscaleImage(_ image:NSImage) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageGrayscaleFilter()
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // BrightnessImage
    //------------------------------------------------------------------
    
    static func BrightnessImage(_ image:NSImage, brightness:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageBrightnessFilter()
        stillImageFilter.brightness = (CGFloat)(brightness)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // ExposureImage
    //------------------------------------------------------------------
    
    static func ExposureImage(_ image:NSImage, exposure:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageExposureFilter()
        stillImageFilter.exposure = (CGFloat)(exposure)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // ContrastImage
    //------------------------------------------------------------------
    
    static func ContrastImage(_ image:NSImage, contrast:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageContrastFilter()
        stillImageFilter.contrast = (CGFloat)(contrast)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // SaturationImage
    //------------------------------------------------------------------
    
    static func SaturationImage(_ image:NSImage, saturation:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageSaturationFilter()
        stillImageFilter.saturation = (CGFloat)(saturation)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // GammaImage
    //------------------------------------------------------------------
    
    static func GammaImage(_ image:NSImage, gamma:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageGammaFilter()
        stillImageFilter.gamma = (CGFloat)(gamma)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // RGBImage
    //------------------------------------------------------------------
    
    static func RGBImage(_ image:NSImage, red:Float, green:Float, blue:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageRGBFilter()
        stillImageFilter.red = (CGFloat)(red)
        stillImageFilter.green = (CGFloat)(green)
        stillImageFilter.blue = (CGFloat)(blue)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // HueImage
    //------------------------------------------------------------------
    
    static func HueImage(_ image:NSImage, hue:Float) -> NSImage
    {
        let stillImageSource =  GPUImagePicture(image: image)
        let stillImageFilter = GPUImageHueFilter()
        stillImageFilter.hue = (CGFloat)(hue)
        
        stillImageSource?.addTarget(stillImageFilter)
        stillImageFilter.useNextFrameForImageCapture()
        stillImageSource?.processImage()
        
        return stillImageFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // TextWatermarkImage
    //------------------------------------------------------------------
    
    static func TextWatermarkImage(_ image:NSImage, text:String, textFontType:String, textFontSize:CGFloat, textColor:NSColor, position:Int, verticalOffset:CGFloat, horizontalOffset:CGFloat,
                                   opacity: CGFloat, useShadow: Bool, useStroke: Bool) -> NSImage
    {
        let mainImage = GPUImagePicture(image: image)
        let topImage = GPUImagePicture(image: CreateTextWatermark(image.size, text: text, textFontType: textFontType, textFontSize: textFontSize, textColor: textColor, position: position,
            verticalOffset: verticalOffset, horizontalOffset: horizontalOffset, useShadow: useShadow, useStroke: useStroke))
        let blendFilter = GPUImageAlphaBlendFilter()
        blendFilter.mix = opacity
        blendFilter.shouldSmoothlyScaleOutput = true
        
        mainImage?.addTarget(blendFilter)
        topImage?.addTarget(blendFilter)
        
        blendFilter.useNextFrameForImageCapture()
        mainImage?.processImage()
        topImage?.processImage()
        
        return blendFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // TextWatermarkImage2
    //------------------------------------------------------------------
    
    static func TextWatermarkImageRaw(_ image:NSImage, text:String, textFontType:String, textFontSize:CGFloat, textColor:NSColor, position:Int, verticalOffset:CGFloat, horizontalOffset:CGFloat,
                                   opacity: CGFloat, useShadow: Bool, useStroke: Bool) -> NSImage
    {
        let newImage: NSImage = image.copy() as! NSImage
        let topImage = CreateTextWatermark(image.size, text: text, textFontType: textFontType, textFontSize: textFontSize, textColor: textColor, position: position, verticalOffset: verticalOffset, horizontalOffset: horizontalOffset, useShadow: useShadow, useStroke: useStroke)
        
        newImage.lockFocus()
        
        topImage.draw(in: NSRect(origin: NSPoint.zero, size: image.size), from: NSRect(origin: NSPoint.zero, size: topImage.size), operation: .sourceOver, fraction: opacity)
        
        newImage.unlockFocus()
        
        return newImage
    }
    
    
    //------------------------------------------------------------------
    // CreateTextWatermark
    //------------------------------------------------------------------
    
    static func CreateTextWatermark(_ imageSize:NSSize, text:String, textFontType:String, textFontSize:CGFloat, textColor:NSColor, position:Int, verticalOffset:CGFloat, horizontalOffset:CGFloat,
                                    useShadow:Bool, useStroke:Bool) -> NSImage
    {
        let newImage = NSImage(size: imageSize)
        
        newImage.lockFocus()
        
        var newImageRect = CGRect.zero
        newImageRect.size = newImage.size
        
        let textStyle = NSMutableParagraphStyle.default.mutableCopy() as! NSMutableParagraphStyle
        textStyle.alignment = NSTextAlignment.center
        
        let textShadow = NSShadow()
        textShadow.shadowColor = NSColor.black
        textShadow.shadowBlurRadius = 3.0
        textShadow.shadowOffset = NSSize(width: 3.0, height: -3.0)
        
        if ( useShadow )
        {
            textShadow.shadowColor = NSColor.black
        }
        else
        {
            textShadow.shadowColor = NSColor.clear
        }
        
        var textStrokeColor = NSColor()
        
        if ( useStroke )
        {
            textStrokeColor = NSColor.black
        }
        else
        {
            textStrokeColor = NSColor.clear
        }
        
        let textFont = NSFont(name: textFontType, size: textFontSize)
        let textFontAttributes = [convertFromNSAttributedStringKey(NSAttributedString.Key.font): textFont!, convertFromNSAttributedStringKey(NSAttributedString.Key.shadow): textShadow, convertFromNSAttributedStringKey(NSAttributedString.Key.foregroundColor): textColor, convertFromNSAttributedStringKey(NSAttributedString.Key.paragraphStyle): textStyle,
                                  convertFromNSAttributedStringKey(NSAttributedString.Key.strokeColor): textStrokeColor, convertFromNSAttributedStringKey(NSAttributedString.Key.strokeWidth): -2.0] as [String : Any]
        
        let textWidth = text.boundingRect(with: newImageRect.size, options: NSString.DrawingOptions.usesLineFragmentOrigin, attributes: convertToOptionalNSAttributedStringKeyDictionary(textFontAttributes)).width
        let textHeight = text.boundingRect(with: newImageRect.size, options: NSString.DrawingOptions.usesLineFragmentOrigin, attributes: convertToOptionalNSAttributedStringKeyDictionary(textFontAttributes)).height
        
        var textRectangle = CGRect(x: 0, y: 0, width: 0, height: 0)
        
        // Bottom Left
        if ( position == 0 )
        {
            textRectangle = CGRect(x: 0, y: 0, width: textWidth, height: textHeight)
        }
            
            // Bottom Right
        else if ( position == 1 )
        {
            textRectangle = CGRect(x: newImageRect.size.width - textWidth, y: 0, width: textWidth, height: textHeight)
        }
            
            // Top Left
        else if ( position == 2 )
        {
            textRectangle = CGRect(x: 0, y: newImageRect.size.height - textHeight, width: textWidth, height: textHeight)
        }
            
            // Top Right
        else if ( position == 3 )
        {
            textRectangle = CGRect(x: newImageRect.size.width - textWidth, y: newImageRect.size.height - textHeight, width: textWidth, height: textHeight)
        }
            
            // Center
        else if ( position == 4 )
        {
            textRectangle = CGRect(x: (newImageRect.size.width - textWidth) / 2, y: (newImageRect.size.height - textHeight) / 2, width: textWidth, height: textHeight)
        }
        
        text.draw(in: NSOffsetRect(textRectangle, horizontalOffset, verticalOffset), withAttributes: convertToOptionalNSAttributedStringKeyDictionary(textFontAttributes))
        
        newImage.unlockFocus()
        
        return newImage
    }
    
    
    //------------------------------------------------------------------
    // BringImageToActualSize
    //------------------------------------------------------------------
    
    static func BringImageToActualSize(_ image: NSImage, url:NSURL) -> NSImage
    {
        let actualSize = SizeForImageAtURL(url: url)
        
        if ( actualSize?.width == image.size.width && actualSize?.height == image.size.height )
        {
            return image
        }
        else
        {
            return ResizeImage(image, width: actualSize!.width, height: actualSize!.height)
        }
    }
    
    
    //------------------------------------------------------------------
    // SizeForImageAtURL
    //------------------------------------------------------------------
    
    static func SizeForImageAtURL(url: NSURL) -> CGSize?
    {
        guard let imageReps = NSBitmapImageRep.imageReps(withContentsOf: url as URL) else { return nil }
        return imageReps.reduce(CGSize.zero, { (size: CGSize, rep: NSImageRep) -> CGSize in
            return CGSize(width: max(size.width, CGFloat(rep.pixelsWide)), height: max(size.height, CGFloat(rep.pixelsHigh)))
        })
    }
    
    
    //------------------------------------------------------------------
    // LogoWatermarkImage
    //------------------------------------------------------------------
    
    static func LogoWatermarkImage(_ image:NSImage, logo:NSImage, scale:CGFloat, position:Int, verticalOffset:CGFloat, horizontalOffset:CGFloat, opacity: CGFloat) -> NSImage
    {
        let mainImage = GPUImagePicture(image: image)
        let topImage = GPUImagePicture(image: CreateLogoWatermark(image.size, logo: logo, scale: scale, position: position, verticalOffset: verticalOffset, horizontalOffset: horizontalOffset))
        let blendFilter = GPUImageAlphaBlendFilter()
        blendFilter.mix = opacity
        blendFilter.shouldSmoothlyScaleOutput = true
        
        mainImage?.addTarget(blendFilter)
        topImage?.addTarget(blendFilter)
        
        blendFilter.useNextFrameForImageCapture()
        mainImage?.processImage()
        topImage?.processImage()
        
        return blendFilter.imageFromCurrentFramebuffer()
    }
    
    
    //------------------------------------------------------------------
    // LogoWatermarkImageRaw
    //------------------------------------------------------------------
    
    static func LogoWatermarkImageRaw(_ image:NSImage, logo:NSImage, scale:CGFloat, position:Int, verticalOffset:CGFloat, horizontalOffset:CGFloat, opacity: CGFloat) -> NSImage
    {
        let newImage = image.copy() as! NSImage
        let topImage = CreateLogoWatermark(image.size, logo: logo, scale: scale, position: position, verticalOffset: verticalOffset, horizontalOffset: horizontalOffset)
        
        newImage.lockFocus()
        
        topImage.draw(in: NSRect(origin: NSPoint.zero, size: image.size), from: NSRect(origin: NSPoint.zero, size: topImage.size), operation: .sourceOver, fraction: opacity)
        
        newImage.unlockFocus()
        
        return newImage
    }
    
    
    //------------------------------------------------------------------
    // CreateLogoWatermark
    //------------------------------------------------------------------
    
    static func CreateLogoWatermark(_ imageSize:NSSize, logo:NSImage, scale:CGFloat, position:Int, verticalOffset:CGFloat, horizontalOffset:CGFloat) -> NSImage
    {
        let newImage = NSImage(size: imageSize)
        
        newImage.lockFocus()
        
        var newImageRect = CGRect.zero
        newImageRect.size = newImage.size
        
        let imageWidth = logo.size.width * scale
        let imageHeight = logo.size.height * scale
        
        var textRectangle = CGRect(x: 0, y: 0, width: 0, height: 0)
        
        // Bottom Left
        if ( position == 0 )
        {
            textRectangle = CGRect(x: 0, y: 0, width: imageWidth, height: imageHeight)
        }
            
            // Bottom Right
        else if ( position == 1 )
        {
            textRectangle = CGRect(x: newImageRect.size.width - imageWidth, y: 0, width: imageWidth, height: imageHeight)
        }
            
            // Top Left
        else if ( position == 2 )
        {
            textRectangle = CGRect(x: 0, y: newImageRect.size.height - imageHeight, width: imageWidth, height: imageHeight)
        }
            
            // Top Right
        else if ( position == 3 )
        {
            textRectangle = CGRect(x: newImageRect.size.width - imageWidth, y: newImageRect.size.height - imageHeight, width: imageWidth, height: imageHeight)
        }
            
            // Center
        else if ( position == 4 )
        {
            textRectangle = CGRect(x: (newImageRect.size.width - imageWidth) / 2, y: (newImageRect.size.height - imageHeight) / 2, width: imageWidth, height: imageHeight)
        }
        
        logo.draw(in: NSOffsetRect(textRectangle, horizontalOffset, verticalOffset))
        
        newImage.unlockFocus()
        
        return newImage
    }
    
    
    //------------------------------------------------------------------
    // RotateImage
    //------------------------------------------------------------------
    
    static func RotateImage(_ image: NSImage, degrees:CGFloat) -> NSImage
    {
        if ( degrees == 0 || degrees == 360 )
        {
            return image
        }
        
        var imageBounds = NSZeroRect ; imageBounds.size = image.size
        let pathBounds = NSBezierPath(rect: imageBounds)
        var transform = AffineTransform.identity
        transform.rotate(byDegrees: degrees)
        pathBounds.transform(using: transform)
        let rotatedBounds:NSRect = NSMakeRect(NSZeroPoint.x, NSZeroPoint.y ,pathBounds.bounds.size.width, pathBounds.bounds.size.height)
        let rotatedImage = NSImage(size: rotatedBounds.size)
        
        imageBounds.origin.x = NSMidX(rotatedBounds) - (NSWidth(imageBounds) / 2)
        imageBounds.origin.y  = NSMidY(rotatedBounds) - (NSHeight(imageBounds) / 2)
        
        transform = AffineTransform.identity
        transform.translate(x: +(NSWidth(rotatedBounds) / 2 ), y: +(NSHeight(rotatedBounds) / 2))
        transform.rotate(byDegrees: degrees)
        transform.translate(x: -(NSWidth(rotatedBounds) / 2 ), y: -(NSHeight(rotatedBounds) / 2))
        
        rotatedImage.lockFocus()
        (transform as NSAffineTransform).concat()
        image.draw(in: imageBounds, from: NSZeroRect, operation: NSCompositingOperation.copy, fraction: 1.0)
        rotatedImage.unlockFocus()
        
        return rotatedImage
    }
    
    
    //------------------------------------------------------------------
    // ResizeImage
    //------------------------------------------------------------------
    
    static func ResizeImage(_ image: NSImage, width: CGFloat, height: CGFloat) -> NSImage
    {
        let newImage = NSImage(size: CGSize(width: width, height: height))
        
        newImage.lockFocus()
        
        var newImageRect = CGRect.zero
        newImageRect.size = newImage.size
        image.draw(in: newImageRect)
        
        newImage.unlockFocus()
        
        return newImage
    }
    
    
    static func AntiAliasImage(_ image: NSImage) -> NSImage
    {
        var imageBounds = NSZeroRect
        imageBounds.size = image.size
        let antiAliasedImage = image
        
        antiAliasedImage.lockFocus()
        antiAliasedImage.draw(in: imageBounds, from: NSZeroRect, operation: NSCompositingOperation.copy, fraction: 1.0)
        antiAliasedImage.unlockFocus()
        
        return antiAliasedImage
    }
    
    
    //------------------------------------------------------------------
    // CropImage
    //------------------------------------------------------------------
    
    static func CropImage(_ image: NSImage, originX: CGFloat, originY: CGFloat, width: CGFloat, height: CGFloat, originCorner: Int) -> NSImage
    {
        // Dreptunghiul de crop practic nu exista deci returnam imaginea originala
        if ( width < 1 || height < 1 )
        {
            return image
        }
        
        // Dreptunghiul de crop este in afara imaginii originale deci returnam imaginea originala
        if ( originX >= 0 && originY >= 0 )
        {
            if ( originX > image.size.width || originY > image.size.height )
            {
                return image
            }
        }
        else if ( originX >= 0 && originY < 0 )
        {
            if ( originX > image.size.width || originY > height )
            {
                return image
            }
        }
        else if ( originX < 0 && originY >= 0 )
        {
            if ( originX > width || originY > image.size.height )
            {
                return image
            }
        }
        else if ( originX < 0 && originY < 0 )
        {
            if ( originX > width || originY > height )
            {
                return image
            }
        }
        
        let canvasSize = CalculateCroppedImageSize(image, originX: originX, originY: originY, width: width, height: height)
        
        // Verificam dimensiunile imaginii decupate din nou just in case
        if ( canvasSize.width <= 0 || canvasSize.height <= 0 )
        {
            return image
        }
        
        let newImage = NSImage(size: CGSize(width: canvasSize.width, height: canvasSize.height))
        
        newImage.lockFocus()
        
        var rectOriginX:CGFloat = 0
        var rectOriginY:CGFloat = 0
        
        //Bottom Left
        if ( originCorner == 0 )
        {
            if ( originX >= 0 )
            {
                rectOriginX = -originX
            }
            else
            {
                rectOriginX = 0
            }
            
            if ( originY >= 0 )
            {
                rectOriginY = -originY
            }
            else
            {
                rectOriginY = 0
            }
        }
            //Bottom Right
        else if ( originCorner == 1 )
        {
            if ( originX >= 0 )
            {
                if ( image.size.width - canvasSize.width - originX >= 0 )
                {
                    rectOriginX = -image.size.width + canvasSize.width + originX
                }
                else
                {
                    rectOriginX = 0
                }
            }
            else
            {
                if ( image.size.width - canvasSize.width >= 0 )
                {
                    rectOriginX = -(image.size.width - canvasSize.width)
                }
                else
                {
                    rectOriginX = 0
                }
            }
            
            if ( originY >= 0 )
            {
                rectOriginY = -originY
            }
            else
            {
                rectOriginY = 0
            }
        }
            //Top Left
        else if ( originCorner == 2 )
        {
            if ( originX >= 0 )
            {
                rectOriginX = -originX
            }
            else
            {
                rectOriginX = 0
            }
            
            if ( originY >= 0 )
            {
                if ( image.size.height - canvasSize.height - originY >= 0 )
                {
                    rectOriginY = -(image.size.height - canvasSize.height - originY)
                }
                else
                {
                    rectOriginY = 0
                }
            }
            else
            {
                if ( image.size.height - canvasSize.height >= 0 )
                {
                    rectOriginY = -(image.size.height - canvasSize.height)
                }
                else
                {
                    rectOriginY = 0
                }
            }
        }
            //Top Right
        else if ( originCorner == 3 )
        {
            if ( originX >= 0 )
            {
                if ( image.size.width - canvasSize.width - originX >= 0 )
                {
                    rectOriginX = -image.size.width + canvasSize.width + originX
                }
                else
                {
                    rectOriginX = 0
                }
            }
            else
            {
                if ( image.size.width - canvasSize.width >= 0 )
                {
                    rectOriginX = -(image.size.width - canvasSize.width)
                }
                else
                {
                    rectOriginX = 0
                }
            }
            
            if ( originY >= 0 )
            {
                if ( image.size.height - canvasSize.height - originY >= 0 )
                {
                    rectOriginY = -(image.size.height - canvasSize.height - originY)
                }
                else
                {
                    rectOriginY = 0
                }
            }
            else
            {
                if ( image.size.height - canvasSize.height >= 0 )
                {
                    rectOriginY = -(image.size.height - canvasSize.height)
                }
                else
                {
                    rectOriginY = 0
                }
            }
        }
        
        
        let newImageRect = CGRect(x: rectOriginX, y: rectOriginY, width: image.size.width, height: image.size.height)
        image.draw(in: newImageRect)
        
        newImage.unlockFocus()
        
        return newImage
    }
    
    
    //------------------------------------------------------------------
    // CalculateCroppedImageSize
    //------------------------------------------------------------------
    
    static func CalculateCroppedImageSize(_ image: NSImage, originX: CGFloat, originY: CGFloat, width: CGFloat, height: CGFloat) -> CGSize
    {
        var canvasSizeWidth:CGFloat = 0
        var canvasSizeHeight:CGFloat = 0
        
        if ( originX >= 0 && originY >= 0 )
        {
            if ( originX + width <= image.size.width && originY + height <= image.size.height )
            {
                canvasSizeWidth = width
                canvasSizeHeight = height
            }
            else if ( originX + width <= image.size.width && originY + height > image.size.height )
            {
                canvasSizeWidth = width
                canvasSizeHeight = image.size.height - originY
            }
            else if ( originX + width > image.size.width && originY + height <= image.size.height )
            {
                canvasSizeWidth = image.size.width - originX
                canvasSizeHeight = height
            }
            else if ( originX + width > image.size.width && originY + height > image.size.height )
            {
                canvasSizeWidth = image.size.width - originX
                canvasSizeHeight = image.size.height - originY
            }
        }
        else if ( originX <= 0 && originY >= 0 )
        {
            if ( originX + width <= image.size.width && originY + height <= image.size.height )
            {
                canvasSizeWidth = width + originX
                canvasSizeHeight = height
            }
            else if ( originX + width <= image.size.width && originY + height > image.size.height )
            {
                canvasSizeWidth = width + originX
                canvasSizeHeight = image.size.height - originY
            }
            else if ( originX + width > image.size.width && originY + height <= image.size.height )
            {
                canvasSizeWidth = image.size.width
                canvasSizeHeight = height
            }
            else if ( originX + width > image.size.width && originY + height > image.size.height )
            {
                canvasSizeWidth = image.size.width
                canvasSizeHeight = image.size.height - originY
            }
        }
        else if ( originX >= 0 && originY <= 0 )
        {
            if ( originX + width <= image.size.width && originY + height <= image.size.height )
            {
                canvasSizeWidth = width
                canvasSizeHeight = height + originY
            }
            else if ( originX + width <= image.size.width && originY + height > image.size.height )
            {
                canvasSizeWidth = width
                canvasSizeHeight = image.size.height
            }
            else if ( originX + width > image.size.width && originY + height <= image.size.height )
            {
                canvasSizeWidth = image.size.width - originX
                canvasSizeHeight = height + originY
            }
            else if ( originX + width > image.size.width && originY + height > image.size.height )
            {
                canvasSizeWidth = image.size.width - originX
                canvasSizeHeight = image.size.height
            }
        }
        else if ( originX <= 0 && originY <= 0 )
        {
            if ( originX + width <= image.size.width && originY + height <= image.size.height )
            {
                canvasSizeWidth = width + originX
                canvasSizeHeight = height + originY
            }
            else if ( originX + width <= image.size.width && originY + height > image.size.height )
            {
                canvasSizeWidth = width + originX
                canvasSizeHeight = image.size.height
            }
            else if ( originX + width > image.size.width && originY + height <= image.size.height )
            {
                canvasSizeWidth = image.size.width
                canvasSizeHeight = height + originY
            }
            else if ( originX + width > image.size.width && originY + height > image.size.height )
            {
                canvasSizeWidth = image.size.width
                canvasSizeHeight = image.size.height
            }
        }
        
        return CGSize(width: canvasSizeWidth, height: canvasSizeHeight)
    }
    
    
    //------------------------------------------------------------------
    // DrawCropRectangleOnImage
    //------------------------------------------------------------------
    
    static func DrawCropRectangleOnImage( image: NSImage, originX: CGFloat, originY: CGFloat, width: CGFloat, height: CGFloat, originCorner: Int) -> NSImage
    {
        let newImage = NSImage(size: image.size)
        
        var previewOriginX: CGFloat = 0
        var previewOriginY: CGFloat = 0
        let previewWidth: CGFloat = width
        let previewHeight: CGFloat = height
        
        //Bottom Left
        if ( originCorner == 0 )
        {
            previewOriginX = originX
            previewOriginY = originY
        }
            //Bottom Right
        else if ( originCorner == 1 )
        {
            previewOriginX = image.size.width - width - originX
            previewOriginY = originY
        }
            //Top Left
        else if ( originCorner == 2 )
        {
            previewOriginX = originX
            previewOriginY = image.size.height - height - originY
        }
            //Top Right
        else if ( originCorner == 3 )
        {
            previewOriginX = image.size.width - width - originX
            previewOriginY = image.size.height - height - originY
        }
        
        newImage.lockFocus()
        
        let previewRect = CGRect(x: previewOriginX, y: previewOriginY, width: previewWidth, height: previewHeight)
        let imageRect = CGRect(x: 0, y: 0, width: image.size.width, height: image.size.height)
        
        NSColor(red: 1, green: 1, blue: 1, alpha: 0.6).setFill()
        imageRect.fill(using: .sourceOver)
        
        previewRect.fill(using: .sourceOut)
        
        image.draw(in: imageRect, from: imageRect, operation: .destinationOver, fraction: 1)
        
        newImage.unlockFocus()
        
        return newImage
    }
    
    
    //------------------------------------------------------------------
    // CalculateAutoCropRectangle
    //------------------------------------------------------------------
    
    static func CalculateAutoCropRectangle( image: NSImage, format: Int) -> NSRect
    {
        let cropRect: NSRect
        
        let imageAspectRatio = Float(image.size.width / image.size.height)
        var originX: CGFloat = 0
        var originY: CGFloat = 0
        var width: CGFloat = 0
        var height: CGFloat = 0
        
        // 1:1 aspect ratio format
        if ( format == 0 )
        {
            if ( imageAspectRatio >= 1 )
            {
                originX = CGFloat((image.size.width - image.size.height) / 2)
                originY = 0
                width = CGFloat(image.size.height)
                height = CGFloat(image.size.height)
            }
            else
            {
                originX = 0
                originY = CGFloat((image.size.height - image.size.width) / 2)
                width = CGFloat(image.size.width)
                height = CGFloat(image.size.width)
            }
        }
            
            // 4:3 aspect ratio format
        else if ( format == 1 )
        {
            if ( imageAspectRatio >= 1 )
            {
                if ( image.size.width >= image.size.height * 4 / 3 )
                {
                    originX = CGFloat(image.size.width / 2 - image.size.height * 4 / 6)
                    originY = 0
                    width = CGFloat(image.size.height * 4 / 3)
                    height = CGFloat(image.size.height)
                }
                else
                {
                    originX = 0
                    originY = CGFloat(image.size.height / 2 - image.size.width * 3 / 8)
                    width = CGFloat(image.size.width)
                    height = CGFloat(image.size.width * 3 / 4)
                }
            }
            else
            {
                if ( image.size.width >= image.size.height * 3 / 4 )
                {
                    originX = CGFloat(image.size.width / 2 - image.size.height * 3 / 8)
                    originY = 0
                    width = CGFloat(image.size.height * 3 / 4)
                    height = CGFloat(image.size.height)
                }
                else
                {
                    originX = 0
                    originY = CGFloat(image.size.height / 2 - image.size.width * 4 / 6)
                    width = CGFloat(image.size.width)
                    height = CGFloat(image.size.width * 4 / 3)
                }
            }
        }
            
            // 3:2 aspect ratio format
        else if ( format == 2 )
        {
            if ( imageAspectRatio >= 1 )
            {
                if ( image.size.width >= image.size.height * 3 / 2 )
                {
                    originX = CGFloat(image.size.width / 2 - image.size.height * 3 / 4)
                    originY = 0
                    width = CGFloat(image.size.height * 3 / 2)
                    height = CGFloat(image.size.height)
                }
                else
                {
                    originX = 0
                    originY = CGFloat(image.size.height / 2 - image.size.width / 3)
                    width = CGFloat(image.size.width)
                    height = CGFloat(image.size.width * 2 / 3)
                }
            }
            else
            {
                if ( image.size.width >= image.size.height * 2 / 3 )
                {
                    originX = CGFloat(image.size.width / 2 - image.size.height * 2 / 6)
                    originY = 0
                    width = CGFloat(image.size.height * 2 / 3)
                    height = CGFloat(image.size.height)
                }
                else
                {
                    originX = 0
                    originY = CGFloat(image.size.height / 2 - image.size.width * 3 / 4)
                    width = CGFloat(image.size.width)
                    height = CGFloat(image.size.width * 3 / 2)
                }
            }
        }
            
            // 16:9 aspect ratio format
        else if ( format == 3 )
        {
            if ( imageAspectRatio >= 1 )
            {
                if ( image.size.width >= image.size.height * 16 / 9 )
                {
                    originX = CGFloat(image.size.width / 2 - image.size.height * 16 / 18)
                    originY = 0
                    width = CGFloat(image.size.height * 16 / 9)
                    height = CGFloat(image.size.height)
                }
                else
                {
                    originX = 0
                    originY = CGFloat(image.size.height / 2 - image.size.width * 9 / 32)
                    width = CGFloat(image.size.width)
                    height = CGFloat(image.size.width * 9 / 16)
                }
            }
            else
            {
                if ( image.size.width >= image.size.height * 9 / 16 )
                {
                    originX = CGFloat(image.size.width / 2 - image.size.height * 9 / 32)
                    originY = 0
                    width = CGFloat(image.size.height * 9 / 16)
                    height = CGFloat(image.size.height)
                }
                else
                {
                    originX = 0
                    originY = CGFloat(image.size.height / 2 - image.size.width * 16 / 18)
                    width = CGFloat(image.size.width)
                    height = CGFloat(image.size.width * 16 / 9)
                }
            }
        }
        
            // 16:10 aspect ratio format
        else if ( format == 4 )
        {
            if ( imageAspectRatio >= 1 )
            {
                if ( image.size.width >= image.size.height * 16 / 10 )
                {
                    originX = CGFloat(image.size.width / 2 - image.size.height * 16 / 20)
                    originY = 0
                    width = CGFloat(image.size.height * 16 / 10)
                    height = CGFloat(image.size.height)
                }
                else
                {
                    originX = 0
                    originY = CGFloat(image.size.height / 2 - image.size.width * 10 / 32)
                    width = CGFloat(image.size.width)
                    height = CGFloat(image.size.width * 10 / 16)
                }
            }
            else
            {
                if ( image.size.width >= image.size.height * 10 / 16 )
                {
                    originX = CGFloat(image.size.width / 2 - image.size.height * 10 / 32)
                    originY = 0
                    width = CGFloat(image.size.height * 10 / 16)
                    height = CGFloat(image.size.height)
                }
                else
                {
                    originX = 0
                    originY = CGFloat(image.size.height / 2 - image.size.width * 16 / 20)
                    width = CGFloat(image.size.width)
                    height = CGFloat(image.size.width * 16 / 10)
                }
            }
        }
        
        cropRect = NSRect(x: originX, y: originY, width: width, height: height)
        
        return cropRect
    }
    
    
    //------------------------------------------------------------------
    // ChangeImageExif
    //------------------------------------------------------------------
    
    static func ChangeImageExif(originalImagePath: String, resizedImagePath: String)
    {
        //Extrage exif info de la imaginea originala
        let originalImageSource = CGImageSourceCreateWithURL(NSURL(fileURLWithPath: originalImagePath) as CFURL, nil)
        
        if ( originalImageSource == nil )
        {
            return
        }
        
        let originalMetaData: NSDictionary = CGImageSourceCopyPropertiesAtIndex(originalImageSource!, 0, nil)!
        
        //Setam exif info pentru imaginea redimensionata
        let newImageSource = CGImageSourceCreateWithURL(NSURL(fileURLWithPath: resizedImagePath) as CFURL, nil)
        
        if ( newImageSource == nil )
        {
            return
        }
        
        let creationDate = ImageCreationDate(path: originalImagePath)
        
        let UTI = CGImageSourceGetType(newImageSource!)
        let destination = CGImageDestinationCreateWithURL(NSURL(fileURLWithPath: resizedImagePath) as CFURL, UTI!, 1, nil)
        
        if ( destination == nil )
        {
            return
        }
        
        CGImageDestinationAddImageFromSource(destination!, newImageSource!, 0, originalMetaData)
        if ( !CGImageDestinationFinalize(destination!) )
        {
            return
        }
        
        do
        {
            try FileManager.default.setAttributes([
                FileAttributeKey.creationDate: creationDate],ofItemAtPath: resizedImagePath)
        }
        catch
        {
            print ("ERROR");
        }
    }
    
    
    //------------------------------------------------------------------
    // ImageCreationDate
    //------------------------------------------------------------------
    
    static func ImageCreationDate(path: String) -> Date
    {
        var date = Date()
        do
        {
            let attr = try FileManager.default.attributesOfItem(atPath: path)
            date = (attr[FileAttributeKey.creationDate] as? Date)!
        } catch
        {
            return Date()
        }
        
        return date
    }
    
    
    //------------------------------------------------------------------
    // SaveImage
    //------------------------------------------------------------------
    
    static func SaveImage(_ image:NSImage, path:String, format:Int, quality:CGFloat) -> Bool
    {
        let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(image.size.width), pixelsHigh: Int(image.size.height), bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                                      isPlanar: false, colorSpaceName: NSColorSpaceName.deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        bitmap.size = image.size
        
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
        image.draw(at: CGPoint.zero, from: NSRect.zero, operation: NSCompositingOperation.sourceOver, fraction: 1.0)
        NSGraphicsContext.restoreGraphicsState()
        
        // JPG, JPEG, JPE
        if ( format == 0 || format == 1 || format == 2 )
        {
            let jpgData = bitmap.representation(using: .jpeg, properties: convertToNSBitmapImageRepPropertyKeyDictionary([convertFromNSBitmapImageRepPropertyKey(NSBitmapImageRep.PropertyKey.compressionFactor):quality]))
            return ((((try? jpgData?.write(to: URL(fileURLWithPath: path), options: [.atomic])) as ()??)) != nil)
        }
        
        // JP2, JPX
        if ( format == 3 || format == 4 )
        {
            let jpgData = bitmap.representation(using: .jpeg2000, properties: convertToNSBitmapImageRepPropertyKeyDictionary([convertFromNSBitmapImageRepPropertyKey(NSBitmapImageRep.PropertyKey.compressionFactor):quality]))
            return ((((try? jpgData?.write(to: URL(fileURLWithPath: path), options: [.atomic])) as ()??)) != nil)
        }
            
            // PNG
        else if ( format == 5 )
        {
            let pngData = bitmap.representation(using: .png, properties: convertToNSBitmapImageRepPropertyKeyDictionary([:]))
            return ((((try? pngData?.write(to: URL(fileURLWithPath: path), options: [.atomic])) as ()??)) != nil)
        }
            
            // TIFF sau TIF
        else if ( format == 6 || format == 7 )
        {
            let tiffData = bitmap.representation(using: .tiff, properties: convertToNSBitmapImageRepPropertyKeyDictionary([:]))
            return ((((try? tiffData?.write(to: URL(fileURLWithPath: path), options: [.atomic])) as ()??)) != nil)
        }
            
            // GIF
        else if ( format == 8 )
        {
            let gifData = bitmap.representation(using: .gif, properties: convertToNSBitmapImageRepPropertyKeyDictionary([:]))
            return ((((try? gifData?.write(to: URL(fileURLWithPath: path), options: [.atomic])) as ()??)) != nil)
        }
            
            // BMP
        else if ( format == 9 )
        {
            let bmpData = bitmap.representation(using: .bmp, properties: convertToNSBitmapImageRepPropertyKeyDictionary([:]))
            return ((((try? bmpData?.write(to: URL(fileURLWithPath: path), options: [.atomic])) as ()??)) != nil)
        }
            
            // HEIF, HEIC
        else if ( format == 10 || format == 11 )
        {
            return saveAsHEIF(image, outputUrl: URL(fileURLWithPath: path))
        }
            
            // Keep Original
        else if ( format == 12 )
        {
            return saveAsHEIF(image, outputUrl: URL(fileURLWithPath: path))
        }
        
        return false
    }
    
    //------------------------------------------------------------------
    // saveAsHEIF
    //------------------------------------------------------------------
    
    static func saveAsHEIF(_ image: NSImage, outputUrl: URL) -> Bool {
        
        let tempFrameURL = NSURL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("frame" + String(Int64(NSDate().timeIntervalSince1970 * 1000)) + ".png")
        if (!SaveImage(image, path: tempFrameURL!.path, format: 5, quality: 1.0))
        {
            return false
        }
        
        guard let source = CGImageSourceCreateWithURL(tempFrameURL! as CFURL, nil) else { return false }
        guard let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return false }
        
        if #available(OSX 10.13, *) {
            guard let destination = CGImageDestinationCreateWithURL(
                outputUrl as CFURL,
                AVFileType.heic as CFString,
                1, nil
                ) else {
                    return false
            }
            
            CGImageDestinationAddImageAndMetadata(destination, image, nil, nil)
            CGImageDestinationFinalize(destination)
        } else {
            // Fallback on earlier versions
        }
        
        do
        {
            try FileManager.default.removeItem(atPath: tempFrameURL!.path)
        }
        catch let error as NSError
        {
            print("Remove failed: \(error)")
        }
        
        return true
        
    }
}


// Helper function inserted by Swift 4.2 migrator.
fileprivate func convertFromNSAttributedStringKey(_ input: NSAttributedString.Key) -> String {
	return input.rawValue
}

// Helper function inserted by Swift 4.2 migrator.
fileprivate func convertToOptionalNSAttributedStringKeyDictionary(_ input: [String: Any]?) -> [NSAttributedString.Key: Any]? {
	guard let input = input else { return nil }
	return Dictionary(uniqueKeysWithValues: input.map { key, value in (NSAttributedString.Key(rawValue: key), value)})
}

// Helper function inserted by Swift 4.2 migrator.
fileprivate func convertToNSBitmapImageRepPropertyKeyDictionary(_ input: [String: Any]) -> [NSBitmapImageRep.PropertyKey: Any] {
	return Dictionary(uniqueKeysWithValues: input.map { key, value in (NSBitmapImageRep.PropertyKey(rawValue: key), value)})
}

// Helper function inserted by Swift 4.2 migrator.
fileprivate func convertFromNSBitmapImageRepPropertyKey(_ input: NSBitmapImageRep.PropertyKey) -> String {
	return input.rawValue
}
