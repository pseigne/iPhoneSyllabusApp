//
//  SemesterHomeView.swift
//  iPhoneSyllabus
//
//  Created by Pierce Seigne on 5/19/26.
//

import SwiftUI
import EventKit

struct SemesterHomeView: View {
    @EnvironmentObject private var store: GlobalSyllabusStore
    @State private var isShowingExamDates = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("This Semester")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 10)
                .background {
                    LiquidGlassTopBarBackground()
                        .ignoresSafeArea(edges: .top)
                }

            VStack(alignment: .leading, spacing: 14) {
                HomeSemesterSummaryCard(
                    syllabi: store.allSyllabi,
                    totalCredits: totalCredits
                )

                HomeCourseListCard(syllabi: store.allSyllabi) { syllabus in
                    store.showSyllabus(syllabus)
                }
                .frame(maxHeight: .infinity)

                Button {
                    isShowingExamDates = true
                } label: {
                    Label("See Exam Dates", systemImage: "pencil.and.list.clipboard")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.selectedBlue)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .background(AppTheme.screenBackground)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $isShowingExamDates) {
            NavigationStack {
                ScrollView {
                    VStack(spacing: 16) {
                        ExamCalendarCard(events: examEvents) { event in
                            isShowingExamDates = false
                            openCalendar(for: event)
                        }
                    }
                    .padding()
                }
                .background(AppTheme.screenBackground)
                .navigationTitle("Exam Dates")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done") {
                            isShowingExamDates = false
                        }
                    }
                }
            }
        }
    }

    private var totalCredits: Int {
        store.allSyllabi.reduce(0) { total, syllabus in
            total + SemesterCalendarBuilder.creditValue(from: syllabus.credits)
        }
    }

    private var examEvents: [SemesterCalendarEvent] {
        SemesterCalendarBuilder.examEvents(for: store.allSyllabi)
    }

    private func openCalendar(for event: SemesterCalendarEvent) {
        store.showSyllabus(event.syllabus, tab: "Calendar")
    }
}

private struct HomeSemesterSummaryCard: View {
    let syllabi: [Syllabus]
    let totalCredits: Int

    var body: some View {
        HStack(alignment: .center, spacing: 28) {
            Spacer(minLength: 0)
            CompactSummaryMetric(value: "\(totalCredits)", title: "Credits", icon: "graduationcap.fill", tint: AppTheme.selectedBlue)
            CompactSummaryMetric(value: "\(syllabi.count)", title: "Classes", icon: "books.vertical.fill", tint: .purple)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .pressableCardShadow(radius: 10, x: 0, y: 5)
    }

}

private struct CompactSummaryMetric: View {
    let value: String
    let title: String
    let icon: String
    let tint: Color

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title2.weight(.bold))
                .foregroundStyle(tint)

            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)

                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.75)
        }
        .frame(minWidth: 62)
    }
}

