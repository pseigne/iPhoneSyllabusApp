import SwiftUI
import UIKit

struct SyllabusHeroView: View {
    let syllabus: Syllabus

    var body: some View {
        CompactCourseHeaderView(syllabus: syllabus)
    }
}

struct CompactCourseHeaderView: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let syllabus: Syllabus

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "graduationcap.fill")
                    .font(.callout.weight(.bold))
                    .foregroundStyle(pageAccentColor)
                    .frame(width: 22, height: 22)

                VStack(alignment: .leading, spacing: 5) {
                    Text(syllabus.courseCode ?? "Course")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(pageAccentColor)
                        .textCase(.uppercase)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    Text(syllabus.courseTitle ?? "Untitled Course")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    if let term = syllabus.termText, !term.isEmpty {
                        Text(term)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }

                    if let school = syllabus.universityName, !school.isEmpty {
                        Text(school)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.primary)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .pressableCardShadow(radius: 12, x: 0, y: 6)
    }

}

struct SyllabusMetricGrid: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let metrics: [SyllabusMetric]

    var body: some View {
        if !metrics.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "list.bullet.rectangle")
                        .font(.callout.weight(.bold))
                        .foregroundStyle(pageAccentColor)
                        .frame(width: 20, height: 20)

                    Text("Details")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.primary)

                    Spacer(minLength: 0)
                }

                metricGrid(metrics: metrics)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    private func metricGrid(metrics: [SyllabusMetric]) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 6)], spacing: 6) {
            ForEach(metrics) { metric in
                HStack(spacing: 6) {
                    Image(systemName: metric.icon)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(metric.tint)
                        .frame(width: 20, height: 20)
                        .background(metric.tint.opacity(0.10))
                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

                    VStack(alignment: .leading, spacing: 0) {
                        Text(metric.title)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)

                        Text(metric.value)
                            .font(.caption.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }

                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.tileBackground)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            }
        }
    }
}

struct SyllabusMetric: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let icon: String
    var tint: Color = AppTheme.selectedBlue
}

struct PrimaryContactsView: View {
    let staff: [Staff]

    private var primaryContacts: [Staff] {
        staff.filter { $0.isPrimaryContact }
    }

    var body: some View {
        if !primaryContacts.isEmpty {
            CardView(title: "Primary Contacts", icon: "person.crop.circle.badge.checkmark") {
                VStack(spacing: 10) {
                    ForEach(primaryContacts) { person in
                        ContactSummaryCard(person: person)
                    }
                }
            }
        }
    }
}

