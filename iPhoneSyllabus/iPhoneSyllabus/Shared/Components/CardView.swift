//
//  SharedComponent.swift
//  iPhoneSyllabus
//
//  Created by Pierce Seigne on 5/19/26.
//

import Foundation
import UIKit
import SwiftUI

enum AppTheme {
    static let lightSystemBackground = UIColor(red: 0.96, green: 0.96, blue: 0.97, alpha: 1)

    static let screenBackground = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(red: 0.05, green: 0.05, blue: 0.06, alpha: 1)
            : lightSystemBackground
    })

    static let cardBackground = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(red: 0.11, green: 0.11, blue: 0.13, alpha: 1)
            : UIColor.white
    })

    static let tileBackground = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(red: 0.18, green: 0.18, blue: 0.21, alpha: 1)
            : UIColor(red: 0.94, green: 0.95, blue: 0.96, alpha: 1)
    })

    static let selectedBlue = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(red: 0.04, green: 0.52, blue: 1.0, alpha: 1)
            : UIColor(red: 0.0, green: 0.48, blue: 1.0, alpha: 1)
    })

    static let mutedBlue = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(red: 0.04, green: 0.52, blue: 1.0, alpha: 1)
            : UIColor(red: 0.0, green: 0.48, blue: 1.0, alpha: 1)
    })

    static let syllabusAccentPalette: [Color] = [
        Color(red: 0.28, green: 0.12, blue: 0.58),
        .red,
        .indigo,
        selectedBlue,
        .orange
    ]

    static let stroke = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor.white.withAlphaComponent(0.10)
            : UIColor.black.withAlphaComponent(0.06)
    })

    static let softShadow = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor.black.withAlphaComponent(0.32)
            : UIColor.black.withAlphaComponent(0.12)
    })
}

private struct PageAccentColorKey: EnvironmentKey {
    static let defaultValue: Color = AppTheme.selectedBlue
}

extension EnvironmentValues {
    var pageAccentColor: Color {
        get { self[PageAccentColorKey.self] }
        set { self[PageAccentColorKey.self] = newValue }
    }
}

extension View {
    func pageAccentColor(_ color: Color) -> some View {
        environment(\.pageAccentColor, color)
    }
}

struct LiquidGlassTopBarBackground: View {
    var body: some View {
        Rectangle()
            .fill(.regularMaterial)
            .overlay {
                Color(UIColor { traitCollection in
                    traitCollection.userInterfaceStyle == .dark
                        ? UIColor(red: 0.05, green: 0.05, blue: 0.06, alpha: 0.72)
                        : AppTheme.lightSystemBackground.withAlphaComponent(0.76)
                })
            }
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(AppTheme.stroke)
                    .frame(height: 1)
            }
    }
}

struct ExpansionIndicator: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let isExpanded: Bool

    var body: some View {
        Image(systemName: isExpanded ? "xmark" : "plus")
            .font(.system(size: 13, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: 28, height: 28)
            .background(pageAccentColor)
            .clipShape(Circle())
            .contentTransition(.symbolEffect(.replace))
            .accessibilityLabel(isExpanded ? "Collapse" : "Expand")
    }
}

private struct PressableCardShadow: ViewModifier {
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat

    func body(content: Content) -> some View {
        content
    }
}

extension View {
    func pressableCardShadow(radius: CGFloat, x: CGFloat = 0, y: CGFloat) -> some View {
        modifier(PressableCardShadow(radius: radius, x: x, y: y))
    }
}

struct CardView<Content: View>: View {
    let title: String
    let icon: String
    let content: Content
    
    // @ViewBuilder allows us to pass other SwiftUI views inside the closure
    init(title: String, icon: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content()
    }
    
    var body: some View {
        CollapsibleSection(title: title, icon: icon) {
            content
        }
    }
}

struct CollapsibleSection<Content: View>: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let title: String
    let icon: String
    var iconTint: Color?
    var backgroundColor: Color = AppTheme.cardBackground
    var collapsedHeader: AnyView?
    var collapsedContent: AnyView?
    let content: Content

    init(
        title: String,
        icon: String,
        iconTint: Color? = nil,
        backgroundColor: Color = AppTheme.cardBackground,
        collapsedHeader: AnyView? = nil,
        collapsedContent: AnyView? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.icon = icon
        self.iconTint = iconTint
        self.backgroundColor = backgroundColor
        self.collapsedHeader = collapsedHeader
        self.collapsedContent = collapsedContent
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header

            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .pressableCardShadow(radius: 14, x: 0, y: 7)
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.callout.weight(.bold))
                .foregroundStyle(iconTint ?? pageAccentColor)
                .frame(width: 22, height: 22)

            Text(title)
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)

            Spacer(minLength: 0)
        }
    }
}
