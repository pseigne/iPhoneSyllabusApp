//
//  GradingView.swift
//  iPhoneSyllabus
//
//  Created by Pierce Seigne on 5/19/26.
//

import SwiftUI

struct GradingView: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let syllabus: Syllabus
    @State private var isShowingWhatIfCalculator = false

    private var latePolicySummary: String? {
        if let policy = syllabus.policies?.first(where: { policy in
            let name = policy.policyName?.lowercased() ?? ""
            let summary = policy.summary?.lowercased() ?? ""
            return name.contains("late") || summary.contains("late")
        }), let summary = policy.summary, !summary.isEmpty {
            return summary
        }

        let penalties = syllabus.importantDates?
            .compactMap(\.latePolicyPenalty)
            .filter { !$0.isEmpty } ?? []

        guard !penalties.isEmpty else {
            return nil
        }

        return Array(Set(penalties)).sorted().joined(separator: " • ")
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let latePolicySummary {
                    LatePolicyBanner(summary: latePolicySummary)
                }

                if let makeup = syllabus.gradeMakeup, !makeup.isEmpty {
                    GradeBreakdownView(makeup: makeup)

                    Button {
                        isShowingWhatIfCalculator = true
                    } label: {
                        Label("Calculate What-If Grade", systemImage: "function")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(pageAccentColor)
                }

                if let cutoffs = syllabus.gradeCutoffs, !cutoffs.isEmpty {
                    GradeScaleView(cutoffs: cutoffs)
                }

                if (syllabus.gradeMakeup?.isEmpty ?? true) && (syllabus.gradeCutoffs?.isEmpty ?? true) {
                    ContentUnavailableView(
                        "No Grading",
                        systemImage: "chart.pie",
                        description: Text("This syllabus does not include grading details.")
                    )
                    .padding(.top, 40)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 16)
        }
        .background(AppTheme.screenBackground)
        .sheet(isPresented: $isShowingWhatIfCalculator) {
            NavigationStack {
                WhatIfCalcView(syllabus: syllabus)
                    .navigationTitle("What-If Grade")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Done") {
                                isShowingWhatIfCalculator = false
                            }
                        }
                    }
            }
        }
    }
}

private struct LatePolicyBanner: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let summary: String
    @State private var isExpanded = false

    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.snappy(duration: 0.2)) {
                isExpanded.toggle()
            }
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "clock.badge.exclamationmark.fill")
                    .font(.callout.weight(.bold))
                    .foregroundStyle(pageAccentColor)
                    .frame(width: 22, height: 22)

                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 8) {
                        Text("Late Policy")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.primary)

                        Spacer(minLength: 0)

                        ExpansionIndicator(isExpanded: isExpanded)
                    }

                    Text(displayedSummary)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.leading)
                }
            }
            .padding(15)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(AppTheme.cardBackground)
                    .overlay(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(pageAccentColor)
                            .frame(width: 5)
                    }
            }
            .pressableCardShadow(radius: 14, x: 0, y: 7)
            .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Late Policy")
        .accessibilityHint(isExpanded ? "Tap to collapse" : "Tap to expand")
    }

    private var displayedSummary: String {
        isExpanded ? summary : collapsedSummary
    }

    private var collapsedSummary: String {
        let trimmed = summary.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let sentenceEnd = trimmed.firstIndex(where: { ".!?".contains($0) }) else {
            return trimmed
        }

        let firstSentence = String(trimmed[...sentenceEnd]).trimmingCharacters(in: .whitespacesAndNewlines)
        return firstSentence == trimmed ? firstSentence : "\(firstSentence) ..."
    }
}
