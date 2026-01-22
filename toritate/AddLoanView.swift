//
//  AddLoanView.swift
//  toritate
//
//  Created by 島田侑汰 on 2026/01/08.
//

import SwiftUI
import SwiftData

/// 新規貸し借り登録画面
struct AddLoanView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var storeManager = StoreManager.shared
    @Query private var allLoans: [Loan]

    // MARK: - 入力フィールド

    @State private var borrowerName = ""
    @State private var borrowerEmail = ""
    @State private var amountText = ""
    @State private var hasDueDate = true // 期日を設定するかどうか
    @State private var dueDate = Date().addingTimeInterval(7 * 24 * 60 * 60) // デフォルトは1週間後
    @State private var note = ""

    // MARK: - アラート・バリデーション

    @State private var showingPaywall = false
    @State private var showingValidationAlert = false
    @State private var validationMessage = ""

    // 無料版の制限
    private let freeAmountLimit = 3000
    private let freeCountLimit = 2

    var body: some View {
        NavigationStack {
            ZStack {
                ToritateTheme.background
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: ToritateTheme.spacing.lg) {
                        // ヘッダー
                        headerSection

                        // 入力フォーム
                        formSection

                        // 保存ボタン
                        saveButton
                    }
                    .padding(ToritateTheme.spacing.md)
                }
            }
            .navigationTitle("新しい貸し借り")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                    .foregroundColor(ToritateTheme.textSecondary)
                }
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
            .overlay {
                BirdAlertView(
                    isShowing: $showingValidationAlert,
                    title: "入力エラー",
                    message: validationMessage,
                    primaryButtonTitle: "OK",
                    primaryButtonAction: {}
                )
            }
        }
    }

    // MARK: - ヘッダーセクション

    private var headerSection: some View {
        VStack(spacing: ToritateTheme.spacing.sm) {
            Image("BirdNormal")
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)

            Text("誰に、いくら貸しましたか?")
                .font(ToritateTheme.fonts.title3)
                .foregroundColor(ToritateTheme.textPrimary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, ToritateTheme.spacing.md)
    }

    // MARK: - フォームセクション

    private var formSection: some View {
        VStack(spacing: ToritateTheme.spacing.md) {
            // 借主の名前
            FormField(
                label: "借主の名前",
                icon: "person.fill",
                placeholder: "山田太郎"
            ) {
                TextField("", text: $borrowerName)
                    .textFieldStyle(.plain)
            }

            // 借主のメールアドレス
            FormField(
                label: "メールアドレス",
                icon: "envelope.fill",
                placeholder: "taro@example.com"
            ) {
                TextField("", text: $borrowerEmail)
                    .textFieldStyle(.plain)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
            }

            // 金額
            FormField(
                label: "金額",
                icon: "yensign.circle.fill",
                placeholder: "3000"
            ) {
                TextField("", text: $amountText)
                    .textFieldStyle(.plain)
                    .keyboardType(.numberPad)
                    .onChange(of: amountText) { _, newValue in
                        checkAmountLimit(newValue)
                    }
            }

            // 返済期日
            VStack(alignment: .leading, spacing: ToritateTheme.spacing.sm) {
                HStack(spacing: ToritateTheme.spacing.xs) {
                    Image(systemName: "calendar")
                        .foregroundColor(ToritateTheme.primary)
                        .font(.system(size: 14))

                    Text("返済期日")
                        .font(ToritateTheme.fonts.callout)
                        .fontWeight(.semibold)
                        .foregroundColor(ToritateTheme.textPrimary)
                }

                Toggle("期日を設定する", isOn: $hasDueDate)
                    .padding(ToritateTheme.spacing.md)
                    .background(ToritateTheme.cardBackground)
                    .cornerRadius(ToritateTheme.radius.md)
                    .overlay(
                        RoundedRectangle(cornerRadius: ToritateTheme.radius.md)
                            .stroke(ToritateTheme.primary.opacity(0.3), lineWidth: 1)
                    )

                if hasDueDate {
                    DatePicker("", selection: $dueDate, displayedComponents: .date)
                        .labelsHidden()
                        .padding(ToritateTheme.spacing.md)
                        .background(ToritateTheme.cardBackground)
                        .cornerRadius(ToritateTheme.radius.md)
                        .overlay(
                            RoundedRectangle(cornerRadius: ToritateTheme.radius.md)
                                .stroke(ToritateTheme.primary.opacity(0.3), lineWidth: 1)
                        )
                }
            }

            // メモ（オプション）
            FormField(
                label: "メモ（オプション）",
                icon: "note.text",
                placeholder: "例：飲み会の立て替え"
            ) {
                TextField("", text: $note, axis: .vertical)
                    .textFieldStyle(.plain)
                    .lineLimit(3, reservesSpace: true)
            }
        }
    }

    // MARK: - 保存ボタン

    private var saveButton: some View {
        Button {
            saveLoan()
        } label: {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                Text("保存")
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(ToritatePrimaryButtonStyle())
        .padding(.top, ToritateTheme.spacing.md)
    }

    // MARK: - バリデーション

    private func checkAmountLimit(_ amountString: String) {
        // プレミアムユーザーは制限なし
        if storeManager.isPremiumActive {
            return
        }

        guard let amount = Int(amountString), amount > freeAmountLimit else {
            return
        }

        // 金額制限を超えた場合、ペイウォールを表示
        showingPaywall = true
    }

    private func validate() -> Bool {
        // 登録件数チェック（無料版のみ）
        if !storeManager.isPremiumActive && allLoans.count >= freeCountLimit {
            validationMessage = "無料版では\(freeCountLimit)件までしか登録できません。プレミアムプランにアップグレードすると無制限に登録できます。"
            showingValidationAlert = true
            showingPaywall = true
            return false
        }

        // 名前チェック
        if borrowerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            validationMessage = "借主の名前を入力してください"
            showingValidationAlert = true
            return false
        }

        // メールアドレスチェック
        let emailTrimmed = borrowerEmail.trimmingCharacters(in: .whitespacesAndNewlines)
        if emailTrimmed.isEmpty {
            validationMessage = "メールアドレスを入力してください"
            showingValidationAlert = true
            return false
        }

        // 簡易的なメール形式チェック
        let emailRegex = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        if !emailPredicate.evaluate(with: emailTrimmed) {
            validationMessage = "有効なメールアドレスを入力してください"
            showingValidationAlert = true
            return false
        }

        // 金額チェック
        guard let amount = Int(amountText), amount > 0 else {
            validationMessage = "有効な金額を入力してください"
            showingValidationAlert = true
            return false
        }

        // 金額制限チェック（無料版のみ）
        if !storeManager.isPremiumActive && amount > freeAmountLimit {
            validationMessage = "無料版では¥\(freeAmountLimit)までの金額のみ登録できます。プレミアムプランにアップグレードしてください。"
            showingValidationAlert = true
            showingPaywall = true
            return false
        }

        return true
    }

    // MARK: - 保存処理

    private func saveLoan() {
        guard validate() else {
            return
        }

        guard let amount = Int(amountText) else {
            return
        }

        let newLoan = Loan(
            borrowerName: borrowerName.trimmingCharacters(in: .whitespacesAndNewlines),
            borrowerEmail: borrowerEmail.trimmingCharacters(in: .whitespacesAndNewlines),
            amount: amount,
            dueDate: hasDueDate ? dueDate : nil,
            note: note.isEmpty ? nil : note
        )

        // SwiftDataに保存
        modelContext.insert(newLoan)

        dismiss()
    }
}

