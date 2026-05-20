//
//  CourseOverviewView.swift
//  iPhoneSyllabus
//
//  Created by Pierce Seigne on 5/19/26.
//

import SwiftUI

struct OverviewView: View {
    let syllabus: Syllabus

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SyllabusHeroView(syllabus: syllabus)

                SyllabusMetricGrid(metrics: syllabus.overviewMetrics)

                if let staff = syllabus.staff, !staff.isEmpty {
                    PrimaryContactsView(staff: staff)
                }

                if let dates = syllabus.importantDates, !dates.isEmpty {
                    ImportantDatesView(dates: dates, limit: 5)
                }

                if let cutoffs = syllabus.gradeCutoffs, !cutoffs.isEmpty {
                    GradeScaleView(cutoffs: cutoffs)
                }

                if hasNoOverviewContent {
                    ContentUnavailableView(
                        "No Overview",
                        systemImage: "graduationcap",
                        description: Text("This syllabus does not include summary details.")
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

    private var hasNoOverviewContent: Bool {
        syllabus.courseTitle == nil &&
        syllabus.courseCode == nil &&
        syllabus.credits == nil &&
        syllabus.termText == nil &&
        (syllabus.staff?.isEmpty ?? true) &&
        (syllabus.importantDates?.isEmpty ?? true) &&
        (syllabus.gradeCutoffs?.isEmpty ?? true)
    }
}

#if DEBUG
struct CourseOverviewView_Previews: PreviewProvider {
    static var previews: some View {
        if let mockSyllabus = loadLocalSyllabus(named: "cs571") {
            OverviewView(syllabus: mockSyllabus)
                .previewDisplayName("CS571 Overview")
        } else {
            Text("Could not load mock data.")
        }
    }
}
#endif
