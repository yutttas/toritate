//
//  EditLoanView.swift
//  toritate
//
//  Created by 島田侑汰 on 2026/01/13.
//

import SwiftUI
import SwiftData

/// 貸し借り編集画面
struct EditLoanView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var storeManager = StoreManager.shared

    let loan: Loan

    // MARK: - 入力フィールド

    @State private var borrowerName = ""
    @State private var borrowerEmail = ""
    @State private var amountText = ""
    @State private var hasDueDate = true
    @State private var dueDate = Date()
    @State private var note = ""

    // MARK: - アラート・バリデーション

    @State private var showingPaywall = false
    @State private var showingValidationAlert = false
    @State private var showingDeleteAlert = false
    @State private var validationMessage = ""

    // 無料版の制限
    private let freeAmountLimit = 3000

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

                        // 削除ボタン
                        deleteButton
                    }
                    .padding(ToritateTheme.spacing.md)
                }
            }
            .navigationTitle("貸し借りを編集")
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
            .overlay {
                BirdAlertView(
                    isShowing: $showingDeleteAlert,
                    title: "削除確認",
                    message: "\(loan.borrowerName)さんの貸し借りを削除しますか？",
                    primaryButtonTitle: "削除",
                    primaryButtonAction: {
                        deleteLoan()
                    },
                    secondaryButtonTitle: "キャンセル",
                    secondaryButtonAction: {}
                )
            }
            .onAppear {
                // 初期値を設定
                borrowerName = loan.borrowerName
                borrowerEmail = loan.borrowerEmail
                amountText = String(loan.amount)
                if let dueDate = loan.dueDate {
                    hasDueDate = true
                    self.dueDate = dueDate
                } else {
                    hasDueDate = false
                    self.dueDate = Date().addingTimeInterval(7 * 24 * 60 * 60)
                }
                note = loan.note ?? ""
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

            Text("貸し借りの詳細を編集")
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

    // MARK: - 削除ボタン

    private var deleteButton: some View {
        Button {
            showingDeleteAlert = true
        } label: {
            HStack {
                Image(systemName: "trash.fill")
                Text("削除する")
            }
            .font(ToritateTheme.fonts.callout)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, ToritateTheme.spacing.md)
            .background(ToritateTheme.danger)
            .cornerRadius(ToritateTheme.radius.md)
        }
        .padding(.top, ToritateTheme.spacing.lg)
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

        // Loanオブジェクトを更新
        loan.borrowerName = borrowerName.trimmingCharacters(in: .whitespacesAndNewlines)
        loan.borrowerEmail = borrowerEmail.trimmingCharacters(in: .whitespacesAndNewlines)
        loan.amount = amount
        loan.dueDate = hasDueDate ? dueDate : nil
        loan.note = note.isEmpty ? nil : note

        dismiss()
    }

    // MARK: - 削除処理

    private func deleteLoan() {
        modelContext.delete(loan)
        dismiss()
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Loan.self, configurations: config)

    let loan = Loan(
        borrowerName: "山田太郎",
        borrowerEmail: "taro@example.com",
        amount: 5000,
        dueDate: Date().addingTimeInterval(7 * 24 * 60 * 60)
    )
    container.mainContext.insert(loan)

    return EditLoanView(loan: loan)
        .modelContainer(container)
}
