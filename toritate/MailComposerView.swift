//
//  MailComposerView.swift
//  toritate
//
//  Created by 島田侑汰 on 2026/01/11.
//

import SwiftUI
import MessageUI

/// メール作成画面のSwiftUIラッパー
struct MailComposerView: UIViewControllerRepresentable {
    @Environment(\.dismiss) private var dismiss

    let recipients: [String]
    let subject: String
    let body: String
    let onComplete: (Result<MFMailComposeResult, Error>) -> Void

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let composer = MFMailComposeViewController()
        composer.mailComposeDelegate = context.coordinator
        composer.setToRecipients(recipients)
        composer.setSubject(subject)
        composer.setMessageBody(body, isHTML: false)
        return composer
    }

    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) {
        // 更新は不要
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        let parent: MailComposerView

        init(_ parent: MailComposerView) {
            self.parent = parent
        }

        func mailComposeController(
            _ controller: MFMailComposeViewController,
            didFinishWith result: MFMailComposeResult,
            error: Error?
        ) {
            if let error = error {
                parent.onComplete(.failure(error))
            } else {
                parent.onComplete(.success(result))
            }
            parent.dismiss()
        }
    }
}

/// メール送信可否をチェックするヘルパー
struct MailHelper {
    static var canSendMail: Bool {
        MFMailComposeViewController.canSendMail()
    }

    /// トリタテメッセージを生成
    static func createReminderMessage(for loan: Loan) -> (subject: String, body: String) {
        let settings = SettingsManager.shared
        let senderName = settings.userName.isEmpty ? "トリタテ" : settings.userName
        let subject = "【トリタテ】返済のお願い - \(loan.formattedAmount)"

        // 返済先情報を構築
        var paymentInfo = ""

        // 銀行口座情報が設定されている場合
        let hasBankInfo = !settings.bankName.isEmpty || !settings.branchNumber.isEmpty || !settings.accountNumber.isEmpty || !settings.accountHolder.isEmpty
        if hasBankInfo {
            paymentInfo += "\n【銀行振込】\n"
            if !settings.bankName.isEmpty {
                paymentInfo += "銀行名: \(settings.bankName)\n"
            }
            if !settings.branchNumber.isEmpty {
                paymentInfo += "支店番号: \(settings.branchNumber)\n"
            }
            if !settings.accountNumber.isEmpty {
                paymentInfo += "口座番号: \(settings.accountNumber)\n"
            }
            if !settings.accountHolder.isEmpty {
                paymentInfo += "口座名義: \(settings.accountHolder)\n"
            }
        }

        // PayPay情報が設定されている場合
        if !settings.paypayPhoneNumber.isEmpty {
            if !paymentInfo.isEmpty {
                paymentInfo += "\n"
            }
            paymentInfo += "【PayPay】\n"
            paymentInfo += "電話番号: \(settings.paypayPhoneNumber)\n"
        }

        // メール本文を構築
        var body = """
        \(loan.borrowerName)様

        いつもお世話になっております。
        \(senderName)です。

        以下の貸し借りについて、返済のお願いをいたします。

        ━━━━━━━━━━━━━━━━━━━━
        💰 金額: \(loan.formattedAmount)
        """

        // 期日情報を追加（設定されている場合のみ）
        if let dueDate = loan.dueDate {
            body += "\n📅 返済期日: \(formatDate(dueDate))"
            body += "\n⏰ 残り日数: \(loan.daysUntilDue)日"
        }

        body += "\n━━━━━━━━━━━━━━━━━━━━"

        // 返済先情報を追加
        if !paymentInfo.isEmpty {
            body += "\n\n【返済先】\n"
            body += paymentInfo
        }

        body += """

        お忙しいところ恐縮ですが、期日までのご返済をお願いいたします。

        ご不明な点がございましたら、お気軽にご連絡ください。

        よろしくお願いいたします。

        ---
        このメッセージは「トリタテ」アプリから送信されました。
        """

        return (subject, body)
    }

    private static func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日"
        return formatter.string(from: date)
    }
}