struct ContactSummaryCard: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let person: Staff

    var body: some View {
        HStack(spacing: 10) {
            ContactAvatar(name: person.name, role: person.role)

            VStack(alignment: .leading, spacing: 2) {
                Text(person.name ?? "Name Unknown")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)

                Text(person.role ?? "Staff")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 6)

            HStack(spacing: 6) {
                if person.email?.isEmpty == false {
                    Image(systemName: "envelope.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(pageAccentColor)
                        .frame(width: 26, height: 26)
                        .background(pageAccentColor.opacity(0.12))
                        .clipShape(Circle())
                }

                if person.officeHours?.isEmpty == false {
                    Image(systemName: "clock.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.orange)
                        .frame(width: 26, height: 26)
                        .background(Color.orange.opacity(0.12))
                        .clipShape(Circle())
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .pressableCardShadow(radius: 8, x: 0, y: 4)
    }
}

struct ContactAvatar: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let name: String?
    let role: String?

    private var initials: String {
        let parts = (name ?? "Staff").split(separator: " ").prefix(2)
        let letters = parts.compactMap { $0.first }.map(String.init).joined()
        return letters.isEmpty ? "S" : letters.uppercased()
    }

    var body: some View {
        Text(initials)
            .font(.headline)
            .fontWeight(.bold)
            .foregroundStyle(.white)
            .frame(width: 38, height: 38)
            .background(roleSymbolColor)
            .clipShape(Circle())
    }

    private var roleSymbolColor: Color {
        role?.lowercased().contains("ta") == true ? .teal : pageAccentColor
    }
}

struct ImportantDatesView: View {
    let dates: [ImportantDate]
    var limit: Int?
    var onAddDate: ((ImportantDate) -> Void)?

    private var visibleDates: [ImportantDate] {
        let sorted = dates.sorted { ($0.dateIso ?? "") < ($1.dateIso ?? "") }
        if let limit {
            return Array(sorted.prefix(limit))
        }
        return sorted
    }

    var body: some View {
        if !visibleDates.isEmpty {
            CardView(title: "Important Dates", icon: "calendar.badge.clock") {
                ForEach(visibleDates) { date in
                    ImportantDateRow(date: date, onAddDate: onAddDate)
                    Divider()
                }
            }
        }
    }
}

struct ImportantDateRow: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    @State private var isExpanded = false
    let date: ImportantDate
    var onAddDate: ((ImportantDate) -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                withAnimation(.snappy(duration: 0.22)) {
                    isExpanded.toggle()
                }
            } label: {
            HStack(alignment: .center, spacing: 12) {
                Text(date.event ?? "Event")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)

                ExpansionIndicator(isExpanded: isExpanded)
            }
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(alignment: .leading, spacing: 10) {
                    ImportantDateInlineField(title: "Date", value: date.dateIso)
                    ImportantDateInlineField(title: "Type", value: date.isDeadline == true ? "Deadline" : "Important Date")

                    if let grace = date.gracePeriodHours {
                        ImportantDateInlineField(title: "Grace Period", value: "\(grace) hour\(grace == 1 ? "" : "s")")
                    }

                    ImportantDateInlineField(title: "Late Policy", value: date.latePolicyPenalty)

                    if let onAddDate {
                        Button {
                            onAddDate(date)
                        } label: {
                            Label("Add to Calendar", systemImage: "calendar.badge.plus")
                                .font(.subheadline.weight(.bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 11)
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.white)
                        .background(pageAccentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
            }
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}

private struct ImportantDateInlineField: View {
    let title: String
    let value: String?

    var body: some View {
        if let value, !value.isEmpty {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct ImportantDateDetailView: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let date: ImportantDate
    var onAddDate: ((ImportantDate) -> Void)?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 12) {
                    Image(systemName: date.isDeadline == true ? "exclamationmark.circle.fill" : "calendar")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(date.isDeadline == true ? .red : pageAccentColor)
                        .frame(width: 24, height: 24)

                    Text(date.event ?? "Important Date")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                ImportantDateDetailField(title: "Date", value: date.dateIso)
                ImportantDateDetailField(title: "Type", value: date.isDeadline == true ? "Deadline" : "Important Date")

                if let grace = date.gracePeriodHours {
                    ImportantDateDetailField(title: "Grace Period", value: "\(grace) hour\(grace == 1 ? "" : "s")")
                }

                ImportantDateDetailField(title: "Late Policy", value: date.latePolicyPenalty)

                if let onAddDate {
                    Button {
                        onAddDate(date)
                    } label: {
                        Label("Add to Calendar", systemImage: "calendar.badge.plus")
                            .font(.headline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.white)
                    .background(pageAccentColor)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 18)
        }
        .background(AppTheme.screenBackground)
        .navigationTitle("Date")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct ImportantDateDetailField: View {
    let title: String
    let value: String?

    var body: some View {
        if let value, !value.isEmpty {
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                Text(value)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .pressableCardShadow(radius: 8, x: 0, y: 4)
        }
    }
}

struct CalendarAddButton: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 26, height: 26)
                .background(pageAccentColor)
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add to calendar")
    }
}

struct GradeScaleView: View {
    let cutoffs: [GradeCutoff]
    var showsRows = true

    var body: some View {
        if !cutoffs.isEmpty {
            CollapsibleSection(
                title: "Grading Scale",
                icon: "ruler",
                collapsedContent: AnyView(GradeScaleVisualization(cutoffs: cutoffs, showsScale: false))
            ) {
                GradeScaleVisualization(cutoffs: cutoffs, showsScale: showsRows)
            }
        }
    }
}

struct GradeBreakdownView: View {
    let makeup: [GradeMakeup]

    var body: some View {
        if !makeup.isEmpty {
            CardView(title: "Grade Breakdown", icon: "chart.pie") {
                GradeBreakdownPieChart(makeup: makeup)
            }
        }
    }
}

struct GradeBreakdownPieChart: View {
    let makeup: [GradeMakeup]
    @State private var selectedSegmentID: UUID?
    @State private var lastHapticSegmentID: UUID?
    @State private var touchLocation: CGPoint?

    private let chartSize: CGFloat = 270
    private let centerCutoutSize: CGFloat = 108

    private var segments: [GradeBreakdownSegment] {
        let validItems = makeup.compactMap { item -> (id: UUID, category: String, weight: Double)? in
            guard let weight = item.weightPercentage, weight > 0 else {
                return nil
            }
            return (item.id, item.assignmentCategory ?? "Category", weight)
        }

        let totalWeight = validItems.reduce(0) { $0 + $1.weight }
        var start = -90.0

        return validItems.enumerated().map { index, item in
            let sweep = totalWeight > 0 ? (item.weight / totalWeight) * 360 : 0
            defer { start += sweep }
            return GradeBreakdownSegment(
                id: item.id,
                category: item.category,
                weight: item.weight,
                color: GradeCategoryColor.color(at: index),
                startAngle: start,
                endAngle: start + sweep
            )
        }
    }

    private var selectedSegment: GradeBreakdownSegment? {
        segments.first { $0.id == selectedSegmentID }
    }

    var body: some View {
        VStack(spacing: 14) {
            GeometryReader { geometry in
                let side = min(geometry.size.width, chartSize)
                let center = CGPoint(x: geometry.size.width / 2, y: side / 2)
                let outerRadius = side / 2
                let innerRadius = centerCutoutSize / 2

                ZStack {
                    ZStack {
                        ForEach(segments) { segment in
                            PieSliceShape(startAngle: .degrees(segment.startAngle), endAngle: .degrees(segment.endAngle))
                                .fill(segment.color)
                                .overlay {
                                    if selectedSegmentID == segment.id {
                                        PieSliceShape(startAngle: .degrees(segment.startAngle), endAngle: .degrees(segment.endAngle))
                                            .stroke(Color.white, lineWidth: 4)
                                    }
                                }
                                .opacity(selectedSegmentID == nil || selectedSegmentID == segment.id ? 1 : 0.52)
                        }
                    }
                    .frame(width: side, height: side)

                    Circle()
                        .fill(AppTheme.cardBackground)
                        .frame(width: centerCutoutSize, height: centerCutoutSize)

                    VStack(spacing: 3) {
                        Text(selectedSegment?.weightText ?? "Grade")
                            .font(selectedSegment == nil ? .headline : .title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)

                        Text(selectedSegment?.category ?? "Breakdown")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .minimumScaleFactor(0.75)
                    }
                    .padding(.horizontal, 6)

                    if let selectedSegment, let touchLocation {
                        FloatingPieSelectionLabel(segment: selectedSegment)
                            .position(
                                x: clampedLabelX(touchLocation.x, width: geometry.size.width),
                                y: max(22, touchLocation.y - 42)
                            )
                            .transition(.scale(scale: 0.92).combined(with: .opacity))
                            .allowsHitTesting(false)
                    }
                }
                .frame(width: geometry.size.width, height: side)
                .contentShape(Circle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            updateSelection(
                                at: value.location,
                                center: center,
                                innerRadius: innerRadius,
                                outerRadius: outerRadius
                            )
                        }
                        .onEnded { _ in
                            selectedSegmentID = nil
                            lastHapticSegmentID = nil
                            touchLocation = nil
                        }
                )
                .animation(.snappy(duration: 0.14), value: selectedSegmentID)
            }
            .frame(height: chartSize)

            VStack(alignment: .leading, spacing: 8) {
                ForEach(segments) { segment in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(segment.color)
                            .frame(width: 9, height: 9)

                        Text(segment.category)
                            .font(.caption)
                            .lineLimit(1)
                            .foregroundStyle(.primary)

                        Spacer(minLength: 0)

                        Text(segment.weightText)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(.secondary)
                    }
                    .opacity(selectedSegmentID == nil || selectedSegmentID == segment.id ? 1 : 0.45)
                }
            }
            .padding(12)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .pressableCardShadow(radius: 9, x: 0, y: 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Interactive grade breakdown pie chart")
    }

    private func updateSelection(at location: CGPoint, center: CGPoint, innerRadius: CGFloat, outerRadius: CGFloat) {
        let dx = location.x - center.x
        let dy = location.y - center.y
        let distance = sqrt((dx * dx) + (dy * dy))

        guard distance >= innerRadius, distance <= outerRadius else {
            selectedSegmentID = nil
            touchLocation = nil
            return
        }

        touchLocation = location
        let degrees = atan2(dy, dx) * 180 / .pi
        let normalizedAngle = normalizeAngle(degrees + 90)
        let newSegment = segments.first { $0.contains(normalizedAngle: normalizedAngle) }

        guard selectedSegmentID != newSegment?.id else {
            return
        }

        selectedSegmentID = newSegment?.id

        if let newSegment, lastHapticSegmentID != newSegment.id {
            UISelectionFeedbackGenerator().selectionChanged()
            lastHapticSegmentID = newSegment.id
        }
    }

    private func normalizeAngle(_ angle: Double) -> Double {
        let remainder = angle.truncatingRemainder(dividingBy: 360)
        return remainder >= 0 ? remainder : remainder + 360
    }

    private func clampedLabelX(_ x: CGFloat, width: CGFloat) -> CGFloat {
        min(max(x, 66), width - 66)
    }
}

private struct FloatingPieSelectionLabel: View {
    let segment: GradeBreakdownSegment

    var body: some View {
        Text(segment.category)
            .font(.caption.weight(.bold))
            .foregroundStyle(.white)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .padding(.horizontal, 11)
            .frame(height: 30)
            .background(segment.color)
            .clipShape(Capsule(style: .continuous))
    }
}

struct PieSliceShape: Shape {
    let startAngle: Angle
    let endAngle: Angle

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        var path = Path()
        path.move(to: center)
        path.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
        path.closeSubpath()
        return path
    }
}

struct GradeBreakdownSegment: Identifiable {
    let id: UUID
    let category: String
    let weight: Double
    let color: Color
    let startAngle: Double
    let endAngle: Double

    var weightText: String {
        String(format: "%.1f%%", weight)
    }

    func contains(normalizedAngle: Double) -> Bool {
        let start = normalized(startAngle + 90)
        let end = normalized(endAngle + 90)

        if start <= end {
            return normalizedAngle >= start && normalizedAngle < end
        }

        return normalizedAngle >= start || normalizedAngle < end
    }

    private func normalized(_ angle: Double) -> Double {
        let remainder = angle.truncatingRemainder(dividingBy: 360)
        return remainder >= 0 ? remainder : remainder + 360
    }
}

enum GradeCategoryColor {
    private static let palette: [Color] = [
        Color(red: 0.00, green: 0.48, blue: 1.00),
        Color(red: 1.00, green: 0.18, blue: 0.22),
        Color(red: 0.00, green: 0.70, blue: 0.28),
        Color(red: 1.00, green: 0.58, blue: 0.00),
        Color(red: 0.58, green: 0.18, blue: 1.00),
        Color(red: 0.00, green: 0.78, blue: 0.86),
        Color(red: 1.00, green: 0.00, blue: 0.55),
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(red: 0.82, green: 0.84, blue: 0.90, alpha: 1)
                : UIColor(red: 0.12, green: 0.12, blue: 0.16, alpha: 1)
        })
    ]

    static func color(at index: Int) -> Color {
        palette[index % palette.count]
    }
}

struct GradeScaleVisualization: View {
    let cutoffs: [GradeCutoff]
    var showsScale = true
    @State private var selectedSegmentID: UUID?
    @State private var lastHapticSegmentID: UUID?
    @State private var touchLocation: CGPoint?

    private var segments: [GradeScaleSegment] {
        cutoffs.compactMap { cutoff in
            guard let letterGrade = cutoff.letterGrade else {
                return nil
            }

            let start = min(max(cutoff.minPercent ?? 0, 0), 100)
            let end = min(max(cutoff.maxPercent ?? 100, 0), 100)

            guard end > start else {
                return nil
            }

            return GradeScaleSegment(id: cutoff.id, letterGrade: letterGrade, start: start, end: end)
        }
        .sorted { $0.start < $1.start }
    }

    private var selectedSegment: GradeScaleSegment? {
        segments.first { $0.id == selectedSegmentID }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            GradeScaleBar(
                segments: segments,
                selectedSegmentID: selectedSegmentID,
                touchLocation: touchLocation,
                showsScale: showsScale,
                updateSelection: updateSelection,
                clearSelection: clearSelection
            )

            if showsScale {
                if let selectedSegment {
                    HStack(alignment: .center, spacing: 12) {
                        Text(selectedSegment.letterGrade)
                            .font(.system(size: 34, weight: .black, design: .rounded))
                            .foregroundStyle(selectedSegment.color)
                            .frame(width: 74, alignment: .leading)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(selectedSegment.rangeText)
                                .font(.headline.weight(.bold))
                                .foregroundStyle(.primary)

                            Text(selectedSegment.letterGrade)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 0)
                    }
                    .padding(12)
                    .background(AppTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .pressableCardShadow(radius: 9, x: 0, y: 4)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }

            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Interactive visual grading scale")
    }

    private func updateSelection(at location: CGPoint, height: CGFloat) {
        guard height > 0 else {
            selectedSegmentID = nil
            touchLocation = nil
            return
        }

        touchLocation = location
        let visibleSegments = segments.sorted { $0.end > $1.end }
        guard !visibleSegments.isEmpty else {
            selectedSegmentID = nil
            return
        }

        let rowHeight = height / CGFloat(visibleSegments.count)
        let index = min(max(Int(location.y / rowHeight), 0), visibleSegments.count - 1)
        let segment = visibleSegments[index]

        if selectedSegmentID != segment.id {
            selectedSegmentID = segment.id

            if lastHapticSegmentID != segment.id {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                lastHapticSegmentID = segment.id
            }
        }
    }

    private func clearSelection() {
        selectedSegmentID = nil
        lastHapticSegmentID = nil
        touchLocation = nil
    }
}

private struct GradeScaleBar: View {
    let segments: [GradeScaleSegment]
    let selectedSegmentID: UUID?
    let touchLocation: CGPoint?
    let showsScale: Bool
    let updateSelection: (CGPoint, CGFloat) -> Void
    let clearSelection: () -> Void

    private var displaySegments: [GradeScaleSegment] {
        segments.sorted { $0.end > $1.end }
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                VStack(spacing: 8) {
                    ForEach(displaySegments) { segment in
                        GradeScaleRow(
                            segment: segment,
                            isSelected: selectedSegmentID == segment.id,
                            isDimmed: selectedSegmentID != nil && selectedSegmentID != segment.id,
                            showsRange: showsScale
                        )
                    }
                }
                .padding(8)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .pressableCardShadow(radius: 9, x: 0, y: 4)
                .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            updateSelection(value.location, geometry.size.height)
                        }
                        .onEnded { _ in
                            clearSelection()
                        }
                )

                if let selectedSegment = displaySegments.first(where: { $0.id == selectedSegmentID }), let touchLocation {
                    FloatingGradeScaleSelectionLabel(segment: selectedSegment)
                        .position(
                            x: min(max(touchLocation.x, 84), geometry.size.width - 84),
                            y: min(max(touchLocation.y - 28, 18), geometry.size.height - 18)
                        )
                        .transition(.scale(scale: 0.92).combined(with: .opacity))
                        .allowsHitTesting(false)
                }
            }
        }
        .frame(height: showsScale ? gradeScaleHeight : compactGradeScaleHeight)
        .animation(.snappy(duration: 0.14), value: selectedSegmentID)
    }

    private var gradeScaleHeight: CGFloat {
        CGFloat(displaySegments.count) * 58 + CGFloat(max(displaySegments.count - 1, 0)) * 8 + 16
    }

    private var compactGradeScaleHeight: CGFloat {
        CGFloat(displaySegments.count) * 42 + CGFloat(max(displaySegments.count - 1, 0)) * 6 + 14
    }
}

