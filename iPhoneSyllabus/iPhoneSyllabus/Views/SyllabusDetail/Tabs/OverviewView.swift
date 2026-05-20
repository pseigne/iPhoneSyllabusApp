//
//  OverviewView.swift
//  iPhoneSyllabus
//
//  Created by Pierce Seigne on 5/19/26.
//

import SwiftUI
import Foundation
import UIKit

struct InformationView: View {
    let syllabus: Syllabus

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                header

                if !metadataItems.isEmpty || displayedExpectedHours != nil {
                    OverviewAtAGlanceWidget(items: metadataItems, expectedHours: displayedExpectedHours)
                }

                if let description = displayedDescription {
                    OverviewPreviewNavigationCard(
                        title: "Course Description",
                        icon: "doc.text",
                        text: description,
                        showsTextPreview: true
                    )
                }

                if let outcomes = displayedLearningOutcomes {
                    OverviewPreviewNavigationCard(
                        title: "Learning Outcomes",
                        icon: "checkmark.seal",
                        text: outcomes,
                        showsTextPreview: false
                    )
                }

                if let whatToLearn = displayedWhatYouWillLearn {
                    OverviewPreviewNavigationCard(
                        title: "What You Will Learn",
                        icon: "brain.head.profile",
                        text: whatToLearn,
                        showsTextPreview: false
                    )
                }

                if let notes = displayedAdditionalNotes {
                    OverviewPreviewNavigationCard(
                        title: "Notes",
                        icon: "note.text",
                        text: notes,
                        showsTextPreview: false
                    )
                }

                if hasNoOverviewContent {
                    ContentUnavailableView(
                        "No Overview",
                        systemImage: "doc.text",
                        description: Text("This syllabus does not include overview details.")
                    )
                    .padding(.top, 40)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 14)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.screenBackground)
    }

    private var header: some View {
        CompactCourseHeaderView(syllabus: syllabus)
    }

    private var metadataItems: [OverviewMetric] {
        var items: [OverviewMetric] = []

        if let credits = syllabus.credits, !credits.isEmpty {
            items.append(OverviewMetric(title: "Credits", value: creditsText(credits), icon: "graduationcap"))
        }

        if let staffCount = syllabus.staff?.count, staffCount > 0 {
            items.append(OverviewMetric(title: "Staff", value: "\(staffCount)", icon: "person.2"))
        }

        if let dateCount = syllabus.importantDates?.count, dateCount > 0 {
            items.append(OverviewMetric(title: "Dates", value: "\(dateCount)", icon: "calendar.badge.clock"))
        }

        return items
    }

    private func creditsText(_ credits: String) -> String {
        credits.localizedCaseInsensitiveContains("credit") ? credits : "\(credits) Credits"
    }

    private var displayedDescription: String? {
        uniqueText(syllabus.courseDescription)
    }

    private var displayedLearningOutcomes: String? {
        uniqueText(syllabus.learningOutcomes, excluding: [displayedDescription])
    }

    private var displayedWhatYouWillLearn: String? {
        uniqueText(syllabus.whatYouWillLearn, excluding: [displayedDescription, displayedLearningOutcomes])
    }

    private var displayedExpectedHours: String? {
        uniqueText(syllabus.expectedHoursPerWeek, excluding: [displayedDescription, displayedLearningOutcomes, displayedWhatYouWillLearn])
    }

    private var displayedAdditionalNotes: String? {
        uniqueText(syllabus.additionalNotes, excluding: [displayedDescription, displayedLearningOutcomes, displayedWhatYouWillLearn, displayedExpectedHours])
    }

    private var hasNoOverviewContent: Bool {
        displayedDescription == nil &&
        displayedLearningOutcomes == nil &&
        displayedWhatYouWillLearn == nil &&
        displayedExpectedHours == nil &&
        displayedAdditionalNotes == nil
    }

    private func uniqueText(_ text: String?, excluding existingTexts: [String?] = []) -> String? {
        guard let trimmed = text?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else {
            return nil
        }

        let normalizedText = normalized(trimmed)
        let isDuplicate = existingTexts.compactMap { $0 }.contains { existingText in
            normalized(existingText) == normalizedText
        }

        return isDuplicate ? nil : trimmed
    }

    private func normalized(_ text: String) -> String {
        text
            .lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}

