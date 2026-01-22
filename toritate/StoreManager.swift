//
//  StoreManager.swift
//  toritate
//
//  Created by 島田侑汰 on 2026/01/08.
//

import Foundation
import StoreKit
import Combine

/// 課金プラン
enum PremiumPlan: String, CaseIterable {
    case monthly = "com.toritate.premium.monthly"

    var displayName: String {
        switch self {
        case .monthly:
            return "プレミアムプラン（月額）"
        }
    }

    var description: String {
        switch self {
        case .monthly:
            return "無制限の金額登録と無制限の件数登録"
        }
    }
}

/// StoreKit 2を使った課金管理マネージャー
@MainActor
class StoreManager: ObservableObject {
    /// シングルトンインスタンス
    static let shared = StoreManager()

    /// 購入可能な商品
    @Published private(set) var products: [Product] = []

    /// 購入済みの商品ID
    @Published private(set) var purchasedProductIDs: Set<String> = []

    /// プレミアムプランが有効かどうか
    @Published private(set) var isPremiumActive: Bool = false

    /// ローディング中かどうか
    @Published var isLoading: Bool = false

    /// エラーメッセージ
    @Published var errorMessage: String?

    /// 購入処理のタスク
    private var updateListenerTask: Task<Void, Error>?

    private init() {
        // トランザクション更新の監視を開始
        updateListenerTask = listenForTransactions()

        // 初期化時に商品を読み込み
        Task {
            await loadProducts()
            await updatePurchasedProducts()
        }
    }

    deinit {
        updateListenerTask?.cancel()
    }

    // MARK: - 商品読み込み

    /// 商品情報を読み込む
    func loadProducts() async {
        isLoading = true
        errorMessage = nil

        do {
            let productIDs = PremiumPlan.allCases.map { $0.rawValue }
            print("🛒 Loading products with IDs: \(productIDs)")

            let loadedProducts = try await Product.products(for: productIDs)

            print("✅ Loaded \(loadedProducts.count) products")
            for product in loadedProducts {
                print("   - \(product.id): \(product.displayName) (\(product.displayPrice))")
            }

            // 価格順にソート
            products = loadedProducts.sorted { $0.price < $1.price }
        } catch {
            errorMessage = "商品情報の読み込みに失敗しました: \(error.localizedDescription)"
            print("❌ Failed to load products: \(error)")
        }

        isLoading = false
    }

    // MARK: - 購入処理

    /// 商品を購入する
    func purchase(_ product: Product) async throws -> Transaction? {
        isLoading = true
        errorMessage = nil

        print("💳 Starting purchase for: \(product.id)")

        do {
            let result = try await product.purchase()

            switch result {
            case .success(let verification):
                print("✅ Purchase successful, verifying...")
                // トランザクションの検証
                let transaction = try checkVerified(verification)

                print("✅ Transaction verified: \(transaction.id)")

                // 購入完了
                await updatePurchasedProducts()
                await transaction.finish()

                print("✅ Purchase complete!")
                isLoading = false
                return transaction

            case .userCancelled:
                print("⚠️ User cancelled purchase")
                isLoading = false
                return nil

            case .pending:
                print("⏳ Purchase pending")
                isLoading = false
                errorMessage = "購入処理が保留中です"
                return nil

            @unknown default:
                print("❌ Unknown purchase result")
                isLoading = false
                errorMessage = "不明なエラーが発生しました"
                return nil
            }
        } catch {
            print("❌ Purchase failed: \(error)")
            isLoading = false
            errorMessage = "購入に失敗しました: \(error.localizedDescription)"
            throw error
        }
    }

    // MARK: - リストア処理

    /// 購入履歴をリストアする
    func restorePurchases() async {
        isLoading = true
        errorMessage = nil

        do {
            try await AppStore.sync()
            await updatePurchasedProducts()
        } catch {
            errorMessage = "リストアに失敗しました: \(error.localizedDescription)"
            print("Failed to restore purchases: \(error)")
        }

        isLoading = false
    }

    // MARK: - 購入済み商品の更新

    /// 購入済み商品を更新
    func updatePurchasedProducts() async {
        var purchasedIDs: Set<String> = []

        print("🔄 Updating purchased products...")

        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)
                purchasedIDs.insert(transaction.productID)
                print("   ✅ Found active subscription: \(transaction.productID)")
            } catch {
                print("   ❌ Transaction verification failed: \(error)")
            }
        }

        purchasedProductIDs = purchasedIDs
        isPremiumActive = purchasedIDs.contains(PremiumPlan.monthly.rawValue)

        print("🎯 Premium status: \(isPremiumActive ? "Active" : "Inactive")")
        print("   Active products: \(purchasedIDs)")
    }

    // MARK: - トランザクション監視

    /// トランザクション更新を監視
    private func listenForTransactions() -> Task<Void, Error> {
        return Task.detached {
            for await result in Transaction.updates {
                do {
                    let transaction = try self.checkVerified(result)
                    await self.updatePurchasedProducts()
                    await transaction.finish()
                } catch {
                    print("Transaction verification failed: \(error)")
                }
            }
        }
    }

    // MARK: - 検証

    /// トランザクションを検証
    nonisolated private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }

    // MARK: - ヘルパー

    /// 特定のプランが購入済みかチェック
    func isPurchased(_ plan: PremiumPlan) -> Bool {
        return purchasedProductIDs.contains(plan.rawValue)
    }

    /// 商品をプランから取得
    func product(for plan: PremiumPlan) -> Product? {
        return products.first { $0.id == plan.rawValue }
    }
}

// MARK: - エラー

enum StoreError: Error {
    case failedVerification
}
