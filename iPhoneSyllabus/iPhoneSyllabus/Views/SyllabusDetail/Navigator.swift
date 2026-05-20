//
//  OverviewView.swift
//  iPhoneSyllabus
//
//  Created by Pierce Seigne on 5/19/26.
//

import SwiftUI

struct SyllabusSection: Identifiable {
    let id: String
    let title: String
    let icon: String

    static let all: [SyllabusSection] = [
        SyllabusSection(id: "Information", title: "Info", icon: "info.circle"),
        SyllabusSection(id: "Calendar", title: "Calendar", icon: "calendar"),
        SyllabusSection(id: "Staff", title: "Staff", icon: "person.2.fill"),
        SyllabusSection(id: "Grading", title: "Grading", icon: "chart.line.uptrend.xyaxis"),
        SyllabusSection(id: "More", title: "More", icon: "ellipsis.circle.fill")
    ]

    static func section(for id: String) -> SyllabusSection {
        all.first { $0.id == id } ?? all[0]
    }
}

struct Navigator: View {
    
    let syllabus: Syllabus
    @Binding var selectedTabTitle: String
    
    var body: some View {
        Group {
            switch selectedTabTitle {
            case "Information":
                InformationView(syllabus: syllabus)
            case "Calendar":
                CalendarView(syllabus: syllabus)
            case "Staff":
                StaffView(syllabus: syllabus)
            case "Grading":
                GradingView(syllabus: syllabus)
            case "More":
                MoreView(syllabus: syllabus)
            default:
                InformationView(syllabus: syllabus)
            }
        }
    }
}

struct SyllabusSectionChips: View {
    @Binding var selectedTabTitle: String
    let accentColor: Color
    @State private var animatedSectionID: String?

    private let chipColumns = [
        GridItem(.flexible(), spacing: 7),
        GridItem(.flexible(), spacing: 7),
        GridItem(.flexible(), spacing: 7)
    ]

    var body: some View {
        LazyVGrid(columns: chipColumns, alignment: .center, spacing: 7) {
            ForEach(SyllabusSection.all) { section in
                sectionButton(section)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 7)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    private func sectionButton(_ section: SyllabusSection) -> some View {
        let isSelected = selectedTabTitle == section.id
        let isAnimating = animatedSectionID == section.id

        return Button {
            selectedTabTitle = section.id
            animateIcon(for: section.id)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: section.icon)
                    .scaleEffect(
                        x: iconScaleX(for: section.id, isAnimating: isAnimating),
                        y: iconScaleY(for: section.id, isAnimating: isAnimating)
                    )
                    .rotationEffect(.degrees(iconRotation(for: section.id, isAnimating: isAnimating)))
                    .offset(y: iconYOffset(for: section.id, isAnimating: isAnimating))
                    .animation(iconAnimation(for: section.id), value: isAnimating)

                Text(section.title)
            }
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.70)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(LiquidGlassChipButtonStyle(isSelected: isSelected, accentColor: accentColor))
    }

    private func animateIcon(for sectionID: String) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()

        animatedSectionID = nil
        DispatchQueue.main.async {
            animatedSectionID = sectionID
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            if animatedSectionID == sectionID {
                animatedSectionID = nil
            }
        }
    }

    private func iconScaleX(for sectionID: String, isAnimating: Bool) -> CGFloat {
        guard isAnimating else { return 1 }

        switch sectionID {
        case "Calendar":
            return 1.06
        case "Staff":
            return 1.24
        case "Grading":
            return 0.92
        case "More":
            return 1.12
        default:
            return 1.18
        }
    }

    private func iconScaleY(for sectionID: String, isAnimating: Bool) -> CGFloat {
        guard isAnimating else { return 1 }

        switch sectionID {
        case "Staff":
            return 1.08
        case "Grading":
            return 1.32
        case "Calendar":
            return 1.06
        default:
            return 1.18
        }
    }

    private func iconRotation(for sectionID: String, isAnimating: Bool) -> Double {
        guard isAnimating else { return 0 }

        switch sectionID {
        case "Calendar":
            return 4
        case "Information":
            return -12
        case "More":
            return 90
        case "Staff":
            return 7
        default:
            return 0
        }
    }

    private func iconYOffset(for sectionID: String, isAnimating: Bool) -> CGFloat {
        guard isAnimating else { return 0 }

        switch sectionID {
        case "Calendar":
            return -1
        case "Grading":
            return -2
        default:
            return 0
        }
    }

    private func iconAnimation(for sectionID: String) -> Animation {
        switch sectionID {
        case "Calendar":
            return .easeOut(duration: 0.18)
        case "More":
            return .spring(response: 0.24, dampingFraction: 0.58)
        case "Grading":
            return .spring(response: 0.22, dampingFraction: 0.48)
        default:
            return .bouncy(duration: 0.26, extraBounce: 0.38)
        }
    }
}

