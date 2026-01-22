# トリタテ - Firebase自動メール送信セットアップガイド

このガイドでは、トリタテアプリの自動メール送信機能をセットアップする手順を説明します。

## 📋 準備するもの

1. **Googleアカウント**（Firebaseに必要）
2. **Resendアカウント**（メール送信用、無料）
3. **ターミナル**（Macに標準搭載）
4. **Node.js**（バージョン18以上）

---

## ステップ1: Firebase プロジェクトの作成（5分）

### 1-1. Firebase Consoleにアクセス

https://console.firebase.google.com/ を開きます。

### 1-2. プロジェクトを作成

1. 「プロジェクトを追加」をクリック
2. プロジェクト名: `toritate-app` と入力
3. 「続行」をクリック
4. Google アナリティクスは**無効**で OK
5. 「プロジェクトを作成」をクリック
6. 作成完了まで待つ（30秒ほど）

### 1-3. Firestoreを有効化

1. 左メニューから「Firestore Database」をクリック
2. 「データベースの作成」をクリック
3. ロケーション: **asia-northeast1（東京）**を選択
4. セキュリティルール: **本番環境モード**を選択
5. 「有効にする」をクリック

### 1-4. Firebase iOS アプリを追加

1. プロジェクトの概要 → iOS アイコン（＋）をクリック
2. **iOSバンドルID**: `com.toritate.app` と入力
   - Xcodeプロジェクトの Bundle Identifier と一致させる
3. 「アプリを登録」をクリック
4. `GoogleService-Info.plist` をダウンロード
5. **重要**: このファイルを Xcode プロジェクトにドラッグ＆ドロップ
   - 場所: `toritate/toritate/` フォルダ内
   - 「Copy items if needed」にチェック
6. 「次へ」→「次へ」→「コンソールに進む」

---

## ステップ2: Resend（メール送信サービス）のセットアップ（3分）

### 2-1. Resendアカウント作成

1. https://resend.com/ にアクセス
2. 「Sign Up」をクリック
3. メールアドレスで登録（GitHubアカウントでもOK）

### 2-2. APIキーを取得

1. ダッシュボードにログイン
2. 左メニューから「API Keys」をクリック
3. 「Create API Key」をクリック
4. 名前: `toritate-production` と入力
5. Permission: **Full Access**を選択
6. 「Create」をクリック
7. **APIキーが表示されます** → コピーして安全な場所に保存
   - 例: `re_xxxxxxxxxxxxxxxxxxxxx`
   - ⚠️ この画面を閉じると二度と表示されません

### 2-3. 送信元ドメインの確認（任意 - 本格運用時）

無料プランでは`@resend.dev`ドメインから送信されます。
独自ドメイン（例: `@yourname.com`）を使いたい場合は、ドメイン認証が必要です。
テスト段階では不要なので、スキップしてOKです。

---

## ステップ3: Firebase CLI のインストール（5分）

### 3-1. Node.jsのインストール確認

ターミナルを開いて、以下を実行:

```bash
node --version
```

- バージョン18以上が表示されればOK
- インストールされていない場合: https://nodejs.org/ からダウンロード

### 3-2. Firebase CLIのインストール

```bash
npm install -g firebase-tools
```

### 3-3. Firebaseにログイン

```bash
firebase login
```

ブラウザが開くので、Googleアカウントでログインします。

### 3-4. プロジェクトの選択

プロジェクトディレクトリに移動:

```bash
cd /Users/yuta-shimada/toritate/toritate
```

Firebaseプロジェクトを選択:

```bash
firebase use toritate-app
```

---

## ステップ4: Firebase SDK を iOS アプリに追加（10分）

### 4-1. Xcodeプロジェクトを開く

```bash
open toritate.xcodeproj
```

### 4-2. Firebase iOS SDK をインストール

1. Xcodeで、プロジェクトファイル（青いアイコン）を選択
2. 「Package Dependencies」タブをクリック
3. 左下の「+」ボタンをクリック
4. URL欄に以下を入力:
   ```
   https://github.com/firebase/firebase-ios-sdk.git
   ```
5. 「Add Package」をクリック
6. 以下の2つにチェックを入れる:
   - `FirebaseFirestore`
   - `FirebaseAuth`（将来的なログイン機能用）
7. 「Add Package」をクリック

### 4-3. FirebaseApp を初期化ｆｄｓ