private struct OverviewMetric: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let icon: String
}

private struct OverviewAtAGlanceWidget: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let items: [OverviewMetric]
    let expectedHours: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("At a Glance")
                .font(.headline.weight(.semibold))
                .foregroundStyle(.primary)

            if !items.isEmpty {
                HStack(alignment: .top, spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                        OverviewMetricView(item: item)
                            .frame(maxWidth: .infinity)

                        if index < items.count - 1 {
                            Rectangle()
                                .fill(.separator.opacity(0.55))
                                .frame(width: 1)
                                .padding(.vertical, 6)
                        }
                    }
                }
            }

            if let expectedHours {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "clock")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(pageAccentColor)
                        .frame(width: 22, height: 22)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Expected Hours")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)

                        Text(expectedHours)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 0)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.tileBackground)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .pressableCardShadow(radius: 12, x: 0, y: 6)
    }
}

private struct OverviewMetricView: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let item: OverviewMetric

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: item.icon)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(pageAccentColor)
                .frame(width: 32, height: 32)
                .background(pageAccentColor.opacity(0.10))
                .clipShape(Circle())

            Text(item.value)
                .font(.headline.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.62)

            Text(item.title)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
    }
}

private struct OverviewSection<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content

    var body: some View {
        CollapsibleSection(title: title, icon: icon) {
            content
        }
    }
}

private struct OverviewPreviewNavigationCard: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    @State private var isExpanded = false
    let title: String
    let icon: String
    let text: String
    var showsTextPreview = true

    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.snappy(duration: 0.22)) {
                isExpanded.toggle()
            }
        } label: {
            cardContent
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                UIPasteboard.general.string = text
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            } label: {
                Label("Copy", systemImage: "doc.on.doc")
            }
        } preview: {
            OverviewExpandedTextView(title: title, icon: icon, text: text)
                .frame(width: 340, height: 430)
        }
        .accessibilityLabel("\(title). Tap to \(isExpanded ? "collapse" : "expand"), or press and hold to preview.")
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.callout.weight(.bold))
                    .foregroundStyle(pageAccentColor)
                    .frame(width: 22, height: 22)

                Text(title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)

                Spacer(minLength: 0)

                ExpansionIndicator(isExpanded: isExpanded)
            }

            if isExpanded {
                Text(text)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            } else if showsTextPreview {
                Text(text)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .lineSpacing(3)
                    .lineLimit(1)
                    .multilineTextAlignment(.leading)

                Text("Read more")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(pageAccentColor)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .pressableCardShadow(radius: 14, x: 0, y: 7)
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

private struct OverviewExpandedTextView: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let title: String
    let icon: String
    let text: String

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    Image(systemName: icon)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(pageAccentColor)
                        .frame(width: 24, height: 24)

                    Text(title)
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)
                }

                Text(text)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .pressableCardShadow(radius: 14, x: 0, y: 7)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 18)
        }
        .background(AppTheme.screenBackground)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct OverviewBulletList: View {
    let text: String

    private var items: [String] {
        text
            .components(separatedBy: .newlines)
            .map { line in
                line
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .trimmingCharacters(in: CharacterSet(charactersIn: "-•"))
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            }
            .filter { !$0.isEmpty }
    }

    var body: some View {
        if items.count > 1 {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(items, id: \.self) { item in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(.green)
                            .padding(.top, 2)

                        Text(item)
                            .font(.body)
                            .foregroundStyle(.primary)
                            .lineSpacing(2)
                    }
                }
            }

        } else {
            Text(text)
                .font(.body)
                .foregroundStyle(.primary)
                .lineSpacing(3)
        }
        }
}

#if DEBUG
struct InformationView_Previews: PreviewProvider {
    static var previews: some View {
        if let mockSyllabus = loadLocalSyllabus(named: "cs571") {
            InformationView(syllabus: mockSyllabus)
                .previewDisplayName("CS571 Information")
        } else {
            Text("Could not load mock data.")
        }
    }
}
#endif