private struct LiquidGlassChipButtonStyle: ButtonStyle {
    let isSelected: Bool
    let accentColor: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background {
                if configuration.isPressed {
                    Capsule(style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay {
                            Capsule(style: .continuous)
                                .fill(accentColor.opacity(isSelected ? 0.42 : 0.16))
                        }
                } else {
                    Capsule(style: .continuous)
                        .fill(isSelected ? accentColor : AppTheme.cardBackground)
                }
            }
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.snappy(duration: 0.16), value: configuration.isPressed)
    }
}

private struct CenteredChipFlowLayout: Layout {
    var horizontalSpacing: CGFloat
    var verticalSpacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? 0
        let rows = arrangedRows(for: subviews, maxWidth: maxWidth)
        let height = rows.reduce(0) { partial, row in
            partial + row.height
        } + CGFloat(max(rows.count - 1, 0)) * verticalSpacing

        let width = rows.map(\.width).max() ?? 0
        return CGSize(width: maxWidth > 0 ? maxWidth : width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = arrangedRows(for: subviews, maxWidth: bounds.width)
        var y = bounds.minY

        for row in rows {
            var x = bounds.minX + max((bounds.width - row.width) / 2, 0)

            for item in row.items {
                let size = item.size
                subviews[item.index].place(
                    at: CGPoint(x: x, y: y + (row.height - size.height) / 2),
                    proposal: ProposedViewSize(size)
                )
                x += size.width + horizontalSpacing
            }

            y += row.height + verticalSpacing
        }
    }

    private func arrangedRows(for subviews: Subviews, maxWidth: CGFloat) -> [ChipFlowRow] {
        var rows: [ChipFlowRow] = []
        var currentItems: [ChipFlowItem] = []
        var currentWidth: CGFloat = 0
        var currentHeight: CGFloat = 0

        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let nextWidth = currentItems.isEmpty ? size.width : currentWidth + horizontalSpacing + size.width

            if !currentItems.isEmpty, maxWidth > 0, nextWidth > maxWidth {
                rows.append(ChipFlowRow(items: currentItems, width: currentWidth, height: currentHeight))
                currentItems = [ChipFlowItem(index: index, size: size)]
                currentWidth = size.width
                currentHeight = size.height
            } else {
                currentItems.append(ChipFlowItem(index: index, size: size))
                currentWidth = nextWidth
                currentHeight = max(currentHeight, size.height)
            }
        }

        if !currentItems.isEmpty {
            rows.append(ChipFlowRow(items: currentItems, width: currentWidth, height: currentHeight))
        }

        return rows
    }
}

private struct ChipFlowRow {
    let items: [ChipFlowItem]
    let width: CGFloat
    let height: CGFloat
}

private struct ChipFlowItem {
    let index: Int
    let size: CGSize
}

#if DEBUG
struct Navigator_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            if let csSyllabus = loadLocalSyllabus(named: "cs571") {
                Navigator(syllabus: csSyllabus, selectedTabTitle: .constant("Information"))
                    .previewDisplayName("CS")
            }

            if let economicsSyllabus = loadLocalSyllabus(named: "econ") {
                Navigator(syllabus: economicsSyllabus, selectedTabTitle: .constant("Information"))
                    .previewDisplayName("Economics")
            }
        }
    }
}
#endif