`toritateApp.swift` ファイルを開いて、以下のように編集:

```swift
import SwiftUI
import SwiftData
import FirebaseCore  // 追加

@main
struct toritateApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Loan.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \\(error)")
        }
    }()

    // Firebaseの初期化を追加
    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            LoanListView()
        }
        .modelContainer(sharedModelContainer)
    }
}
```

### 4-4. FirebaseManager を更新

`FirebaseManager.swift` を開いて、コメントアウトされている部分を有効化します。

**変更前:**
```swift
// TODO: Firebase SDKインストール後に追加
// import FirebaseFirestore
```

**変更後:**
```swift
import FirebaseFirestore
```

同様に、ファイル内の`// TODO:`コメント部分のコードをすべて有効化してください。

---

## ステップ5: Firebase Functions のデプロイ（5分）

### 5-1. Functions の依存関係をインストール

```bash
cd /Users/yuta-shimada/toritate/toritate/functions
npm install
```

### 5-2. Resend APIキーを設定

```bash
firebase functions:config:set resend.api_key="YOUR_RESEND_API_KEY"
```

`YOUR_RESEND_API_KEY` を、ステップ2で取得したResendのAPIキーに置き換えてください。

例:
```bash
firebase functions:config:set resend.api_key="re_xxxxxxxxxxxxxxxxxxxxx"
```

### 5-3. Functions をデプロイ

```bash
cd /Users/yuta-shimada/toritate/toritate
firebase deploy --only functions
```

デプロイには2〜3分かかります。完了すると、以下のようなメッセージが表示されます:

```
✔ Deploy complete!
```

---

## ステップ6: Firestore セキュリティルールのデプロイ

```bash
firebase deploy --only firestore:rules
```

---

## 🎉 セットアップ完了！

すべてのセットアップが完了しました。

### 動作確認

1. **アプリを起動**
   - Xcodeで⌘Rを押してアプリを実行

2. **設定画面で発信用メールアドレスを設定**
   - 左上の⚙️ボタンをタップ
   - 「メール設定」セクションで自分のメールアドレスを入力

3. **貸し借りを登録**
   - 右上の+ボタンをタップ
   - 借主の情報を入力
   - リマインド頻度を選択（毎日、3日おき、週1回）
   - 保存

4. **自動メール送信の確認**
   - Firebase Functionsは**毎日午前9時（日本時間）**に自動実行されます
   - 登録したリマインド頻度に基づいて、自動的にメールが送信されます

### 手動でFunctionsをテスト実行

すぐに動作確認したい場合は、Firebase Consoleから手動実行できます:

1. Firebase Console → Functions → `sendDailyReminders` をクリック
2. 「テスト」タブ → 「関数を実行」をクリック

---

## 💰 料金について

### Firebase
- **Firestore**: 無料枠内（月間 読み取り50,000件、書き込み20,000件）
- **Functions**: 無料枠内（月間200万回実行、400,000 GB-秒）

→ 個人使用なら**完全無料**

### Resend
- 無料プラン: **月100通まで無料**
- 有料プラン: 月$20で月50,000通

→ 少人数なら無料で十分

---

## 🔧 トラブルシューティング

### Q1: メールが送信されない

**確認事項:**
1. Firebase Consoleの Functions → ログを確認
2. Resend APIキーが正しく設定されているか確認:
   ```bash
   firebase functions:config:get
   ```
3. 発信用メールアドレスが設定されているか確認

### Q2: Firestore同期エラー

**確認事項:**
1. `GoogleService-Info.plist` がプロジェクトに追加されているか
2. Bundle Identifierが一致しているか（`com.toritate.app`）
3. Xcodeコンソールでエラーログを確認

### Q3: Functionsのデプロイエラー

**確認事項:**
1. Node.jsのバージョンが18以上か確認
2. `functions/package.json`が正しいか確認
3. Firebase Blaze プラン（従量課金）に変更が必要な場合があります
   - Firebase Console → 左下の「Spark」→「プランをアップグレード」
   - ⚠️ 無料枠内なら課金されません

---

## 📧 サポート

問題が解決しない場合は、以下の情報を添えてご連絡ください:

1. Xcodeコンソールのエラーログ
2. Firebase Consoleの Functionsログ
3. エラーが発生した手順

---

**これでトリタテアプリの自動メール送信機能が使えるようになりました！🎉**
