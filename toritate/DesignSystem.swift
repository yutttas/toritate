//
//  DesignSystem.swift
//  toritate
//
//  Created by 島田侑汰 on 2026/01/08.
//

import SwiftUI

/// 「トリタテ」アプリのデザインシステム
/// 鳥をテーマにした可愛らしいパステルカラー
struct ToritateTheme {
    // MARK: - カラーパレット

    /// メインカラー（空色 - 鳥が飛ぶ空のイメージ）
    static let primary = Color(red: 0.6, green: 0.8, blue: 1.0)

    /// セカンダリカラー（桜色 - 優しく柔らかいイメージ）
    static let secondary = Color(red: 1.0, green: 0.75, blue: 0.8)

    /// アクセントカラー（黄色 - 鳥のくちばしのイメージ）
    static let accent = Color(red: 1.0, green: 0.85, blue: 0.4)

    /// 背景色（クリーム色 - 温かみのある背景）
    static let background = Color(red: 0.98, green: 0.97, blue: 0.95)

    /// カード背景色（白に近い優しい色）
    static let cardBackground = Color(red: 1.0, green: 1.0, blue: 1.0)

    /// 成功・完了カラー（ミントグリーン）
    static let success = Color(red: 0.6, green: 0.9, blue: 0.75)

    /// 警告カラー（コーラルピンク - 期日が近い）
    static let warning = Color(red: 1.0, green: 0.7, blue: 0.6)

    /// 危険・期限切れカラー（ローズレッド）
    static let danger = Color(red: 1.0, green: 0.5, blue: 0.55)

    /// テキストカラー（ダークグレー）
    static let textPrimary = Color(red: 0.3, green: 0.3, blue: 0.35)

    /// サブテキストカラー（ミディアムグレー）
    static let textSecondary = Color(red: 0.6, green: 0.6, blue: 0.65)

    // MARK: - スペーシング

    static let spacing = Spacing()

    struct Spacing {
        let xs: CGFloat = 4
        let sm: CGFloat = 8
        let md: CGFloat = 16
        let lg: CGFloat = 24
        let xl: CGFloat = 32
        let xxl: CGFloat = 48
    }

    // MARK: - コーナー半径

    static let radius = Radius()

    struct Radius {
        let sm: CGFloat = 8
        let md: CGFloat = 12
        let lg: CGFloat = 16
        let xl: CGFloat = 24
        let round: CGFloat = 999 // 完全な円形
    }

    // MARK: - フォント

    static let fonts = Fonts()

    struct Fonts {
        let largeTitle: Font = .system(size: 34, weight: .bold, design: .rounded)
        let title: Font = .system(size: 28, weight: .bold, design: .rounded)
        let title2: Font = .system(size: 22, weight: .bold, design: .rounded)
        let title3: Font = .system(size: 20, weight: .semibold, design: .rounded)
        let headline: Font = .system(size: 17, weight: .semibold, design: .rounded)
        let body: Font = .system(size: 17, weight: .regular, design: .rounded)
        let callout: Font = .system(size: 16, weight: .regular, design: .rounded)
        let subheadline: Font = .system(size: 15, weight: .regular, design: .rounded)
        let footnote: Font = .system(size: 13, weight: .regular, design: .rounded)
        let caption: Font = .system(size: 12, weight: .regular, design: .rounded)
    }

    // MARK: - シャドウ

    static let shadows = Shadows()

    struct Shadows {
        let light = Shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        let medium = Shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
        let heavy = Shadow(color: Color.black.opacity(0.15), radius: 16, x: 0, y: 8)
    }

    struct Shadow {
        let color: Color
        let radius: CGFloat
        let x: CGFloat
        let y: CGFloat
    }
}

// MARK: - カスタムボタンスタイル

struct ToritatePrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(ToritateTheme.fonts.headline)
            .foregroundColor(.white)
            .padding(.horizontal, ToritateTheme.spacing.lg)
            .padding(.vertical, ToritateTheme.spacing.md)
            .background(
                RoundedRectangle(cornerRadius: ToritateTheme.radius.round)
                    .fill(ToritateTheme.primary)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
            .shadow(
                color: ToritateTheme.shadows.medium.color,
                radius: configuration.isPressed ? ToritateTheme.shadows.light.radius : ToritateTheme.shadows.medium.radius,
                x: ToritateTheme.shadows.medium.x,
                y: configuration.isPressed ? ToritateTheme.shadows.light.y : ToritateTheme.shadows.medium.y
            )
    }
}

struct ToritateSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(ToritateTheme.fonts.headline)
            .foregroundColor(ToritateTheme.textPrimary)
            .padding(.horizontal, ToritateTheme.spacing.lg)
            .padding(.vertical, ToritateTheme.spacing.md)
            .background(
                RoundedRectangle(cornerRadius: ToritateTheme.radius.round)
                    .fill(ToritateTheme.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: ToritateTheme.radius.round)
                            .stroke(ToritateTheme.primary, lineWidth: 2)
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - カスタムカードスタイル

struct ToritateCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(ToritateTheme.cardBackground)
            .cornerRadius(ToritateTheme.radius.lg)
            .shadow(
                color: ToritateTheme.shadows.medium.color,
                radius: ToritateTheme.shadows.medium.radius,
                x: ToritateTheme.shadows.medium.x,
                y: ToritateTheme.shadows.medium.y
            )
    }
}

extension View {
    func toritateCard() -> some View {
        self.modifier(ToritateCardModifier())
    }
}
