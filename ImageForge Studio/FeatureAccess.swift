//
//  FeatureAccess.swift
//  ImageForge Studio
//

import Cocoa

enum ImageForgeFeature: String {
    case basicAdjustments
    case basicCrop
    case basicResize
    case standardExport
    case professionalExport
    case metadataPreservation
    case artisticEffects
    case blurEffects
    case transformTools
    case imageWatermark
    case batchProcessing
    case savedProfiles
}

struct ImageForgeProducts {
    static let monthlyPro = "com.dayonesoftware.imageforgestudio.pro.monthly"
    static let yearlyPro = "com.dayonesoftware.imageforgestudio.pro.yearly"
    static let allProProductIDs: Set<String> = [monthlyPro, yearlyPro]
}

extension Notification.Name {
    static let imageForgeEntitlementsDidChange = Notification.Name("ImageForgeEntitlementsDidChange")
}

final class FeatureAccess {
    static let shared = FeatureAccess()

    private let proEntitlementKey = "ImageForgeStudioHasProEntitlement"
    private let developmentUnlockKey = "ImageForgeStudioDevelopmentProUnlock"

    private init() {}

    var hasProEntitlement: Bool {
        get {
            return UserDefaults.standard.bool(forKey: proEntitlementKey) ||
                UserDefaults.standard.bool(forKey: developmentUnlockKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: proEntitlementKey)
            UserDefaults.standard.synchronize()
            NotificationCenter.default.post(name: .imageForgeEntitlementsDidChange, object: nil)
        }
    }

    func isEnabled(_ feature: ImageForgeFeature) -> Bool {
        if hasProEntitlement {
            return true
        }

        switch feature {
        case .basicAdjustments, .basicCrop, .basicResize, .standardExport:
            return true
        case .professionalExport,
             .metadataPreservation,
             .artisticEffects,
             .blurEffects,
             .transformTools,
             .imageWatermark,
             .batchProcessing,
             .savedProfiles:
            return false
        }
    }

    func displayName(for feature: ImageForgeFeature) -> String {
        switch feature {
        case .basicAdjustments:
            return "Basic adjustments"
        case .basicCrop:
            return "Basic crop"
        case .basicResize:
            return "Basic resize"
        case .standardExport:
            return "Standard export"
        case .professionalExport:
            return "Professional export"
        case .metadataPreservation:
            return "Metadata preservation"
        case .artisticEffects:
            return "Artistic effects"
        case .blurEffects:
            return "Precision blur"
        case .transformTools:
            return "Transform tools"
        case .imageWatermark:
            return "Logo watermark"
        case .batchProcessing:
            return "Batch processing"
        case .savedProfiles:
            return "Saved profiles"
        }
    }

    func enableDevelopmentProUnlock() {
        UserDefaults.standard.set(true, forKey: developmentUnlockKey)
        UserDefaults.standard.synchronize()
        NotificationCenter.default.post(name: .imageForgeEntitlementsDidChange, object: nil)
    }

    func disableDevelopmentProUnlock() {
        UserDefaults.standard.set(false, forKey: developmentUnlockKey)
        UserDefaults.standard.synchronize()
        NotificationCenter.default.post(name: .imageForgeEntitlementsDidChange, object: nil)
    }
}
