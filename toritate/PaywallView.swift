//
//  PaywallView.swift
//  toritate
//
//  Created by 島田侑汰 on 2026/01/08.
//

import SwiftUI
import StoreKit

/// ペイウォール画面
struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var storeManager = StoreManager.shared

    @State private var showingPurchaseSuccess = false
    @State private var showingError = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            ZStack {
                // 背景色
                ToritateTheme.background
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: ToritateTheme.spacing.xl) {
                        // ヘッダー
                        headerSection

                        // 機能比較
                        featureComparisonSection

                        // プラン選択
                        if storeManager.isLoading {
                            ProgressView()
                                .scaleEffect(1.5)
                                .padding(ToritateTheme.spacing.xl)
                        } else {
                            planSection
                        }

                        // サブスクリプション詳細情報
                        subscriptionDetailsSection

                        // 利用規約・プライバシーポリシーリンク
                        legalLinksSection

                        // リストアボタン
                        restoreButton
                    }
                    .padding(ToritateTheme.spacing.md)
                }
            }
            .navigationTitle("プレミアムプラン")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("閉じる") {
                        dismiss()
                    }
                    .foregroundColor(ToritateTheme.textSecondary)
                }
            }
            .overlay {
                if showingPurchaseSuccess {
                    BirdCelebrationView(
                        isShowing: $showingPurchaseSuccess,
                        message: "プレミアムプランに\nアップグレードしました！"
                    )
                }
            }
            .overlay {
                if showingError {
                    BirdAlertView(
                        isShowing: $showingError,
                        title: "エラー",
                        message: errorMessage,
                        primaryButtonTitle: "OK",
                        primaryButtonAction: {}
                    )
                }
            }
            .onAppear {
                print("📱 PaywallView appeared")
                Task {
                    if storeManager.products.isEmpty {
                        print("🔄 Products empty, reloading...")
                        await storeManager.loadProducts()
                    } else {
                        print("✅ Products already loaded: \(storeManager.products.count)")
                    }
                }
            }
        }
    }

    // MARK: - ヘッダーセクション

    private var headerSection: some View {
        VStack(spacing: ToritateTheme.spacing.md) {
            Image("BirdNormal")
                .resizable()
                .scaledToFit()
                .frame(width: 120, height: 120)

            Text("制限なく\n貸し借りを管理しませんか？")
                .font(ToritateTheme.fonts.title2)
                .fontWeight(.bold)
                .foregroundColor(ToritateTheme.textPrimary)
                .multilineTextAlignment(.center)

            Text("月額たった300円で、金額と件数の制限が解除されます")
                .font(ToritateTheme.fonts.body)
                .foregroundColor(ToritateTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, ToritateTheme.spacing.lg)
    }

    // MARK: - 機能比較セクション

    private var featureComparisonSection: some View {
        VStack(spacing: ToritateTheme.spacing.md) {
            // 無料版
            FeatureCard(
                title: "無料版",
                price: "¥0",
                features: [
                    "¥3,000までの貸し借り",
                    "2件までの登録",
                    "リマインド機能"
                ],
                isPremium: false
            )

            // プレミアム版
            FeatureCard(
                title: "プレミアム",
                price: storeManager.products.first?.displayPrice ?? "¥300",
                priceUnit: "/月",
                features: [
                    "無制限の金額登録",
                    "無制限の件数登録",
                    "すべての機能が使い放題"
                ],
                isPremium: true,
                badge: "おすすめ"
            )
        }
    }

    // MARK: - プランセクション

    private var planSection: some View {
        VStack(spacing: ToritateTheme.spacing.md) {
            if let product = storeManager.products.first {
                Button {
                    Task {
                        await purchaseProduct(product)
                    }
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("プレミアムプランを始める")
                                .font(ToritateTheme.fonts.headline)
                                .fontWeight(.bold)

                            Text("いつでもキャンセル可能")
                                .font(ToritateTheme.fonts.caption)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 0) {
                            Text(product.displayPrice)
                                .font(ToritateTheme.fonts.title2)
                                .fontWeight(.bold)
                            Text("/月")
                                .font(ToritateTheme.fonts.caption)
                        }
                    }
                    .foregroundColor(.white)
                    .padding(ToritateTheme.spacing.md)
                    .background(
                        LinearGradient(
                            colors: [ToritateTheme.primary, ToritateTheme.accent],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(ToritateTheme.radius.lg)
                    .shadow(
                        color: ToritateTheme.shadows.medium.color,
                        radius: ToritateTheme.shadows.medium.radius,
                        x: 0,
                        y: ToritateTheme.shadows.medium.y
                    )
                }
                .disabled(storeManager.isLoading)
                .opacity(storeManager.isLoading ? 0.6 : 1.0)
            } else {
                VStack(spacing: ToritateTheme.spacing.md) {
                    if storeManager.isLoading {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text("商品情報を読み込んでいます...")
                            .font(ToritateTheme.fonts.body)
                            .foregroundColor(ToritateTheme.textSecondary)
                    } else {
                        Text("商品が見つかりませんでした")
                            .font(ToritateTheme.fonts.body)
                            .foregroundColor(ToritateTheme.textSecondary)

                        Button {
                            Task {
                                await storeManager.loadProducts()
                            }
                        } label: {
                            Text("再読み込み")
                        }
                        .buttonStyle(ToritateSecondaryButtonStyle())
                    }
                }
                .padding(.vertical, ToritateTheme.spacing.xl)
            }
        }
    }

    // MARK: - リストアボタン

    private var restoreButton: some View {
        Button {
            Task {
                await restorePurchases()
            }
        } label: {
            Text("購入履歴を復元")
                .font(ToritateTheme.fonts.callout)
                .foregroundColor(ToritateTheme.textSecondary)
        }
        .disabled(storeManager.isLoading)
    }

    // MARK: - 利用規約・プライバシーポリシーリンク

    private var legalLinksSection: some View {
        HStack(spacing: ToritateTheme.spacing.sm) {
            // TODO: リリース前に実際の利用規約URLに変更してください
            Link("利用規約", destination: URL(string: "https://www.notion.so/2eb040e4079680e59198d97f275a78dc?source=copy_link")!)
                .font(ToritateTheme.fonts.footnote)
                .foregroundColor(ToritateTheme.primary)

            Text("・")
                .font(ToritateTheme.fonts.footnote)
                .foregroundColor(ToritateTheme.textSecondary)

            // TODO: リリース前に実際のプライバシーポリシーURLに変更してください
            Link("プライバシーポリシー", destination: URL(string: "https://www.notion.so/2e8040e4079680ce9c12db2fe2ca4de0?source=copy_link")!)
                .font(ToritateTheme.fonts.footnote)
                .foregroundColor(ToritateTheme.primary)
        }
        .padding(.vertical, ToritateTheme.spacing.sm)
    }

    // MARK: - サブスクリプション詳細情報

    private var subscriptionDetailsSection: some View {
        VStack(spacing: ToritateTheme.spacing.xs) {
            Text("自動更新サブスクリプション")
                .font(ToritateTheme.fonts.caption)
                .foregroundColor(ToritateTheme.textSecondary)

            Text("購入確定後、Apple IDアカウントに課金されます。サブスクリプションは、現在の期間が終了する24時間前までにキャンセルしない限り、自動的に更新されます。")
                .font(ToritateTheme.fonts.caption)
                .foregroundColor(ToritateTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, ToritateTheme.spacing.md)
        }
    }

    // MARK: - アクション

    private func purchaseProduct(_ product: Product) async {
        print("🎫 PaywallView: Starting purchase for \(product.displayName)")

        do {
            let transaction = try await storeManager.purchase(product)
            if transaction != nil {
                print("🎉 PaywallView: Purchase successful!")
                showingPurchaseSuccess = true
                // 1.5秒後に自動で閉じる
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                    dismiss()
                }
            } else {
                print("⚠️ PaywallView: Purchase was cancelled")
            }
        } catch {
            print("❌ PaywallView: Purchase error - \(error)")
            errorMessage = "購入に失敗しました: \(error.localizedDescription)"
            showingError = true
        }
    }

    private func restorePurchases() async {
        await storeManager.restorePurchases()
        if let error = storeManager.errorMessage {
            errorMessage = error
            showingError = true
        } else if storeManager.isPremiumActive {
            showingPurchaseSuccess = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                dismiss()
            }
        }
    }
}

