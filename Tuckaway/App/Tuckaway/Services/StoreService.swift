import StoreKit
import TuckawayCore

/// StoreKit 2 purchases. Entitlements come only from transactions StoreKit has verified
/// (JWS signature checked on device) and that have not been revoked or refunded.
/// Consumables (coin jars) are granted exactly once per transaction id.
@MainActor
@Observable
final class StoreService {
    private(set) var products: [Product] = []
    private(set) var entitlements = EntitlementSet()
    private(set) var loadError: String?
    private(set) var purchaseInFlight: String?
    private var updatesTask: Task<Void, Never>?

    /// Called with (productID, transactionID) when a consumable is verified; returns true if granted.
    var grantConsumable: ((String, UInt64) -> Bool)?
    var onEntitlementsChanged: ((EntitlementSet) -> Void)?

    init(cached: EntitlementSet) {
        entitlements = cached
    }

    func start() {
        updatesTask?.cancel()
        updatesTask = Task { [weak self] in
            for await update in Transaction.updates {
                await self?.handle(update)
            }
        }
        Task {
            await loadProducts()
            await refreshEntitlements()
            for await unfinished in Transaction.unfinished { await handle(unfinished) }
        }
    }

    func loadProducts() async {
        do {
            let loaded = try await Product.products(for: ProductID.all)
            products = loaded.sorted { $0.price < $1.price }
            loadError = nil
        } catch {
            loadError = error.localizedDescription
        }
    }

    func product(_ id: String) -> Product? { products.first { $0.id == id } }

    enum PurchaseOutcome: Equatable { case purchased, pending, cancelled, failed(String) }

    func purchase(_ id: String) async -> PurchaseOutcome {
        guard let product = product(id) else { return .failed(String(localized: "The store isn't available right now.")) }
        purchaseInFlight = id
        defer { purchaseInFlight = nil }
        do {
            switch try await product.purchase() {
            case .success(let verification):
                await handle(verification)
                if case .verified = verification { return .purchased }
                return .failed(String(localized: "The purchase couldn't be verified."))
            case .pending: return .pending
            case .userCancelled: return .cancelled
            @unknown default: return .cancelled
            }
        } catch {
            return .failed(error.localizedDescription)
        }
    }

    /// Restore Purchases: re-syncs with the App Store (may ask the player to sign in).
    func restore() async -> Bool {
        do {
            try await AppStore.sync()
            await refreshEntitlements()
            return true
        } catch {
            return false
        }
    }

    func refreshEntitlements() async {
        var owned: [String] = []
        for await result in Transaction.currentEntitlements {
            if case .verified(let t) = result, t.revocationDate == nil, ProductID.nonConsumables.contains(t.productID) {
                owned.append(t.productID)
            }
        }
        let new = EntitlementSet(verifiedProductIDs: owned)
        if new != entitlements {
            entitlements = new
            onEntitlementsChanged?(new)
        }
    }

    private func handle(_ result: VerificationResult<Transaction>) async {
        guard case .verified(let transaction) = result else { return } // unverified: never grant
        if ProductID.consumables.contains(transaction.productID) {
            if transaction.revocationDate == nil {
                _ = grantConsumable?(transaction.productID, transaction.id)
            }
        } else {
            await refreshEntitlements()
        }
        await transaction.finish()
    }
}
