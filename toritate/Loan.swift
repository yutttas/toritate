//
//  Loan.swift
//  toritate
//
//  Created by 島田侑汰 on 2026/01/08.
//

import Foundation
import SwiftData

/// 貸し借り情報を管理するモデル
@Model
final class Loan {
    /// 借主の名前
    var borrowerName: String

    /// 借主のメールアドレス
    var borrowerEmail: String

    /// 貸した金額
    var amount: Int

    /// 返済期日（オプション）
    var dueDate: Date?

    /// 作成日時
    var createdAt: Date

    /// 返済完了フラグ
    var isCompleted: Bool

    /// メモ（オプション）
    var note: String?

    init(
        borrowerName: String,
        borrowerEmail: String,
        amount: Int,
        dueDate: Date? = nil,
        note: String? = nil
    ) {
        self.borrowerName = borrowerName
        self.borrowerEmail = borrowerEmail
        self.amount = amount
        self.dueDate = dueDate
        self.createdAt = Date()
        self.isCompleted = false
        self.note = note
    }

    /// 期日までの残り日数を計算
    var daysUntilDue: Int {
        guard let dueDate = dueDate else { return 0 }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let dueDateStart = calendar.startOfDay(for: dueDate)
        let components = calendar.dateComponents([.day], from: today, to: dueDateStart)
        return components.day ?? 0
    }

    /// 期日を過ぎているかどうか
    var isOverdue: Bool {
        guard dueDate != nil else { return false }
        return daysUntilDue < 0 && !isCompleted
    }

    /// 金額を日本円フォーマットで返す
    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "JPY"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "¥\(amount)"
    }
}