// MARK: - 機能カード

struct FeatureCard: View {
    let title: String
    let price: String
    var priceUnit: String = ""
    let features: [String]
    let isPremium: Bool
    var badge: String?

    var body: some View {
        VStack(alignment: .leading, spacing: ToritateTheme.spacing.md) {
            // ヘッダー
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(ToritateTheme.fonts.headline)
                        .fontWeight(.bold)
                        .foregroundColor(ToritateTheme.textPrimary)

                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text(price)
                            .font(ToritateTheme.fonts.title2)
                            .fontWeight(.bold)
                            .foregroundColor(isPremium ? ToritateTheme.primary : ToritateTheme.textSecondary)

                        if !priceUnit.isEmpty {
                            Text(priceUnit)
                                .font(ToritateTheme.fonts.footnote)
                                .foregroundColor(ToritateTheme.textSecondary)
                        }
                    }
                }

                Spacer()

                if let badge = badge {
                    Text(badge)
                        .font(ToritateTheme.fonts.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, ToritateTheme.spacing.sm)
                        .padding(.vertical, ToritateTheme.spacing.xs)
                        .background(ToritateTheme.accent)
                        .cornerRadius(ToritateTheme.radius.sm)
                }
            }

            Divider()

            // 機能リスト
            VStack(alignment: .leading, spacing: ToritateTheme.spacing.sm) {
                ForEach(features, id: \.self) { feature in
                    HStack(spacing: ToritateTheme.spacing.sm) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(isPremium ? ToritateTheme.success : ToritateTheme.textSecondary)
                            .font(.system(size: 16))

                        Text(feature)
                            .font(ToritateTheme.fonts.callout)
                            .foregroundColor(ToritateTheme.textPrimary)
                    }
                }
            }
        }
        .padding(ToritateTheme.spacing.md)
        .background(ToritateTheme.cardBackground)
        .cornerRadius(ToritateTheme.radius.lg)
        .overlay(
            RoundedRectangle(cornerRadius: ToritateTheme.radius.lg)
                .stroke(
                    isPremium ? ToritateTheme.primary : Color.clear,
                    lineWidth: isPremium ? 2 : 0
                )
        )
        .shadow(
            color: ToritateTheme.shadows.medium.color,
            radius: ToritateTheme.shadows.medium.radius,
            x: 0,
            y: ToritateTheme.shadows.medium.y
        )
    }
}

#Preview {
    PaywallView()
}
