import SwiftUI

struct WhatIfCalcView: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let syllabus: Syllabus
    private let calculatorCardMaxWidth: CGFloat = 360
    
    // A dictionary to hold user input for each assignment category
    @State private var scores: [String: Double] = [:]
    
    // Computed property that updates whenever the sliders are moved
    var projectedGrade: Double {
        guard let makeup = syllabus.gradeMakeup else { return 0.0 }
        var total = 0.0
        
        for item in makeup {
            if let category = item.assignmentCategory, let weight = item.weightPercentage {
                // If the user hasn't touched the slider, default to 100%
                let userScore = scores[category] ?? 100.0
                total += (userScore / 100.0) * weight
            }
        }
        return total
    }

    var projectedLetterGrade: String {
        guard let cutoffs = syllabus.gradeCutoffs, !cutoffs.isEmpty else {
            return fallbackLetterGrade(for: projectedGrade)
        }

        if let matchingCutoff = cutoffs.first(where: { cutoff in
            let minPercent = cutoff.minPercent ?? 0
            let maxPercent = cutoff.maxPercent ?? 100
            return projectedGrade >= minPercent && projectedGrade <= maxPercent
        }) {
            return matchingCutoff.letterGrade ?? fallbackLetterGrade(for: projectedGrade)
        }

        return fallbackLetterGrade(for: projectedGrade)
    }
    
    var body: some View {
        Group {
            if let makeup = syllabus.gradeMakeup, !makeup.isEmpty {
                VStack(spacing: 0) {
                    projectedGradeTile
                        .frame(maxWidth: calculatorCardMaxWidth)
                        .padding(.horizontal, 12)
                        .padding(.top)
                        .padding(.bottom, 10)
                        .frame(maxWidth: .infinity)
                        .background(AppTheme.screenBackground)
                        .zIndex(1)

                    ScrollView {
                        CardView(title: "Adjust Scores", icon: "slider.horizontal.3") {
                            ForEach(makeup) { item in
                                if let category = item.assignmentCategory, let weight = item.weightPercentage {
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack {
                                            Text(category)
                                                .font(.subheadline)
                                                .bold()
                                            Spacer()
                                            Text("\(scores[category] ?? 100.0, specifier: "%.0f")%")
                                                .font(.subheadline)
                                        }

                                        Slider(
                                            // Create a custom Binding to dictionary state
                                            value: Binding(
                                                get: { self.scores[category] ?? 100.0 },
                                                set: { self.scores[category] = $0 }
                                            ),
                                            in: 0...100,
                                            step: 1
                                        )

                                        Text("Weight: \(weight, specifier: "%.1f")%")
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                    }
                                    .padding(.vertical, 8)
                                    Divider()
                                }
                            }
                        }
                        .frame(maxWidth: calculatorCardMaxWidth)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 12)
                        .padding(.bottom)
                    }
                }
            } else {
                ScrollView {
                    ContentUnavailableView(
                        "No Calculator",
                        systemImage: "slider.horizontal.3",
                        description: Text("This syllabus does not include weighted grade categories.")
                    )
                    .padding(.top, 40)
                }
            }
        }
        .background(AppTheme.screenBackground)
    }

    private var projectedGradeTile: some View {
        HStack(alignment: .center, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Projected Course Grade")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)

                Text("\(projectedGrade, specifier: "%.1f")%")
                    .font(.system(size: 46, weight: .bold, design: .rounded))
                    .foregroundColor(gradeColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }

            Spacer(minLength: 0)

            VStack(spacing: 4) {
                Text(projectedLetterGrade)
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(gradeColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)

                Text("Letter")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)
            }
            .frame(width: 90, height: 76)
            .background(gradeColor.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .frame(maxWidth: .infinity)
        .padding(18)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .pressableCardShadow(radius: 14, x: 0, y: 7)
    }

    private var gradeColor: Color {
        switch projectedGrade {
        case 90...:
            return .green
        case 80..<90:
            return pageAccentColor
        case 70..<80:
            return .orange
        default:
            return .red
        }
    }

    private func fallbackLetterGrade(for percentage: Double) -> String {
        switch percentage {
        case 90...:
            return "A"
        case 80..<90:
            return "B"
        case 70..<80:
            return "C"
        case 60..<70:
            return "D"
        default:
            return "F"
        }
    }
}
