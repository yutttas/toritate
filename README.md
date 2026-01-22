# トリタテ（Toritate） - 貸し借り管理アプリ

<img src="./とりたて/とり普通.png" width="200" />

「トリタテ」は、お金の貸し借りを管理し、自動でリマインドメールを送信してくれるiOSアプリです。

## ✨ 主な機能

### 基本機能
- 💰 **貸し借り管理**: 誰に・いくら・いつまでに返してもらうかを記録
- 📧 **自動リマインド送信**: 設定した頻度で自動的にメールを送信
  - 毎日
  - 3日おき
  - 週1回
- 📅 **期日管理**: 返済期日までの残り日数を自動計算
- ✅ **完了管理**: 返済完了したら一目でわかる

### プレミアム機能（月額¥300）
- 🚀 **無制限の金額登録**（無料版は¥3,000まで）
- 📊 **無制限の件数登録**（無料版は2件まで）

## 🎨 特徴

- 🐦 **鳥をモチーフにした可愛いデザイン**
- 🎨 **パステルカラーで優しい印象**
- 📱 **シンプルで使いやすいUI**
- 🔒 **プライバシー重視**（ローカルに保存）

## 🛠 技術スタック

### iOS アプリ
- **SwiftUI**: モダンなUI構築
- **SwiftData**: ローカルデータ永続化
- **StoreKit 2**: サブスクリプション課金
- **MessageUI**: メール送信機能
- **Firebase SDK**: Firestore連携

### バックエンド
- **Firebase Firestore**: クラウドデータベース
- **Firebase Functions**: 自動メール送信
- **TypeScript**: Functions開発言語
- **Resend**: メール送信サービス

## 📁 プロジェクト構成

```
toritate/
├── toritate/                  # iOSアプリのメインコード
│   ├── Models/
│   │   └── Loan.swift        # 貸し借りデータモデル
│   ├── Views/
│   │   ├── LoanListView.swift        # ダッシュボード
│   │   ├── AddLoanView.swift         # 新規登録画面
│   │   ├── SettingsView.swift        # 設定画面
│   │   ├── PaywallView.swift         # 課金画面
│   │   ├── BirdCelebrationView.swift # 完了アニメーション
│   │   └── BirdAlertView.swift       # カスタムアラート
│   ├── Managers/
│   │   ├── StoreManager.swift        # 課金管理
│   │   ├── SettingsManager.swift     # 設定管理
│   │   └── FirebaseManager.swift     # Firestore同期
│   ├── Components/
│   │   ├── DesignSystem.swift        # デザインシステム
│   │   └── MailComposerView.swift    # メール作成UI
│   └── Assets.xcassets/
│       ├── BirdNormal.imageset       # 鳥（通常）
│       └── BirdHappy.imageset        # 鳥（喜び）
├── functions/                 # Firebase Functions
│   ├── src/
│   │   └── index.ts          # 自動メール送信ロジック
│   ├── package.json
│   └── tsconfig.json
├── Configuration.storekit     # StoreKitテスト設定
├── firebase.json              # Firebase設定
├── firestore.rules            # Firestoreセキュリティルール
├── FIREBASE_SETUP.md          # Firebaseセットアップガイド
└── TEST_GUIDE.md              # 課金テストガイド

```

## 🚀 セットアップ

### 1. 開発環境の準備

#### 必要なもの
- **Xcode 16.0以降**
- **iOS 18.0以降**（シミュレータまたは実機）
- **Node.js 18以降**（Firebase Functions用）

### 2. プロジェクトを開く

```bash
cd /Users/yuta-shimada/toritate/toritate
open toritate.xcodeproj
```

### 3. 課金機能のテスト

詳細は `TEST_GUIDE.md` を参照してください。

### 4. Firebase自動メール送信のセットアップ

詳細は `FIREBASE_SETUP.md` を参照してください。

## 📱 使い方

### 1. 貸し借りを登録

1. 右上の➕ボタンをタップ
2. 以下の情報を入力:
   - 借主の名前
   - メールアドレス
   - 金額
   - 返済期日
   - リマインド頻度（毎日 / 3日おき / 週1回）
3. 「保存」をタップ

### 2. リマインドメール送信

#### 手動送信（テスト用）
- 貸し借りカードの「トリタテメールをテスト送信」ボタンをタップ
- メール作成画面で内容を確認して送信

#### 自動送信
- Firebase Functionsが毎日午前9時（日本時間）に自動実行
- 設定したリマインド頻度に基づいて自動送信

### 3. 返済完了

- 貸し借りカードの「返済完了」ボタンをタップ
- 鳥の喜びアニメーションが表示されます
- 完了した貸し借りは一番下に移動します

## 💳 課金プラン

### 無料版
- ¥3,000までの金額登録
- 2件までの貸し借り登録
- リマインド機能

### プレミアムプラン（月額¥300）
- 無制限の金額登録
- 無制限の件数登録
- すべての機能が使い放題

## 🔐 プライバシー

- 貸し借りデータは**ローカル（SwiftData）とFirestoreに保存**
- メールアドレスは暗号化して保存
- 第三者とデータを共有しません
- App Store審査に準拠

## 📄 ライセンス

プライベートプロジェクト

## 🙏 謝辞

- **Firebase**: バックエンドインフラ
- **Resend**: メール送信サービス
- **Apple**: StoreKit 2, SwiftUI, SwiftData

---

**開発者**: 島田侑汰
**バージョン**: 1.0.0
**最終更新**: 2026年1月11日