private struct GradeScaleRow: View {
    let segment: GradeScaleSegment
    let isSelected: Bool
    let isDimmed: Bool
    let showsRange: Bool

    var body: some View {
        HStack(spacing: 14) {
            Text(segment.letterGrade)
                .font(.system(size: showsRange ? 24 : 18, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: showsRange ? 58 : 46, alignment: .leading)
                .lineLimit(1)
                .minimumScaleFactor(0.62)

            if showsRange {
                VStack(alignment: .leading, spacing: 2) {
                    Text(segment.rangeText)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)

                    Text("Minimum \(segment.minimumText)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.78))
                }
            } else {
                Spacer(minLength: 0)
                Text(segment.shortRangeText)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white.opacity(0.86))
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, showsRange ? 16 : 12)
        .frame(height: showsRange ? 58 : 42)
        .background(segment.color)
        .clipShape(RoundedRectangle(cornerRadius: showsRange ? 18 : 14, style: .continuous))
        .overlay {
            if isSelected {
                RoundedRectangle(cornerRadius: showsRange ? 18 : 14, style: .continuous)
                    .stroke(Color.white, lineWidth: 3)
            }
        }
        .scaleEffect(isSelected ? 1.015 : 1)
        .opacity(isDimmed ? 0.38 : 1)
    }
}

private struct FloatingGradeScaleSelectionLabel: View {
    let segment: GradeScaleSegment

