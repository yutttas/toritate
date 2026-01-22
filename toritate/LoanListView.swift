//
//  LoanListView.swift
//  toritate
//
//  Created by 島田侑汰 on 2026/01/08.
//

import SwiftUI
import SwiftData
import MessageUI

/// 貸し借り一覧画面（ダッシュボード）
struct LoanListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var allLoans: [Loan]

    @State private var showingAddLoan = false
    @State private var showingSettings = false
    @State private var showingCelebration = false
    @State private var celebrationMessage = ""
    @State private var selectedLoan: Loan?

    // ソート済みのローン一覧
    private var sortedLoans: [Loan] {
        allLoans.sorted { loan1, loan2 in
            // 完了状態で並び替え（未完了が先）
            if loan1.isCompleted != loan2.isCompleted {
                return !loan1.isCompleted
            }

            // 未完了の場合：期日超過日数が多い順（期日がない場合は最後）
            if !loan1.isCompleted {
                // 両方とも期日超過している場合
                if loan1.isOverdue && loan2.isOverdue {
                    return loan1.daysUntilDue < loan2.daysUntilDue // 負の数が大きい順（超過日数が多い順）
                }
                // loan1のみ期日超過
                if loan1.isOverdue {
                    return true
                }
                // loan2のみ期日超過
                if loan2.isOverdue {
                    return false
                }
                // 両方とも期日未超過の場合：期日が近い順
                if let date1 = loan1.dueDate, let date2 = loan2.dueDate {
                    return date1 < date2
                }
                // loan1のみ期日あり
                if loan1.dueDate != nil {
                    return true
                }
                // loan2のみ期日あり
                if loan2.dueDate != nil {
                    return false
                }
                // 両方とも期日なし：作成日順
                return loan1.createdAt > loan2.createdAt
            }

            // 完了済みの場合：作成日順
            return loan1.createdAt > loan2.createdAt
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // 背景色
                ToritateTheme.background
                    .ignoresSafeArea()

                if sortedLoans.isEmpty {
                    // 空状態
                    emptyStateView
                } else {
                    // 貸し借りリスト
                    ScrollView {
                        VStack(spacing: ToritateTheme.spacing.md) {
                            ForEach(sortedLoans) { loan in
                                Button {
                                    selectedLoan = loan
                                } label: {
                                    LoanCardView(loan: loan) {
                                        toggleLoanCompletion(loan)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(ToritateTheme.spacing.md)
                    }
                }
            }
            .navigationTitle("トリタテ一覧")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 20))
                            .foregroundColor(ToritateTheme.textSecondary)
                    }
                }

                ToolbarItem(placement: .principal) {
                    Image("BirdNormal")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 32, height: 32)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddLoan = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(ToritateTheme.primary)
                    }
                }
            }
            .sheet(isPresented: $showingAddLoan) {
                AddLoanView()
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .sheet(item: $selectedLoan) { loan in
                EditLoanView(loan: loan)
            }
            .overlay {
                BirdCelebrationView(
                    isShowing: $showingCelebration,
                    message: celebrationMessage
                )
            }
        }
    }

    // MARK: - 空状態ビュー

    private var emptyStateView: some View {
        VStack(spacing: ToritateTheme.spacing.lg) {
            Image("BirdNormal")
                .resizable()
                .scaledToFit()
                .frame(width: 150, height: 150)

            Text("貸し借りがありません")
                .font(ToritateTheme.fonts.title2)
                .foregroundColor(ToritateTheme.textPrimary)

            Text("右上の+ボタンから\n新しい貸し借りを追加しましょう")
                .font(ToritateTheme.fonts.body)
                .foregroundColor(ToritateTheme.textSecondary)
                .multilineTextAlignment(.center)

            Button {
                showingAddLoan = true
            } label: {
                Text("貸し借りを追加")
            }
            .buttonStyle(ToritatePrimaryButtonStyle())
            .padding(.top, ToritateTheme.spacing.md)
        }
        .padding(ToritateTheme.spacing.xl)
    }

    // MARK: - アクション

    private func toggleLoanCompletion(_ loan: Loan) {
        withAnimation {
            loan.isCompleted.toggle()

            // 完了状態になった場合はセレブレーションを表示
            if loan.isCompleted {
                celebrationMessage = "\(loan.borrowerName)さんから\n\(loan.formattedAmount)回収完了！"
                showingCelebration = true
            }
        }
    }
}

// MARK: - 貸し借りカードビュー

struct LoanCardView: View {
    let loan: Loan
    let onToggleCompletion: () -> Void

    @StateObject private var settingsManager = SettingsManager.shared
    @State private var showingMailComposer = false
    @State private var showingMailAlert = false
    @State private var mailAlertMessage = ""

    var body: some View {
        VStack(alignment: .leading, spacing: ToritateTheme.spacing.sm) {
            // ヘッダー部分（名前と金額）
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(loan.borrowerName)
                        .font(ToritateTheme.fonts.title3)
                        .foregroundColor(ToritateTheme.textPrimary)

                    Text(loan.borrowerEmail)
                        .font(ToritateTheme.fonts.caption)
                        .foregroundColor(ToritateTheme.textSecondary)
                }

                Spacer()

                Text(loan.formattedAmount)
                    .font(ToritateTheme.fonts.title2)
                    .foregroundColor(ToritateTheme.textPrimary)
                    .fontWeight(.bold)
            }

            Divider()
                .padding(.vertical, ToritateTheme.spacing.xs)

            // 期日情報
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(statusColor)

                Text("期日: \(formattedDueDate)")
                    .font(ToritateTheme.fonts.callout)
                    .foregroundColor(ToritateTheme.textPrimary)

