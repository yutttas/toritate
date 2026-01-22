//
//  BirdAlertView.swift
//  toritate
//
//  Created by 島田侑汰 on 2026/01/08.
//

import SwiftUI

/// 鳥のキャラクターを使ったカスタムアラートビュー
struct BirdAlertView: View {
    @Binding var isShowing: Bool
    let title: String
    let message: String
    let primaryButtonTitle: String
    let primaryButtonAction: () -> Void
    let secondaryButtonTitle: String?
    let secondaryButtonAction: (() -> Void)?

    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0

    init(
        isShowing: Binding<Bool>,
        title: String,
        message: String,
        primaryButtonTitle: String,
        primaryButtonAction: @escaping () -> Void,
        secondaryButtonTitle: String? = nil,
        secondaryButtonAction: (() -> Void)? = nil
    ) {
        self._isShowing = isShowing
        self.title = title
        self.message = message
        self.primaryButtonTitle = primaryButtonTitle
        self.primaryButtonAction = primaryButtonAction
        self.secondaryButtonTitle = secondaryButtonTitle
        self.secondaryButtonAction = secondaryButtonAction
    }

    var body: some View {
        ZStack {
            if isShowing {
                // 背景オーバーレイ
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .transition(.opacity)

                VStack(spacing: ToritateTheme.spacing.lg) {
                    // 鳥のキャラクター
                    Image("BirdNormal")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)

                    // タイトル
                    Text(title)
                        .font(ToritateTheme.fonts.title3)
                        .fontWeight(.bold)
                        .foregroundColor(ToritateTheme.textPrimary)

                    // メッセージ
                    Text(message)
                        .font(ToritateTheme.fonts.body)
                        .foregroundColor(ToritateTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)

                    // ボタン
                    VStack(spacing: ToritateTheme.spacing.sm) {
                        // プライマリボタン
                        Button {
                            dismissWithAction(primaryButtonAction)
                        } label: {
                            Text(primaryButtonTitle)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(ToritatePrimaryButtonStyle())

                        // セカンダリボタン（オプション）
                        if let secondaryTitle = secondaryButtonTitle,
                           let secondaryAction = secondaryButtonAction {
                            Button {
                                dismissWithAction(secondaryAction)
                            } label: {
                                Text(secondaryTitle)
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(ToritateSecondaryButtonStyle())
                        }
                    }
                }
                .padding(ToritateTheme.spacing.xl)
                .background(ToritateTheme.cardBackground)
                .cornerRadius(ToritateTheme.radius.xl)
                .shadow(
                    color: ToritateTheme.shadows.heavy.color,
                    radius: ToritateTheme.shadows.heavy.radius,
                    x: 0,
                    y: ToritateTheme.shadows.heavy.y
                )
                .padding(ToritateTheme.spacing.xl)
                .scaleEffect(scale)
                .opacity(opacity)
                .onAppear {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        scale = 1.0
                        opacity = 1.0
                    }
                }
            }
        }
        .animation(.easeInOut(duration: 0.3), value: isShowing)
    }

    private func dismissWithAction(_ action: @escaping () -> Void) {
        withAnimation(.easeOut(duration: 0.2)) {
            scale = 0.9
            opacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            isShowing = false
            action()
            // リセット
            scale = 0.8
        }
    }
}

#Preview {
    BirdAlertView(
        isShowing: .constant(true),
        title: "金額制限",
        message: "無料版では¥3,000までの貸し借りのみ登録できます。それ以上の金額を登録するには、プレミアムプランにアップグレードしてください。",
        primaryButtonTitle: "OK",
        primaryButtonAction: {},
        secondaryButtonTitle: "アップグレード",
        secondaryButtonAction: {}
    )
}