// MARK: - フォームフィールドコンポーネント

struct FormField<Content: View>: View {
    let label: String
    let icon: String
    var placeholder: String = ""
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: ToritateTheme.spacing.sm) {
            // ラベル
            HStack(spacing: ToritateTheme.spacing.xs) {
                Image(systemName: icon)
                    .foregroundColor(ToritateTheme.primary)
                    .font(.system(size: 14))

                Text(label)
                    .font(ToritateTheme.fonts.callout)
                    .fontWeight(.semibold)
                    .foregroundColor(ToritateTheme.textPrimary)
            }

            // 入力フィールド
            VStack {
                if !placeholder.isEmpty {
                    content()
                        .padding(ToritateTheme.spacing.md)
                        .background(ToritateTheme.cardBackground)
                        .cornerRadius(ToritateTheme.radius.md)
                        .overlay(
                            RoundedRectangle(cornerRadius: ToritateTheme.radius.md)
                                .stroke(ToritateTheme.primary.opacity(0.3), lineWidth: 1)
                        )
                } else {
                    content()
                        .padding(ToritateTheme.spacing.md)
                        .background(ToritateTheme.cardBackground)
                        .cornerRadius(ToritateTheme.radius.md)
                        .overlay(
                            RoundedRectangle(cornerRadius: ToritateTheme.radius.md)
                                .stroke(ToritateTheme.primary.opacity(0.3), lineWidth: 1)
                        )
                }
            }
        }
    }
}

#Preview {
    AddLoanView()
        .modelContainer(for: Loan.self, inMemory: true)
}
