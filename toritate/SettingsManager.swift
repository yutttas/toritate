//
//  SettingsManager.swift
//  toritate
//
//  Created by 島田侑汰 on 2026/01/11.
//

import Foundation
import Combine

/// アプリの設定を管理するマネージャー
@MainActor
class SettingsManager: ObservableObject {
    /// シングルトンインスタンス
    static let shared = SettingsManager()

    /// 発信用メールアドレス
    @Published var senderEmail: String {
        didSet {
            UserDefaults.standard.set(senderEmail, forKey: "senderEmail")
        }
    }

    /// 自分の名前
    @Published var userName: String {
        didSet {
            UserDefaults.standard.set(userName, forKey: "userName")
        }
    }

    /// 銀行名
    @Published var bankName: String {
        didSet {
            UserDefaults.standard.set(bankName, forKey: "bankName")
        }
    }

    /// 支店番号
    @Published var branchNumber: String {
        didSet {
            UserDefaults.standard.set(branchNumber, forKey: "branchNumber")
        }
    }

    /// 口座番号
    @Published var accountNumber: String {
        didSet {
            UserDefaults.standard.set(accountNumber, forKey: "accountNumber")
        }
    }

    /// 口座名義
    @Published var accountHolder: String {
        didSet {
            UserDefaults.standard.set(accountHolder, forKey: "accountHolder")
        }
    }

    /// PayPay電話番号
    @Published var paypayPhoneNumber: String {
        didSet {
            UserDefaults.standard.set(paypayPhoneNumber, forKey: "paypayPhoneNumber")
        }
    }

    private init() {
        // UserDefaultsから読み込み
        self.senderEmail = UserDefaults.standard.string(forKey: "senderEmail") ?? ""
        self.userName = UserDefaults.standard.string(forKey: "userName") ?? ""
        self.bankName = UserDefaults.standard.string(forKey: "bankName") ?? ""
        self.branchNumber = UserDefaults.standard.string(forKey: "branchNumber") ?? ""
        self.accountNumber = UserDefaults.standard.string(forKey: "accountNumber") ?? ""
        self.accountHolder = UserDefaults.standard.string(forKey: "accountHolder") ?? ""
        self.paypayPhoneNumber = UserDefaults.standard.string(forKey: "paypayPhoneNumber") ?? ""
    }
}
