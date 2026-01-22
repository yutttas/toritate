//
//  BirdCelebrationView.swift
//  toritate
//
//  Created by 島田侑汰 on 2026/01/08.
//

import SwiftUI

/// 返済完了時などに表示される、鳥が喜ぶアニメーション付きビュー
struct BirdCelebrationView: View {
    @Binding var isShowing: Bool
    let message: String

    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var rotation: Double = -10

    var body: some View {
        ZStack {
            if isShowing {
                // 背景オーバーレイ
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture {
                        dismissWithAnimation()
                    }

                VStack(spacing: ToritateTheme.spacing.lg) {
                    // 鳥のキャラクター
                    Image("BirdHappy")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .rotationEffect(.degrees(rotation))
                        .shadow(
                            color: ToritateTheme.shadows.heavy.color,
                            radius: ToritateTheme.shadows.heavy.radius,
                            x: 0,
                            y: ToritateTheme.shadows.heavy.y
                        )

                    // メッセージ
                    Text(message)
                        .font(ToritateTheme.fonts.title2)
                        .fontWeight(.bold)
                        .foregroundColor(ToritateTheme.textPrimary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, ToritateTheme.spacing.xl)

                    // 完了マーク
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(ToritateTheme.success)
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
                .scaleEffect(scale)
                .opacity(opacity)
                .onAppear {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                        scale = 1.0
                        opacity = 1.0
                    }

                    // 鳥の揺れアニメーション
                    withAnimation(
                        .easeInOut(duration: 0.5)
                        .repeatCount(3, autoreverses: true)
                    ) {
                        rotation = 10
                    }

                    // 自動で閉じる
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        dismissWithAnimation()
                    }
                }
            }
        }
    }

    private func dismissWithAnimation() {
        withAnimation(.easeOut(duration: 0.3)) {
            scale = 0.8
            opacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            isShowing = false
            // リセット
            scale = 0.5
            rotation = -10
        }
    }
}

#Preview {
    BirdCelebrationView(
        isShowing: .constant(true),
        message: "返済完了しました！"
    )
}
