//
//  SettingsView.swift
//  toritate
//
//  Created by 島田侑汰 on 2026/01/08.
//

import SwiftUI
import StoreKit

/// 設定画面
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var storeManager = StoreManager.shared
    @StateObject private var settingsManager = SettingsManager.shared

    @State private var showingPaywall = false
    @State private var showingManageSubscriptions = false

    var body: some View {
        NavigationStack {
            ZStack {
                ToritateTheme.background
                    .ignoresSafeArea()

                List {
                    // プレミアムセクション
                    Section {
                        if storeManager.isPremiumActive {
                            // プレミアムユーザー - ステータス表示
                            HStack(spacing: ToritateTheme.spacing.md) {
                                Image("BirdNormal")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 50, height: 50)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("プレミアムプラン")
                                        .font(ToritateTheme.fonts.headline)
                                        .foregroundColor(ToritateTheme.textPrimary)

                                    Text("月額300円 - ご利用中")
                                        .font(ToritateTheme.fonts.caption)
                                        .foregroundColor(ToritateTheme.textSecondary)
                                }

                                Spacer()

                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(ToritateTheme.success)
                                    .font(.system(size: 24))
                            }
                            .padding(.vertical, ToritateTheme.spacing.xs)

                            // プラン管理ボタン
                            Button {
                                showingManageSubscriptions = true
                            } label: {
                                HStack {
                                    Image(systemName: "gearshape.fill")
                                        .foregroundColor(ToritateTheme.primary)
                                        .font(.system(size: 16))

                                    Text("プランを管理")
                                        .font(ToritateTheme.fonts.callout)
                                        .foregroundColor(ToritateTheme.textPrimary)

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .foregroundColor(ToritateTheme.textSecondary)
                                        .font(.system(size: 14))
                                }
                                .padding(.vertical, ToritateTheme.spacing.xs)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        } else {
                            // 無料ユーザー
                            Button {
                                showingPaywall = true
                            } label: {
                                HStack(spacing: ToritateTheme.spacing.md) {
                                    Image("BirdNormal")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 50, height: 50)

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("プレミアムプランにアップグレード")
                                            .font(ToritateTheme.fonts.headline)
                                            .foregroundColor(ToritateTheme.textPrimary)

                                        Text("月額300円で無制限に管理")
                                            .font(ToritateTheme.fonts.caption)
                                            .foregroundColor(ToritateTheme.textSecondary)
                                    }

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .foregroundColor(ToritateTheme.textSecondary)
                                        .font(.system(size: 14))
                                }
                                .padding(.vertical, ToritateTheme.spacing.xs)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    } header: {
                        Text("プラン")
                    }

                    // メール設定セクション
                    Section {
                        VStack(alignment: .leading, spacing: ToritateTheme.spacing.sm) {
                            Text("発信用メールアドレス")
                                .font(ToritateTheme.fonts.callout)
                                .foregroundColor(ToritateTheme.textSecondary)

                            TextField("your-email@example.com", text: $settingsManager.senderEmail)
                                .textFieldStyle(.plain)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                                .padding(ToritateTheme.spacing.sm)
                                .background(ToritateTheme.background)
                                .cornerRadius(ToritateTheme.radius.sm)
                        }
                        .padding(.vertical, ToritateTheme.spacing.xs)

                        HStack {
                            Image(systemName: "info.circle")
                                .foregroundColor(ToritateTheme.primary)
                                .font(.system(size: 14))
                            Text("トリタテメールの送信元として表示されます")
                                .font(ToritateTheme.fonts.caption)
                                .foregroundColor(ToritateTheme.textSecondary)
                        }
                    } header: {
                        Text("メール設定")
                    }

                    // あなたの情報セクション
                    Section {
                        VStack(alignment: .leading, spacing: ToritateTheme.spacing.sm) {
                            Text("あなたの名前")
                                .font(ToritateTheme.fonts.callout)
                                .foregroundColor(ToritateTheme.textSecondary)

                            TextField("山田太郎", text: $settingsManager.userName)
                                .textFieldStyle(.plain)
                                .padding(ToritateTheme.spacing.sm)
                                .background(ToritateTheme.background)
                                .cornerRadius(ToritateTheme.radius.sm)
                        }
                        .padding(.vertical, ToritateTheme.spacing.xs)

                        HStack {
                            Image(systemName: "info.circle")
                                .foregroundColor(ToritateTheme.primary)
                                .font(.system(size: 14))
                            Text("トリタテメールの差出人名として使用されます")
                                .font(ToritateTheme.fonts.caption)
                                .foregroundColor(ToritateTheme.textSecondary)
                        }
                    } header: {
                        Text("あなたの情報")
                    }

                    // 返済用口座セクション
                    Section {
                        VStack(alignment: .leading, spacing: ToritateTheme.spacing.sm) {
                            Text("銀行名")
                                .font(ToritateTheme.fonts.callout)
                                .foregroundColor(ToritateTheme.textSecondary)

                            TextField("例：三菱UFJ銀行", text: $settingsManager.bankName)
                                .textFieldStyle(.plain)
                                .padding(ToritateTheme.spacing.sm)
                                .background(ToritateTheme.background)
                                .cornerRadius(ToritateTheme.radius.sm)
                        }
                        .padding(.vertical, ToritateTheme.spacing.xs)

                        VStack(alignment: .leading, spacing: ToritateTheme.spacing.sm) {
                            Text("支店番号")
                                .font(ToritateTheme.fonts.callout)
                                .foregroundColor(ToritateTheme.textSecondary)

                            TextField("例：001", text: $settingsManager.branchNumber)
                                .textFieldStyle(.plain)
                                .keyboardType(.numberPad)
                                .padding(ToritateTheme.spacing.sm)
                                .background(ToritateTheme.background)
                                .cornerRadius(ToritateTheme.radius.sm)
                        }
                        .padding(.vertical, ToritateTheme.spacing.xs)

                        VStack(alignment: .leading, spacing: ToritateTheme.spacing.sm) {
                            Text("口座番号")
                                .font(ToritateTheme.fonts.callout)
                                .foregroundColor(ToritateTheme.textSecondary)

                            TextField("例：1234567", text: $settingsManager.accountNumber)
                                .textFieldStyle(.plain)
                                .keyboardType(.numberPad)
                                .padding(ToritateTheme.spacing.sm)
                                .background(ToritateTheme.background)
                                .cornerRadius(ToritateTheme.radius.sm)
                        }
                        .padding(.vertical, ToritateTheme.spacing.xs)

                        VStack(alignment: .leading, spacing: ToritateTheme.spacing.sm) {
                            Text("口座名義")
                                .font(ToritateTheme.fonts.callout)
                                .foregroundColor(ToritateTheme.textSecondary)

                            TextField("例：ヤマダタロウ", text: $settingsManager.accountHolder)
                                .textFieldStyle(.plain)
                                .padding(ToritateTheme.spacing.sm)
                                .background(ToritateTheme.background)
                                .cornerRadius(ToritateTheme.radius.sm)
                        }
                        .padding(.vertical, ToritateTheme.spacing.xs)

                        HStack {
                            Image(systemName: "info.circle")
                                .foregroundColor(ToritateTheme.primary)
                                .font(.system(size: 14))
                            Text("設定するとトリタテメールに返済先として記載されます")
                                .font(ToritateTheme.fonts.caption)
                                .foregroundColor(ToritateTheme.textSecondary)
                        }
                    } header: {
                        Text("返済用口座")
                    }

                    // PayPayセクション
                    Section {
                        VStack(alignment: .leading, spacing: ToritateTheme.spacing.sm) {
                            Text("PayPay電話番号")
                                .font(ToritateTheme.fonts.callout)
                                .foregroundColor(ToritateTheme.textSecondary)

                            TextField("例：090-1234-5678", text: $settingsManager.paypayPhoneNumber)
                                .textFieldStyle(.plain)
                                .keyboardType(.phonePad)
                                .padding(ToritateTheme.spacing.sm)
                                .background(ToritateTheme.background)
                                .cornerRadius(ToritateTheme.radius.sm)
                        }
                        .padding(.vertical, ToritateTheme.spacing.xs)

                        HStack {
                            Image(systemName: "info.circle")
                                .foregroundColor(ToritateTheme.primary)
                                .font(.system(size: 14))
                            Text("設定するとトリタテメールに返済先として記載されます")
                                .font(ToritateTheme.fonts.caption)
                                .foregroundColor(ToritateTheme.textSecondary)
                        }
                    } header: {
                        Text("PayPay")
                    }

                    // アプリ情報セクション
                    Section {
                        HStack {
                            Text("バージョン")
                                .foregroundColor(ToritateTheme.textPrimary)
                            Spacer()
                            Text("1.0.1")
                                .foregroundColor(ToritateTheme.textSecondary)
                        }

                        // TODO: リリース前に実際のプライバシーポリシーURLに変更してください
                        Link(destination: URL(string: "https://www.notion.so/2e8040e4079680ce9c12db2fe2ca4de0?source=copy_link")!) {
                            HStack {
                                Text("プライバシーポリシー")
                                    .foregroundColor(ToritateTheme.textPrimary)
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .foregroundColor(ToritateTheme.textSecondary)
                                    .font(.system(size: 12))
                            }
                        }

                        // TODO: リリース前に実際の利用規約URLに変更してください（オプション）
                        Link(destination: URL(string: "https://www.notion.so/2eb040e4079680e59198d97f275a78dc?source=copy_link")!) {
                            HStack {
                                Text("利用規約")
                                    .foregroundColor(ToritateTheme.textPrimary)
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .foregroundColor(ToritateTheme.textSecondary)
                                    .font(.system(size: 12))
                            }
                        }
                    } header: {
                        Text("アプリ情報")
                    }

                    // 購入履歴復元
                    if !storeManager.isPremiumActive {
                        Section {
                            Button {
                                Task {
                                    await storeManager.restorePurchases()
                                }
                            } label: {
                                HStack {
                                    Spacer()
                                    if storeManager.isLoading {
                                        ProgressView()
                                    } else {
                                        Text("購入履歴を復元")
                                            .foregroundColor(ToritateTheme.primary)
                                    }
                                    Spacer()
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .disabled(storeManager.isLoading)
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完了") {
                        dismiss()
                    }
                    .foregroundColor(ToritateTheme.primary)
                }
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
            .manageSubscriptionsSheet(isPresented: $showingManageSubscriptions)
        }
    }
}

#Preview {
    SettingsView()
}
