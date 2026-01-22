import * as functions from "firebase-functions";
import * as admin from "firebase-admin";
import {Resend} from "resend";

// Firebaseの初期化
admin.initializeApp();
const db = admin.firestore();

// Resendの初期化（環境変数からAPIキーを取得）
// Firebase Consoleで設定: firebase functions:config:set resend.api_key="YOUR_API_KEY"
const resend = new Resend(functions.config().resend?.api_key || "");

// 型定義
interface Loan {
  borrowerName: string;
  borrowerEmail: string;
  amount: number;
  dueDate: admin.firestore.Timestamp;
  reminderFrequency: string; // "毎日" | "3日おき" | "週1回"
  createdAt: admin.firestore.Timestamp;
  isCompleted: boolean;
  lastReminderSentAt?: admin.firestore.Timestamp;
  note?: string;
}

interface UserData {
  senderEmail?: string;
}

/**
 * 毎日午前9時（JST）に実行されるリマインドメール送信関数
 * Firestore内のすべてのユーザーの貸し借りをチェックして、
 * リマインドが必要なものにメールを送信します
 */
export const sendDailyReminders = functions
    .region("asia-northeast1") // 東京リージョン
    .pubsub.schedule("0 9 * * *") // 毎日午前9時（UTC）
    .timeZone("Asia/Tokyo")
    .onRun(async (context) => {
      console.log("🔄 リマインドメール送信開始...");

      try {
        // すべてのユーザーを取得
        const usersSnapshot = await db.collection("loans").get();

        let totalSent = 0;

        for (const userDoc of usersSnapshot.docs) {
          const userId = userDoc.id;
          console.log(`👤 ユーザー ${userId} の貸し借りをチェック中...`);

          // ユーザーの発信者メールアドレスを取得
          const userData = (
            await db.collection("users").doc(userId).get()
          ).data() as UserData | undefined;
          const senderEmail = userData?.senderEmail;

          if (!senderEmail) {
            console.log(`⚠️ ユーザー ${userId}: 発信者メール未設定 - スキップ`);
            continue;
          }

          // ユーザーの貸し借り一覧を取得
          const loansSnapshot = await db
              .collection("loans")
              .doc(userId)
              .collection("userLoans")
              .where("isCompleted", "==", false) // 未完了のみ
              .get();

          for (const loanDoc of loansSnapshot.docs) {
            const loan = loanDoc.data() as Loan;

            // リマインドが必要かチェック
            if (shouldSendReminder(loan)) {
              // メール送信
              const success = await sendReminderEmail(
                  loan,
                  senderEmail
              );

              if (success) {
                // 最後のリマインド送信日時を更新
                await loanDoc.ref.update({
                  lastReminderSentAt: admin.firestore.FieldValue.serverTimestamp(),
                });
                totalSent++;
                console.log(`✅ ${loan.borrowerName}さんにリマインド送信成功`);
              }
            }
          }
        }

        console.log(`🎉 リマインドメール送信完了: ${totalSent}件`);
        return {success: true, totalSent};
      } catch (error) {
        console.error("❌ エラー:", error);
        throw error;
      }
    });

/**
 * リマインドを送信すべきかチェック
 */
function shouldSendReminder(loan: Loan): boolean {
  const now = new Date();
  const dueDate = loan.dueDate.toDate();

  // 期日を過ぎている場合は送信しない
  if (now > dueDate) {
    return false;
  }

  // 最後に送信した日時を取得
  const lastSent = loan.lastReminderSentAt?.toDate();

  if (!lastSent) {
    // 初回送信
    return true;
  }

  // 最後の送信から経過した日数を計算
  const daysSinceLastSent = Math.floor(
      (now.getTime() - lastSent.getTime()) / (1000 * 60 * 60 * 24)
  );

  // リマインド頻度に応じて判定
  switch (loan.reminderFrequency) {
  case "毎日":
    return daysSinceLastSent >= 1;
  case "3日おき":
    return daysSinceLastSent >= 3;
  case "週1回":
    return daysSinceLastSent >= 7;
  default:
    return false;
  }
}

/**
 * リマインドメールを送信
 */
async function sendReminderEmail(
    loan: Loan,
    senderEmail: string
): Promise<boolean> {
  try {
    const dueDate = formatDate(loan.dueDate.toDate());
    const amount = formatCurrency(loan.amount);
    const daysUntilDue = Math.floor(
        (loan.dueDate.toDate().getTime() - new Date().getTime()) /
        (1000 * 60 * 60 * 24)
    );

    const subject = `【トリタテ】返済のお願い - ${amount}`;
    const body = `${loan.borrowerName}様

いつもお世話になっております。

以下の貸し借りについて、返済期日が近づいておりますのでお知らせいたします。

━━━━━━━━━━━━━━━━━━━━
💰 金額: ${amount}
📅 返済期日: ${dueDate}
⏰ 残り日数: ${daysUntilDue}日
━━━━━━━━━━━━━━━━━━━━

お忙しいところ恐縮ですが、期日までのご返済をお願いいたします。

ご不明な点がございましたら、お気軽にご連絡ください。

よろしくお願いいたします。

---
このメッセージは「トリタテ」アプリから送信されました。`;

    // Resendでメール送信
    await resend.emails.send({
      from: `トリタテ <${senderEmail}>`,
      to: [loan.borrowerEmail],
      subject: subject,
      text: body,
    });

    return true;
  } catch (error) {
    console.error(`❌ メール送信エラー (${loan.borrowerName}):`, error);
    return false;
  }
}

/**
 * 日付をフォーマット
 */
function formatDate(date: Date): string {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, "0");
  const day = String(date.getDate()).padStart(2, "0");
  return `${year}年${month}月${day}日`;
}

/**
 * 金額を円表記にフォーマット
 */
function formatCurrency(amount: number): string {
  return `¥${amount.toLocaleString("ja-JP")}`;
}
