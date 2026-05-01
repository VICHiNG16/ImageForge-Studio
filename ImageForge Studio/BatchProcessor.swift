//
//  BatchProcessor.swift
//  ImageForge Studio
//

import Cocoa

enum BatchResizeMode {
    case none
    case exact(width: CGFloat, height: CGFloat)
    case fixedWidth(CGFloat)
    case fixedHeight(CGFloat)
    case fit(width: CGFloat, height: CGFloat)
    case percent(width: CGFloat, height: CGFloat)
}

struct BatchCropSettings {
    let enabled: Bool
    let originX: CGFloat
    let originY: CGFloat
    let width: CGFloat
    let height: CGFloat
    let originCorner: Int
}

struct BatchExportSettings {
    let formatIndex: Int
    let quality: CGFloat
    let preserveMetadata: Bool
}

struct BatchImageJob {
    let sourceURL: URL
    let destinationURL: URL
    let resizeMode: BatchResizeMode
    let crop: BatchCropSettings
    let export: BatchExportSettings
}

struct BatchProgress {
    let completed: Int
    let total: Int
    let sourceURL: URL
}

struct BatchFailure {
    let sourceURL: URL
    let message: String
}

final class ImageForgeBatchProcessor {
    typealias ProgressHandler = (BatchProgress) -> Void
    typealias CompletionHandler = ([BatchFailure]) -> Void

    func process(_ jobs: [BatchImageJob],
                 progress: ProgressHandler? = nil,
                 completion: CompletionHandler? = nil) {
        guard FeatureAccess.shared.isEnabled(.batchProcessing) else {
            completion?([BatchFailure(sourceURL: URL(fileURLWithPath: ""),
                                      message: "Batch processing requires ImageForge Studio Pro.")])
            return
        }

        DispatchQueue.global(qos: .userInitiated).async {
            var failures: [BatchFailure] = []

            for (index, job) in jobs.enumerated() {
                autoreleasepool {
                    do {
                        try self.process(job)
                    } catch {
                        failures.append(BatchFailure(sourceURL: job.sourceURL,
                                                    message: error.localizedDescription))
                    }
                }

                DispatchQueue.main.async {
                    progress?(BatchProgress(completed: index + 1,
                                            total: jobs.count,
                                            sourceURL: job.sourceURL))
                }
            }

            DispatchQueue.main.async {
                completion?(failures)
            }
        }
    }

    private func process(_ job: BatchImageJob) throws {
        guard let rawImage = NSImage(contentsOf: job.sourceURL) else {
            throw BatchProcessingError.couldNotLoadImage
        }

        var image = ImageTools.BringImageToActualSize(rawImage, url: job.sourceURL as NSURL)

        if job.crop.enabled {
            image = ImageTools.CropImage(image,
                                         originX: job.crop.originX,
                                         originY: job.crop.originY,
                                         width: job.crop.width,
                                         height: job.crop.height,
                                         originCorner: job.crop.originCorner)
        }

        image = resize(image, mode: job.resizeMode)

        try FileManager.default.createDirectory(at: job.destinationURL.deletingLastPathComponent(),
                                                withIntermediateDirectories: true,
                                                attributes: nil)

        let saved = ImageTools.SaveImage(image,
                                         path: job.destinationURL.path,
                                         format: job.export.formatIndex,
                                         quality: job.export.quality)

        guard saved else {
            throw BatchProcessingError.couldNotSaveImage
        }

        if job.export.preserveMetadata {
            ImageTools.ChangeImageExif(originalImagePath: job.sourceURL.path,
                                       resizedImagePath: job.destinationURL.path)
        }
    }

    private func resize(_ image: NSImage, mode: BatchResizeMode) -> NSImage {
        switch mode {
        case .none:
            return image
        case .exact(let width, let height):
            return ImageTools.ResizeImage(image, width: width, height: height)
        case .fixedWidth(let width):
            let ratio = width / image.size.width
            return ImageTools.ResizeImage(image, width: width, height: image.size.height * ratio)
        case .fixedHeight(let height):
            let ratio = height / image.size.height
            return ImageTools.ResizeImage(image, width: image.size.width * ratio, height: height)
        case .fit(let width, let height):
            let ratio = min(width / image.size.width, height / image.size.height)
            return ImageTools.ResizeImage(image, width: image.size.width * ratio, height: image.size.height * ratio)
        case .percent(let width, let height):
            return ImageTools.ResizeImage(image,
                                          width: image.size.width * width / 100,
                                          height: image.size.height * height / 100)
        }
    }
}

enum BatchProcessingError: LocalizedError {
    case couldNotLoadImage
    case couldNotSaveImage

    var errorDescription: String? {
        switch self {
        case .couldNotLoadImage:
            return "The image could not be loaded."
        case .couldNotSaveImage:
            return "The processed image could not be saved."
        }
    }
}