                Spacer()

                statusBadge
            }

            // 完了ボタン
            Button {
                onToggleCompletion()
            } label: {
                HStack {
                    Image(systemName: loan.isCompleted ? "checkmark.circle.fill" : "circle")
                    Text(loan.isCompleted ? "返済済み" : "返済完了")
                }
                .font(ToritateTheme.fonts.callout)
                .foregroundColor(loan.isCompleted ? .white : ToritateTheme.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, ToritateTheme.spacing.sm)
                .background(loan.isCompleted ? ToritateTheme.success : Color.white)
                .cornerRadius(ToritateTheme.radius.md)
                .overlay(
                    RoundedRectangle(cornerRadius: ToritateTheme.radius.md)
                        .stroke(loan.isCompleted ? Color.clear : ToritateTheme.textSecondary.opacity(0.3), lineWidth: 1)
                )
            }
            .padding(.top, ToritateTheme.spacing.xs)

            // テスト送信ボタン
            if !loan.isCompleted {
                Button {
                    sendTestMail()
                } label: {
                    HStack {
                        Image(systemName: "paperplane.fill")
                        Text("トリタテメールをテスト送信")
                    }
                    .font(ToritateTheme.fonts.caption)
                    .foregroundColor(ToritateTheme.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, ToritateTheme.spacing.xs)
                    .background(ToritateTheme.primary.opacity(0.1))
                    .cornerRadius(ToritateTheme.radius.sm)
                }
                .padding(.top, ToritateTheme.spacing.xs)
            }
        }
        .padding(ToritateTheme.spacing.md)
        .background(cardBackgroundColor)
        .toritateCard()
        .opacity(loan.isCompleted ? 0.6 : 1.0)
        .sheet(isPresented: $showingMailComposer) {
            if MailHelper.canSendMail {
                let message = MailHelper.createReminderMessage(for: loan)
                MailComposerView(
                    recipients: [loan.borrowerEmail],
                    subject: message.subject,
                    body: message.body
                ) { result in
                    handleMailResult(result)
                }
            }
        }
        .overlay {
            if showingMailAlert {
                BirdAlertView(
                    isShowing: $showingMailAlert,
                    title: "お知らせ",
                    message: mailAlertMessage,
                    primaryButtonTitle: "OK",
                    primaryButtonAction: {}
                )
            }
        }
    }

    // MARK: - ヘルパー

    private func sendTestMail() {
        // メール送信機能が使えるかチェック
        if !MailHelper.canSendMail {
            mailAlertMessage = "このデバイスではメール送信機能が利用できません。実機でお試しください。"
            showingMailAlert = true
            return
        }

        // 発信用メールアドレスが設定されているかチェック
        if settingsManager.senderEmail.isEmpty {
            mailAlertMessage = "発信用メールアドレスが設定されていません。設定画面で発信用メールアドレスを入力してください。"
            showingMailAlert = true
            return
        }

        // メール作成画面を表示
        showingMailComposer = true
    }

    private func handleMailResult(_ result: Result<MFMailComposeResult, Error>) {
        switch result {
        case .success(let mailResult):
            switch mailResult {
            case .sent:
                mailAlertMessage = "トリタテメールを送信しました！"
                showingMailAlert = true
            case .saved:
                mailAlertMessage = "メールを下書きに保存しました。"
                showingMailAlert = true
            case .cancelled:
                // キャンセル時は何もしない
                break
            case .failed:
                mailAlertMessage = "メール送信に失敗しました。もう一度お試しください。"
                showingMailAlert = true
            @unknown default:
                break
            }
        case .failure(let error):
            mailAlertMessage = "エラーが発生しました: \(error.localizedDescription)"
            showingMailAlert = true
        }
    }

    private var formattedDueDate: String {
        guard let dueDate = loan.dueDate else {
            return "期日なし"
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy/MM/dd"
        return formatter.string(from: dueDate)
    }

    private var cardBackgroundColor: Color {
        // 期日超過の場合は赤い背景
        if loan.isOverdue && !loan.isCompleted {
            return ToritateTheme.danger.opacity(0.15)
        }
        return ToritateTheme.cardBackground
    }

    private var statusBadge: some View {
        let text: String
        let color: Color

        if loan.isCompleted {
            text = "完了"
            color = ToritateTheme.success
        } else if loan.isOverdue {
            text = "期限切れ (\(abs(loan.daysUntilDue))日経過)"
            color = ToritateTheme.danger
        } else if let _ = loan.dueDate {
            if loan.daysUntilDue == 0 {
                text = "今日が期日"
                color = ToritateTheme.warning
            } else if loan.daysUntilDue <= 3 {
                text = "残り\(loan.daysUntilDue)日"
                color = ToritateTheme.warning
            } else {
                text = "残り\(loan.daysUntilDue)日"
                color = ToritateTheme.primary
            }
        } else {
            text = "期日未設定"
            color = ToritateTheme.textSecondary
        }

        return Text(text)
            .font(ToritateTheme.fonts.caption)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .padding(.horizontal, ToritateTheme.spacing.sm)
            .padding(.vertical, ToritateTheme.spacing.xs)
            .background(color)
            .cornerRadius(ToritateTheme.radius.sm)
    }

    private var statusColor: Color {
        if loan.isCompleted {
            return ToritateTheme.success
        } else if loan.isOverdue {
            return ToritateTheme.danger
        } else if loan.dueDate != nil && loan.daysUntilDue <= 3 {
            return ToritateTheme.danger
        } else {
            return ToritateTheme.primary
        }
    }
}

#Preview {
    LoanListView()
        .modelContainer(for: Loan.self, inMemory: true)
}