private struct HomeCourseListCard: View {
    let syllabi: [Syllabus]
    let openCourse: (Syllabus) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Text("Courses")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.primary)

                Spacer(minLength: 0)

                Text("\(syllabi.count)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.mutedBlue)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(AppTheme.tileBackground)
                    .clipShape(Capsule())
            }

            if syllabi.isEmpty {
                Text("No courses found.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ScrollView {
                    VStack(spacing: 2) {
                        ForEach(syllabi) { syllabus in
                            Button {
                                openCourse(syllabus)
                            } label: {
                                CourseListRow(syllabus: syllabus)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .scrollIndicators(.hidden)
            }
        }
        .padding(13)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .pressableCardShadow(radius: 14, x: 0, y: 7)
    }
}

struct SemesterCalendarView: View {
    @EnvironmentObject private var store: GlobalSyllabusStore
    private let calendarWriter = SemesterCalendarEventWriter()
    @State private var displayedMonth: Date
    @State private var selectedDate: Date?
    @State private var displayMode: SemesterCalendarDisplayMode = .week
    @State private var calendarMessage: SemesterCalendarActionMessage?

    init() {
        _displayedMonth = State(initialValue: SemesterCalendarBuilder.initialMonth(for: []))
    }

    private var allEvents: [SemesterCalendarEvent] {
        switch displayMode {
        case .week:
            return SemesterCalendarBuilder.events(for: store.allSyllabi, inWeekContaining: displayedMonth)
        case .month:
            return SemesterCalendarBuilder.events(for: store.allSyllabi, inMonthContaining: displayedMonth)
        }
    }

    var body: some View {
        UnifiedSemesterCalendarView(
            displayedMonth: $displayedMonth,
            selectedDate: $selectedDate,
            displayMode: $displayMode,
            events: allEvents,
            openEvent: openCalendar,
            addEvent: addToCalendar
        )
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(AppTheme.screenBackground)
        .navigationTitle("Calendar")
        .navigationBarTitleDisplayMode(.large)
        .toolbarBackground(AppTheme.screenBackground, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onChange(of: store.allSyllabi.count) { _, _ in
            displayedMonth = SemesterCalendarBuilder.initialMonth(for: store.allSyllabi)
        }
        .onAppear {
            displayedMonth = SemesterCalendarBuilder.initialMonth(for: store.allSyllabi)
        }
        .alert(item: $calendarMessage) { message in
            Alert(
                title: Text(message.title),
                message: Text(message.message),
                dismissButton: .default(Text("OK"))
            )
        }
    }

    private func openCalendar(for event: SemesterCalendarEvent) {
        store.showSyllabus(event.syllabus, tab: "Calendar")
    }

    private func addToCalendar(_ event: SemesterCalendarEvent) {
        Task {
            do {
                let added = try await calendarWriter.add(event)
                calendarMessage = added ? .added : .alreadyExists
            } catch {
                calendarMessage = .failure(error)
            }
        }
    }
}

private enum SemesterCalendarDisplayMode: String, CaseIterable {
    case week = "Week"
    case month = "Month"

    var calendarComponent: Calendar.Component {
        switch self {
        case .week:
            return .weekOfYear
        case .month:
            return .month
        }
    }
}
private struct CourseListCard: View {
    let syllabi: [Syllabus]
    let openCourse: (Syllabus) -> Void

    var body: some View {
        CardView(title: "Courses", icon: "books.vertical.fill") {
            if syllabi.isEmpty {
                Text("No courses found.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                VStack(spacing: 0) {
                    ForEach(syllabi) { syllabus in
                        Button {
                            openCourse(syllabus)
                        } label: {
                            CourseListRow(syllabus: syllabus)
                        }
                        .buttonStyle(.plain)

                        Divider()
                    }
                }
            }
        }
    }
}

private struct CourseListRow: View {
    let syllabus: Syllabus

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(syllabus.courseCode ?? "Course")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text(syllabus.courseTitle ?? "Untitled Course")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)

                HStack(spacing: 8) {
                    if let credits = syllabus.credits, !credits.isEmpty {
                        Text(credits)
                    }

                    if let term = syllabus.termText {
                        Text(term)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}

private struct SemesterSummaryHeader: View {
    let syllabi: [Syllabus]
    let totalCredits: Int

    var body: some View {
        CollapsibleSection(title: "Semester Summary", icon: "house.fill") {
            VStack(alignment: .leading, spacing: 5) {
                Text("Semester")
                    .font(.system(.largeTitle, design: .rounded))
                    .fontWeight(.bold)

                Text(termText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                SummaryMetricTile(title: "Credits", value: "\(totalCredits)", icon: "graduationcap.fill", tint: AppTheme.selectedBlue)
                SummaryMetricTile(title: "Classes", value: "\(syllabi.count)", icon: "books.vertical.fill", tint: .purple)
            }
        }
    }

    private var termText: String {
        let terms = Set(syllabi.compactMap(\.termText))
        if terms.count == 1, let term = terms.first {
            return term
        }

        return "All courses"
    }
}

private struct SummaryMetricTile: View {
    let title: String
    let value: String
    let icon: String
    let tint: Color

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 30, height: 30)
                .background(tint.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(value)
                    .font(.title3)
                    .fontWeight(.bold)
            }

            Spacer(minLength: 0)
        }
        .padding(12)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .pressableCardShadow(radius: 9, x: 0, y: 4)
    }
}

private struct ExamCalendarCard: View {
    let events: [SemesterCalendarEvent]
    let openEvent: (SemesterCalendarEvent) -> Void

    var body: some View {
        CardView(title: "Exams", icon: "pencil.and.list.clipboard") {
            if events.isEmpty {
                Text("No exams found across your syllabi.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(events.sorted { $0.date < $1.date }) { event in
                    Button {
                        openEvent(event)
                    } label: {
                        SemesterEventRow(event: event, showsCourse: true)
                    }
                    .buttonStyle(.plain)

                    Divider()
                }
            }
        }
    }
}

private struct UnifiedSemesterCalendarView: View {
    @Binding var displayedMonth: Date
    @Binding var selectedDate: Date?
    @Binding var displayMode: SemesterCalendarDisplayMode
    let events: [SemesterCalendarEvent]
    let openEvent: (SemesterCalendarEvent) -> Void
    let addEvent: (SemesterCalendarEvent) -> Void

    private let calendar = Calendar.current

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button {
                    moveVisibleRange(by: -1)
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .frame(width: 34, height: 34)
                        .foregroundStyle(AppTheme.selectedBlue)
                }
                .buttonStyle(.borderless)

                Spacer()

                Text(displayTitle)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.primary)

                Spacer()

                Button {
                    jumpToToday()
                } label: {
                    Text("Today")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppTheme.selectedBlue)
                        .padding(.horizontal, 10)
                        .frame(height: 30)
                        .background(AppTheme.selectedBlue.opacity(0.10))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)

                Button {
                    moveVisibleRange(by: 1)
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.headline)
                        .frame(width: 34, height: 34)
                        .foregroundStyle(AppTheme.selectedBlue)
                }
                .buttonStyle(.borderless)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
            .background {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(AppTheme.selectedBlue.opacity(0.08))
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Color.white.opacity(0.55), lineWidth: 1)
                    }
            }

            modePicker

            Group {
                switch displayMode {
                case .week:
                    weekStrip
                case .month:
                    monthGrid
                }
            }

            visibleAgenda
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 28)
                .onEnded { value in
                    guard abs(value.translation.width) > abs(value.translation.height),
                          abs(value.translation.width) > 44 else {
                        return
                    }

                    moveVisibleRange(by: value.translation.width < 0 ? 1 : -1)
                }
        )
        .animation(.spring(response: 0.28, dampingFraction: 0.88), value: displayMode)
        .animation(.spring(response: 0.28, dampingFraction: 0.88), value: displayedMonth)
        .onAppear {
            setDefaultSelectedDate()
        }
        .onChange(of: displayMode) { _, _ in
            setDefaultSelectedDate()
        }
        .onChange(of: displayedMonth) { _, _ in
            setDefaultSelectedDate()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    @ViewBuilder
    private var modePicker: some View {
        HStack(spacing: 8) {
            ForEach(SemesterCalendarDisplayMode.allCases, id: \.self) { mode in
                Button {
                    displayMode = mode
                } label: {
                    Text(mode.rawValue)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(displayMode == mode ? .white : AppTheme.selectedBlue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 38)
                        .background(displayMode == mode ? AppTheme.selectedBlue : AppTheme.selectedBlue.opacity(0.10))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var weekStrip: some View {
        HStack(spacing: 6) {
            ForEach(weekDates, id: \.self) { date in
                Button {
                    selectedDate = date
                } label: {
                    SemesterWeekDayCell(
                        date: date,
                        isSelected: selectedDate.map { calendar.isDate($0, inSameDayAs: date) } ?? false,
                        events: events(on: date)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(10)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .pressableCardShadow(radius: 12, x: 0, y: 6)
    }

    private var monthGrid: some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                ForEach(Self.weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: monthColumns, spacing: 6) {
                ForEach(monthDates, id: \.self) { date in
                    Button {
                        selectedDate = date
                    } label: {
                        SemesterMonthDayCell(
                            date: date,
                            isCurrentMonth: calendar.isDate(date, equalTo: displayedMonth, toGranularity: .month),
                            isSelected: selectedDate.map { calendar.isDate($0, inSameDayAs: date) } ?? false,
                            events: events(on: date)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(10)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .pressableCardShadow(radius: 12, x: 0, y: 6)
    }

    @ViewBuilder
    private var visibleAgenda: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(displayMode == .week ? "Week" : selectedDateTitle)
                    .font(.headline.weight(.semibold))

                Spacer(minLength: 0)

                Text("\(visibleAgendaEvents.count) items")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            ScrollView {
                VStack(spacing: 12) {
                    switch displayMode {
                    case .week:
                        ForEach(weekDates, id: \.self) { date in
                            WeekAgendaDaySection(
                                date: date,
                                events: events(on: date),
                                isSelected: selectedDate.map { calendar.isDate($0, inSameDayAs: date) } ?? false,
                                openEvent: openEvent,
                                addEvent: addEvent
                            )
                        }
                    case .month:
                        if let selectedDate {
                            WeekAgendaDaySection(
                                date: selectedDate,
                                events: visibleAgendaEvents,
                                isSelected: true,
                                openEvent: openEvent,
                                addEvent: addEvent
                            )
                        }
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .pressableCardShadow(radius: 14, x: 0, y: 7)
    }

    private var monthColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)
    }

    private var weekDates: [Date] {
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: displayedMonth) else {
            return []
        }

        return (0..<7).compactMap { day in
            calendar.date(byAdding: .day, value: day, to: weekInterval.start)
        }
    }

    private var monthDates: [Date] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: displayedMonth),
              let gridInterval = calendar.dateInterval(of: .weekOfYear, for: monthInterval.start) else {
            return []
        }

        let endWeek = calendar.dateInterval(of: .weekOfYear, for: monthInterval.end.addingTimeInterval(-1))?.end ?? monthInterval.end
        var dates: [Date] = []
        var current = gridInterval.start

        while current < endWeek {
            dates.append(current)
            guard let next = calendar.date(byAdding: .day, value: 1, to: current) else {
                break
            }
            current = next
        }

        return dates
    }

    private func events(on date: Date) -> [SemesterCalendarEvent] {
        events.filter { calendar.isDate($0.date, inSameDayAs: date) }
    }

    private var visibleAgendaEvents: [SemesterCalendarEvent] {
        switch displayMode {
        case .week:
            return events
        case .month:
            guard let selectedDate else {
                return []
            }
            return events(on: selectedDate)
        }
    }

    private var displayTitle: String {
        switch displayMode {
        case .week:
            return weekTitle
        case .month:
            return Self.monthTitleFormatter.string(from: displayedMonth)
        }
    }

    private var selectedDateTitle: String {
        guard let selectedDate else {
            return "Day"
        }

        return Self.dayTitleFormatter.string(from: selectedDate)
    }

    private var weekTitle: String {
        guard let firstDate = weekDates.first, let lastDate = weekDates.last else {
            return Self.monthTitleFormatter.string(from: displayedMonth)
        }

        let sameMonth = calendar.component(.month, from: firstDate) == calendar.component(.month, from: lastDate)
        let sameYear = calendar.component(.year, from: firstDate) == calendar.component(.year, from: lastDate)

        if sameMonth, sameYear {
            return "\(Self.monthNameFormatter.string(from: firstDate)) \(calendar.component(.day, from: firstDate))-\(calendar.component(.day, from: lastDate)), \(calendar.component(.year, from: firstDate))"
        }

        return "\(Self.shortDateFormatter.string(from: firstDate)) - \(Self.shortDateFormatter.string(from: lastDate))"
    }

    private func moveVisibleRange(by offset: Int) {
        displayedMonth = calendar.date(byAdding: displayMode.calendarComponent, value: offset, to: displayedMonth) ?? displayedMonth
    }

    private func jumpToToday() {
        let today = Date()
        displayedMonth = today
        selectedDate = today
    }

    private func setDefaultSelectedDate() {
        switch displayMode {
        case .week:
            selectedDate = weekDates.first
        case .month:
            if let selectedDate,
               calendar.isDate(selectedDate, equalTo: displayedMonth, toGranularity: .month) {
                return
            }

            selectedDate = calendar.dateInterval(of: .month, for: displayedMonth)?.start
        }
    }

    private static let monthTitleFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }()

    private static let monthNameFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        return formatter
    }()

    private static let shortDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter
    }()

    private static let dayTitleFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter
    }()

    private static let weekdaySymbols = Calendar.current.veryShortWeekdaySymbols
}

private struct SemesterWeekDayCell: View {
    let date: Date
    let isSelected: Bool
    let events: [SemesterCalendarEvent]

    private var weekday: String {
        Self.weekdayFormatter.string(from: date).uppercased()
    }

    private var dayNumber: String {
        String(Calendar.current.component(.day, from: date))
    }

    var body: some View {
        VStack(spacing: 5) {
            Text(weekday)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(isSelected ? .white.opacity(0.85) : .secondary)

            Text(dayNumber)
                .font(.headline.weight(isSelected ? .bold : .semibold))
                .foregroundStyle(isSelected ? .white : .primary)

            HStack(spacing: 2) {
                ForEach(Array(events.prefix(3).enumerated()), id: \.offset) { _, event in
                    Circle()
                        .fill(isSelected ? Color.white : event.kind.color)
                        .frame(width: 5, height: 5)
                }
            }
            .frame(height: 6)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 74)
        .background(isSelected ? AppTheme.selectedBlue : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private static let weekdayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter
    }()
}

private struct SemesterMonthDayCell: View {
    let date: Date
    let isCurrentMonth: Bool
    let isSelected: Bool
    let events: [SemesterCalendarEvent]

    private var dayNumber: String {
        String(Calendar.current.component(.day, from: date))
    }

    var body: some View {
        VStack(spacing: 5) {
            Text(dayNumber)
                .font(.subheadline.weight(isSelected ? .bold : .semibold))
                .foregroundStyle(dayColor)

            HStack(spacing: 2) {
                ForEach(Array(events.prefix(3).enumerated()), id: \.offset) { _, event in
                    Circle()
                        .fill(isSelected ? Color.white : event.kind.color)
                        .frame(width: 4.5, height: 4.5)
                }
            }
            .frame(height: 6)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 48)
        .background(isSelected ? AppTheme.selectedBlue : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .opacity(isCurrentMonth ? 1 : 0.36)
    }

    private var dayColor: Color {
        if isSelected {
            return .white
        }

        return isCurrentMonth ? .primary : .secondary
    }
}

private struct WeekAgendaDaySection: View {
    let date: Date
    let events: [SemesterCalendarEvent]
    let isSelected: Bool
    let openEvent: (SemesterCalendarEvent) -> Void
    let addEvent: (SemesterCalendarEvent) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(Self.dayFormatter.string(from: date))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)

                if isSelected {
                    Text("Selected")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.selectedBlue)
                }

                Spacer(minLength: 0)
            }

            if events.isEmpty {
                Text("Nothing scheduled.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 5)
            } else {
                VStack(spacing: 0) {
                    ForEach(events) { event in
                        Button {
                            openEvent(event)
                        } label: {
                            SemesterEventRow(event: event, showsCourse: true)
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button {
                                openEvent(event)
                            } label: {
                                Label("See Source", systemImage: "arrow.up.forward.app")
                            }

                            Button {
                                addEvent(event)
                            } label: {
                                Label("Add to Calendar", systemImage: "calendar.badge.plus")
                            }
                        }
                        .simultaneousGesture(
                            LongPressGesture(minimumDuration: 0.35)
                                .onEnded { _ in
                                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                }
                        )
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }

    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter
    }()
}

private struct SemesterEventRow: View {
    let event: SemesterCalendarEvent
    var showsCourse = true

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Circle()
                .fill(event.kind.color)
                .frame(width: 9, height: 9)
                .padding(.top, 6)

            VStack(alignment: .leading, spacing: 3) {
                Text(event.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)

                HStack(spacing: 6) {
                    if showsCourse {
                        Text(event.syllabus.courseCode ?? "Course")
                    }

                    Text(Self.dateFormatter.string(from: event.date))
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                if let subtitle = event.subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
                .padding(.top, 4)
        }
        .padding(.vertical, 5)
        .contentShape(Rectangle())
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }()
}

private struct SemesterCalendarEvent: Identifiable {
    let id: String
    let syllabus: Syllabus
    let date: Date
    let title: String
    let subtitle: String?
    let kind: SemesterCalendarEventKind
}

private enum SemesterCalendarEventKind {
    case classMeeting
    case deadline
    case importantDate
    case topic
    case exam

    var color: Color {
        switch self {
        case .classMeeting:
            return AppTheme.selectedBlue
        case .deadline:
            return .red
        case .importantDate:
            return .orange
        case .topic:
            return .purple
        case .exam:
            return .pink
        }
    }
}

private struct SemesterCalendarActionMessage: Identifiable {
    let id = UUID()
    let title: String
    let message: String

    static let added = SemesterCalendarActionMessage(
        title: "Added to Calendar",
        message: "This item was added to your Apple Calendar."
    )

    static let alreadyExists = SemesterCalendarActionMessage(
        title: "Already Added",
        message: "This calendar item already exists."
    )

    static func failure(_ error: Error) -> SemesterCalendarActionMessage {
        SemesterCalendarActionMessage(
            title: "Could Not Add Event",
            message: error.localizedDescription
        )
    }
}

@MainActor
private final class SemesterCalendarEventWriter {
    private let eventStore = EKEventStore()

    func add(_ calendarEvent: SemesterCalendarEvent) async throws -> Bool {
        try await requestCalendarAccess()

        guard let calendar = eventStore.defaultCalendarForNewEvents else {
            throw SemesterCalendarEventWriterError.noWritableCalendar
        }

        let eventDateRange = dateRange(for: calendarEvent)
        let title = eventTitle(prefix: calendarEvent.syllabus.courseCode, name: calendarEvent.title)

        guard !eventExists(title: title, startDate: eventDateRange.start, endDate: eventDateRange.end) else {
            return false
        }

        let event = EKEvent(eventStore: eventStore)
        event.calendar = calendar
        event.title = title
        event.startDate = eventDateRange.start
        event.endDate = eventDateRange.end
        event.isAllDay = eventDateRange.isAllDay
        event.notes = eventNotes(for: calendarEvent)

        try eventStore.save(event, span: .thisEvent)
        return true
    }

    private func requestCalendarAccess() async throws {
        let granted = try await eventStore.requestFullAccessToEvents()

        if !granted {
            throw SemesterCalendarEventWriterError.accessDenied
        }
    }

    private func dateRange(for event: SemesterCalendarEvent) -> (start: Date, end: Date, isAllDay: Bool) {
        if event.kind == .classMeeting,
           let subtitle = event.subtitle,
           let timeRange = Self.timeRange(from: subtitle, on: event.date) {
            return (timeRange.start, timeRange.end, false)
        }

        let end = Calendar.current.date(byAdding: .day, value: 1, to: event.date) ?? event.date
        return (event.date, end, true)
    }

    private func eventExists(title: String, startDate: Date, endDate: Date) -> Bool {
        let predicate = eventStore.predicateForEvents(
            withStart: Calendar.current.date(byAdding: .minute, value: -1, to: startDate) ?? startDate,
            end: Calendar.current.date(byAdding: .minute, value: 1, to: endDate) ?? endDate,
            calendars: nil
        )

        return eventStore.events(matching: predicate).contains { event in
            event.title == title
        }
    }

    private func eventTitle(prefix: String?, name: String) -> String {
        guard let prefix, !prefix.isEmpty else {
            return name
        }

        return "\(prefix): \(name)"
    }

    private func eventNotes(for event: SemesterCalendarEvent) -> String {
        var notes = ["Imported from iPhoneSyllabus."]

        if let courseTitle = event.syllabus.courseTitle, !courseTitle.isEmpty {
            notes.append(courseTitle)
        }

        if let subtitle = event.subtitle, !subtitle.isEmpty {
            notes.append(subtitle)
        }

        return notes.joined(separator: "\n")
    }

    private static func timeRange(from text: String, on date: Date) -> (start: Date, end: Date)? {
        let parts = text
            .replacingOccurrences(of: "–", with: "-")
            .components(separatedBy: "-")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }

        guard parts.count == 2,
              let startTime = timeComponents(from: parts[0]),
              let endTime = timeComponents(from: parts[1]),
              let start = Calendar.current.date(
                bySettingHour: startTime.hour,
                minute: startTime.minute,
                second: 0,
                of: date
              ),
              let end = Calendar.current.date(
                bySettingHour: endTime.hour,
                minute: endTime.minute,
                second: 0,
                of: date
              ) else {
            return nil
        }

        return (start, end)
    }

    private static func timeComponents(from value: String) -> (hour: Int, minute: Int)? {
        let parts = value.split(separator: ":")
        guard parts.count >= 2,
              let hour = Int(parts[0]),
              let minute = Int(parts[1].prefix(2)) else {
            return nil
        }

        return (hour, minute)
    }
}

private enum SemesterCalendarEventWriterError: LocalizedError {
    case accessDenied
    case noWritableCalendar

    var errorDescription: String? {
        switch self {
        case .accessDenied:
            return "Calendar access was not granted. You can enable it in Settings."
        case .noWritableCalendar:
            return "No writable calendar is available on this device."
        }
    }
}

private enum SemesterCalendarBuilder {
    static func initialMonth(for syllabi: [Syllabus]) -> Date {
        var dates: [Date] = []

        for syllabus in syllabi {
            dates.append(contentsOf: allDateAnchors(for: syllabus))
        }

        let firstDate = dates.sorted().first

        return firstDate ?? Date()
    }

    static func events(for syllabi: [Syllabus], inWeekContaining date: Date) -> [SemesterCalendarEvent] {
        guard let weekInterval = Calendar.current.dateInterval(of: .weekOfYear, for: date) else {
            return []
        }

        return syllabi
            .flatMap { events(for: $0, in: weekInterval) }
            .sorted { $0.date < $1.date }
    }

    static func events(for syllabi: [Syllabus], inMonthContaining date: Date) -> [SemesterCalendarEvent] {
        guard let monthInterval = Calendar.current.dateInterval(of: .month, for: date) else {
            return []
        }

        return syllabi
            .flatMap { events(for: $0, in: monthInterval) }
            .sorted { $0.date < $1.date }
    }

    static func examEvents(for syllabi: [Syllabus]) -> [SemesterCalendarEvent] {
        syllabi
            .flatMap { syllabus in
                allDatedEvents(for: syllabus).filter { isExamTitle($0.title) || isExamTitle($0.subtitle) }
            }
            .sorted { $0.date < $1.date }
    }

    static func creditValue(from credits: String?) -> Int {
        guard let credits else {
            return 0
        }

        let digits = credits.prefix { $0.isNumber }
        return Int(digits) ?? 0
    }

    private static func events(for syllabus: Syllabus, in monthInterval: DateInterval) -> [SemesterCalendarEvent] {
        var events = allDatedEvents(for: syllabus)

        let term = semesterDateRange(for: syllabus)
        let visibleStart = max(monthInterval.start, term.start)
        let visibleEnd = min(monthInterval.end, term.end)

        for session in syllabus.classSessions ?? [] {
            guard let weekday = weekdayNumber(from: session.dayOfWeek),
                  let start = firstDate(on: weekday, in: visibleStart),
                  start < visibleEnd else {
                continue
            }

            var date = start
            while date < visibleEnd {
                events.append(
                    SemesterCalendarEvent(
                        id: "\(syllabus.id.uuidString)-class-\(session.id.uuidString)-\(dateOnlyFormatter.string(from: date))",
                        syllabus: syllabus,
                        date: date,
                        title: session.type ?? "Class",
                        subtitle: timeRange(for: session),
                        kind: .classMeeting
                    )
                )

                guard let nextDate = Calendar.current.date(byAdding: .day, value: 7, to: date) else {
                    break
                }
                date = nextDate
            }
        }

        return events.filter { monthInterval.contains($0.date) }
    }

    private static func allDatedEvents(for syllabus: Syllabus) -> [SemesterCalendarEvent] {
        let importantDates = (syllabus.importantDates ?? []).compactMap { importantDate -> SemesterCalendarEvent? in
            guard let date = importantDate.dateIso.flatMap(dateOnlyFormatter.date(from:)) else {
                return nil
            }

            let title = importantDate.event ?? "Important Date"
            let isExam = isExamTitle(title)
            let kind: SemesterCalendarEventKind = isExam ? .exam : (importantDate.isDeadline == true ? .deadline : .importantDate)

            return SemesterCalendarEvent(
                id: "\(syllabus.id.uuidString)-date-\(importantDate.id.uuidString)",
                syllabus: syllabus,
                date: date,
                title: title,
                subtitle: importantDate.isDeadline == true ? "Deadline" : nil,
                kind: kind
            )
        }

        let topics = topicEvents(for: syllabus)
        return importantDates + topics
    }

    private static func topicEvents(for syllabus: Syllabus) -> [SemesterCalendarEvent] {
        let topics = syllabus.scheduleOfTopics ?? []
        guard !topics.isEmpty else {
            return []
        }

        let term = semesterDateRange(for: syllabus)
        let anchorDate = firstTopicAnchorDate(for: syllabus, termStart: term.start)

        return topics.compactMap { topic in
            guard let date = topicDate(for: topic, anchorDate: anchorDate) else {
                return nil
            }

            let title = topic.topicName ?? "Schedule Topic"
            return SemesterCalendarEvent(
                id: "\(syllabus.id.uuidString)-topic-\(topic.id.uuidString)",
                syllabus: syllabus,
                date: date,
                title: title,
                subtitle: topicSubtitle(for: topic),
                kind: isExamTitle(title) || isExamTitle(topicSubtitle(for: topic)) ? .exam : .topic
            )
        }
    }

    private static func allDateAnchors(for syllabus: Syllabus) -> [Date] {
        let importantDates = (syllabus.importantDates ?? []).compactMap { $0.dateIso.flatMap(dateOnlyFormatter.date(from:)) }
        let term = semesterDateRange(for: syllabus)
        return importantDates + [term.start]
    }

    private static func semesterDateRange(for syllabus: Syllabus) -> (start: Date, end: Date) {
        let year = syllabus.semesterYear ?? Calendar.current.component(.year, from: Date())
        let season = syllabus.semesterSeason?.lowercased() ?? ""

        let startMonth: Int
        let startDay: Int
        let endMonth: Int
        let endDay: Int

        if season.contains("spring") || season.isEmpty {
            startMonth = 1
            startDay = 15
            endMonth = 5
            endDay = 15
        } else if season.contains("summer") {
            startMonth = 6
            startDay = 1
            endMonth = 8
            endDay = 15
        } else {
            startMonth = 9
            startDay = 1
            endMonth = 12
            endDay = 20
        }

        let start = Calendar.current.date(from: DateComponents(year: year, month: startMonth, day: startDay)) ?? Date()
        let end = Calendar.current.date(from: DateComponents(year: year, month: endMonth, day: endDay)) ?? start
        return (start, end)
    }

    private static func firstDate(on weekday: Int, in startDate: Date) -> Date? {
        var components = Calendar.current.dateComponents([.yearForWeekOfYear, .weekOfYear], from: startDate)
        components.weekday = weekday

        guard let firstWeekday = Calendar.current.date(from: components) else {
            return nil
        }

        if firstWeekday < Calendar.current.startOfDay(for: startDate) {
            return Calendar.current.date(byAdding: .day, value: 7, to: firstWeekday)
        }

        return firstWeekday
    }

    private static func firstTopicAnchorDate(for syllabus: Syllabus, termStart: Date) -> Date {
        let firstClassDates = (syllabus.classSessions ?? []).compactMap { session -> Date? in
            guard let weekday = weekdayNumber(from: session.dayOfWeek) else {
                return nil
            }

            return firstDate(on: weekday, in: termStart)
        }

        return firstClassDates.sorted().first ?? termStart
    }

    private static func topicDate(for topic: Topic, anchorDate: Date) -> Date? {
        if let explicitDate = topic.weekOrDate.flatMap(dateOnlyFormatter.date(from:)) {
            return explicitDate
        }

        guard let weekNumber = weekNumber(from: topic.weekOrDate), weekNumber > 0 else {
            return nil
        }

        return Calendar.current.date(byAdding: .day, value: (weekNumber - 1) * 7, to: anchorDate)
    }

    private static func weekNumber(from value: String?) -> Int? {
        guard let value else {
            return nil
        }

        let digits = value.filter { $0.isNumber }
        return Int(digits)
    }

    private static func topicSubtitle(for topic: Topic) -> String? {
        var parts: [String] = []

        if let weekOrDate = topic.weekOrDate, !weekOrDate.isEmpty {
            parts.append(weekOrDate)
        }

        if let tasks = topic.readingsOrTasks, !tasks.isEmpty {
            parts.append(tasks.prefix(3).joined(separator: ", "))
        }

        return parts.isEmpty ? nil : parts.joined(separator: " - ")
    }

    private static func weekdayNumber(from day: String?) -> Int? {
        switch day?.lowercased() {
        case "sunday", "sun":
            return 1
        case "monday", "mon":
            return 2
        case "tuesday", "tue", "tues":
            return 3
        case "wednesday", "wed":
            return 4
        case "thursday", "thu", "thur", "thurs":
            return 5
        case "friday", "fri":
            return 6
        case "saturday", "sat":
            return 7
        default:
            return nil
        }
    }

    private static func timeRange(for session: ClassSession) -> String? {
        guard let start = session.startTime24h, let end = session.endTime24h else {
            return nil
        }

        return "\(start) - \(end)"
    }

    private static func isExamTitle(_ value: String?) -> Bool {
        let text = value?.lowercased() ?? ""
        return text.contains("exam") || text.contains("midterm") || text.contains("final") || text.contains("quiz") || text.contains("test")
    }

    private static let dateOnlyFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}

#if DEBUG
struct SemesterHomeView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            SemesterHomeView()
                .environmentObject(GlobalSyllabusStore.preview)
        }
    }
}
#endif
