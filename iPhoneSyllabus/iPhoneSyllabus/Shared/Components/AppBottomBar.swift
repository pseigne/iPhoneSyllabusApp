//
//  AppBottomBar.swift
//  iPhoneSyllabus
//
//  Created by Pierce Seigne on 5/19/26.
//

import SwiftUI

struct AppBottomBar: View {
    @EnvironmentObject private var store: GlobalSyllabusStore

    var body: some View {
        LiquidGlassTabBar {
            tabButton(
                title: "Home",
                icon: "house.fill",
                isSelected: store.selectedRootTab == .home
            ) {
                store.showSemesterHome()
            }

            tabButton(
                title: "Calendar",
                icon: "calendar",
                isSelected: store.selectedRootTab == .calendar
            ) {
                store.showSemesterCalendar()
            }

            Menu {
                if store.allSyllabi.isEmpty {
                    Text("No syllabi")
                } else {
                    ForEach(store.allSyllabi) { syllabus in
                        Button {
                            store.showSyllabus(syllabus)
                        } label: {
                            Label(
                                menuTitle(for: syllabus),
                                systemImage: store.selectedSyllabus?.id == syllabus.id && store.selectedRootTab == .syllabus ? "checkmark.circle.fill" : "doc.text"
                            )
                        }
                    }
                }
            } label: {
                LiquidGlassTabItem(
                    title: store.selectedRootTab == .syllabus ? (store.selectedSyllabus?.courseCode ?? "Syllabi") : "Syllabi",
                    icon: "books.vertical.fill",
                    isSelected: store.selectedRootTab == .syllabus
                )
            }
            .buttonStyle(.plain)
        }
    }

    private func menuTitle(for syllabus: Syllabus) -> String {
        let title = syllabus.courseTitle ?? "Untitled Course"
        guard let code = syllabus.courseCode, !code.isEmpty else {
            return title
        }

        return "\(title) (\(code))"
    }

    private func tabButton(
        title: String,
        icon: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            LiquidGlassTabItem(title: title, icon: icon, isSelected: isSelected)
        }
        .buttonStyle(.plain)
    }
}

private struct LiquidGlassTabBar<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        HStack(spacing: 6) {
            content
        }
        .padding(7)
        .frame(maxWidth: .infinity)
        .background {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(AppTheme.cardBackground.opacity(0.34))
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.48),
                            AppTheme.stroke,
                            Color.white.opacity(0.12)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
        .padding(.horizontal, 14)
        .padding(.top, 8)
        .padding(.bottom, 8)
    }
}

private struct LiquidGlassTabItem: View {
    let title: String
    let icon: String
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .symbolVariant(isSelected ? .fill : .none)

            Text(title)
                .font(.caption2.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .foregroundStyle(isSelected ? AppTheme.selectedBlue : .primary)
        .frame(maxWidth: .infinity)
        .frame(height: 54)
        .background {
            if isSelected {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.thinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(AppTheme.selectedBlue.opacity(0.14))
                    }
            }
        }
        .overlay {
            if isSelected {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color.white.opacity(0.24), lineWidth: 1)
            }
        }
        .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .animation(.snappy(duration: 0.22), value: isSelected)
    }
}
