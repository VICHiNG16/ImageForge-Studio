//
//  SubscriptionStore.swift
//  ImageForge Studio
//

import Foundation
import StoreKit

@available(macOS 12.0, *)
final class SubscriptionStore {
    static let shared = SubscriptionStore()

    private(set) var products: [Product] = []
    private var updatesTask: Task<Void, Never>?

    private init() {}

    deinit {
        updatesTask?.cancel()
    }

    func start() async {
        await loadProducts()
        await refreshEntitlements()
        listenForTransactions()
    }

    func loadProducts() async {
        do {
            products = try await Product.products(for: ImageForgeProducts.allProProductIDs)
                .sorted { $0.displayPrice < $1.displayPrice }
        } catch {
            products = []
        }
    }

    @discardableResult
    func purchase(_ product: Product) async -> Bool {
        do {
            let result = try await product.purchase()

            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await transaction.finish()
                await refreshEntitlements()
                return FeatureAccess.shared.hasProEntitlement
            case .pending, .userCancelled:
                return false
            @unknown default:
                return false
            }
        } catch {
            return false
        }
    }

    func restorePurchases() async {
        do {
            try await AppStore.sync()
        } catch {
            return
        }

        await refreshEntitlements()
    }

    func refreshEntitlements() async {
        var hasActivePro = false

        for await result in Transaction.currentEntitlements {
            guard let transaction = try? checkVerified(result) else {
                continue
            }

            if ImageForgeProducts.allProProductIDs.contains(transaction.productID) {
                hasActivePro = true
                break
            }
        }

        let resolvedProEntitlement = hasActivePro
        
        await MainActor.run {
            FeatureAccess.shared.hasProEntitlement = resolvedProEntitlement
        }
    }

    private func listenForTransactions() {
        if updatesTask != nil {
            return
        }

        updatesTask = Task.detached(priority: .background) {
            for await result in Transaction.updates {
                guard let transaction = try? self.checkVerified(result) else {
                    continue
                }

                if ImageForgeProducts.allProProductIDs.contains(transaction.productID) {
                    await MainActor.run {
                        FeatureAccess.shared.hasProEntitlement = true
                    }
                }

                await transaction.finish()
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreKitVerificationError.failed
        case .verified(let safe):
            return safe
        }
    }
}

enum StoreKitVerificationError: Error {
    case failed
}