    var body: some View {
        Text("\(segment.letterGrade)  \(segment.rangeText)")
            .font(.caption.weight(.bold))
            .foregroundStyle(.white)
            .lineLimit(1)
            .minimumScaleFactor(0.72)
            .padding(.horizontal, 11)
            .frame(height: 30)
            .background(segment.color)
            .clipShape(Capsule(style: .continuous))
    }
}

struct GradeScaleSegment: Identifiable {
    let id: UUID
    let letterGrade: String
    let start: Double
    let end: Double

    var color: Color {
        GradeColor.color(for: start)
    }

    var startFraction: Double {
        start / 100
    }

    var fraction: Double {
        max((end - start) / 100, 0.01)
    }

    var displayHeight: CGFloat {
        max(CGFloat(fraction) * 360, 42)
    }

    func contains(_ percent: Double) -> Bool {
        percent >= start && percent <= end
    }

    var rangeText: String {
        String(format: "%.1f%% - %.1f%%", start, end)
    }

    var shortRangeText: String {
        String(format: "%.0f-%.0f", start, end)
    }

    var minimumText: String {
        String(format: "%.0f%%", start)
    }
}

enum GradeColor {
    static func color(for percentage: Double) -> Color {
        switch percentage {
        case 90...:
            return .green
        case 80..<90:
            return AppTheme.selectedBlue
        case 70..<80:
            return .orange
        default:
            return .red
        }
    }
}

extension Syllabus {
    var termText: String? {
        let season = semesterSeason ?? ""
        let year = semesterYear.map(String.init) ?? ""
        let term = "\(season) \(year)".trimmingCharacters(in: .whitespacesAndNewlines)
        return term.isEmpty ? nil : term
    }

    var overviewMetrics: [SyllabusMetric] {
        var metrics: [SyllabusMetric] = []

        if let credits, !credits.isEmpty {
            metrics.append(SyllabusMetric(title: "Credits", value: credits, icon: "graduationcap.fill", tint: AppTheme.selectedBlue))
        }

        if let termText {
            metrics.append(SyllabusMetric(title: "Term", value: termText, icon: "calendar", tint: .purple))
        }

        if let dateCount = importantDates?.count, dateCount > 0 {
            metrics.append(SyllabusMetric(title: "Dates", value: "\(dateCount)", icon: "calendar.badge.clock", tint: .orange))
        }

        return metrics
    }
}

extension Staff {
    var isPrimaryContact: Bool {
        let text = roleText
        return text.contains("professor") || text.contains("instructor") || text == "prof" || text.contains("lecturer")
    }

    var isTeachingAssistant: Bool {
        let text = roleText
        return text.contains("teaching assistant") || text.contains("ta") || text.contains("graduate assistant") || text.contains("assistant")
    }

    var roleText: String {
        (role ?? "").lowercased()
    }
}
