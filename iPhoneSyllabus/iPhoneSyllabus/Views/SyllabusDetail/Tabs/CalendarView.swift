//
//  OverviewView.swift
//  iPhoneSyllabus
//
//  Created by Pierce Seigne on 5/19/26.
//
import SwiftUI
import Combine
import EventKit

struct CalendarView: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let syllabus: Syllabus
    @StateObject private var calendarWriter = CalendarEventWriter()
    @State private var calendarMessage: CalendarMessage?
    @State private var displayedMonth: Date
    @State private var selectedDate: Date?
    @State private var isClassMeetingsExpanded = false
    @State private var isScheduleTopicsExpanded = false
    @State private var isImportantDatesExpanded = false

    init(syllabus: Syllabus) {
        self.syllabus = syllabus
        _displayedMonth = State(initialValue: SyllabusCalendarBuilder.initialMonth(for: syllabus))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                SyllabusMonthCalendarView(
                    syllabus: syllabus,
                    displayedMonth: $displayedMonth,
                    selectedDate: $selectedDate
                )

                if let sessions = syllabus.classSessions, !sessions.isEmpty {
                    CalendarSectionCard(title: "Class Meetings", icon: "clock.fill", isExpanded: isClassMeetingsExpanded) {
                        isClassMeetingsExpanded.toggle()
                    } content: {
                        ForEach(sessions) { session in
                            ClassMeetingExpandableRow(session: session) {
                                addClassMeeting(session)
                            }
                            Divider()
                        }
                    }
                }

                if let topics = syllabus.scheduleOfTopics, !topics.isEmpty {
                    CalendarSectionCard(title: "Schedule Topics", icon: "list.bullet.rectangle.fill", isExpanded: isScheduleTopicsExpanded) {
                        isScheduleTopicsExpanded.toggle()
                    } content: {
                        ForEach(topics) { topic in
                            TopicExpandableRow(topic: topic) {
                                addScheduleTopic(topic)
                            }
                            Divider()
                        }
                    }
                }

                if let dates = syllabus.importantDates, !dates.isEmpty {
                    CalendarSectionCard(title: "Important Dates", icon: "calendar.badge.clock", isExpanded: isImportantDatesExpanded) {
                        isImportantDatesExpanded.toggle()
                    } content: {
                        ForEach(dates.sorted { ($0.dateIso ?? "") < ($1.dateIso ?? "") }) { date in
                            ImportantDateRow(date: date) { selectedDate in
                                addImportantDate(selectedDate)
                            }
                            Divider()
                        }
                    }
                }

                if (syllabus.classSessions?.isEmpty ?? true) &&
                    (syllabus.importantDates?.isEmpty ?? true) &&
                    (syllabus.scheduleOfTopics?.isEmpty ?? true) {
                    ContentUnavailableView(
                        "No Calendar",
                        systemImage: "calendar",
                        description: Text("This syllabus does not include meeting times, topics, or important dates.")
                    )
                    .padding(.top, 40)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 16)
        }
        .background(AppTheme.screenBackground)
        .alert(item: $calendarMessage) { message in
            Alert(
                title: Text(message.title),
                message: Text(message.message),
                dismissButton: .default(Text("OK"))
            )
        }
        .safeAreaInset(edge: .bottom) {
            calendarActions
        }
    }

    private func sessionTitle(_ session: ClassSession) -> String {
        guard let day = session.dayOfWeek, !day.isEmpty else {
            return session.type ?? "Class Meeting"
        }
        return "\(day)s"
    }

    private var calendarActions: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Label("Apple Calendar", systemImage: "calendar.badge.plus")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.primary)

                    Text(calendarActionSummary)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }

                Spacer(minLength: 0)

                Menu {
                    Button {
                        addImportantDates()
                    } label: {
                        Label("Add Dates", systemImage: "calendar")
                    }
                    .disabled(calendarWriter.isSaving || (syllabus.importantDates?.isEmpty ?? true))

                    Button {
                        addClassMeetings()
                    } label: {
                        Label("Add Classes", systemImage: "clock")
                    }
                    .disabled(calendarWriter.isSaving || (syllabus.classSessions?.isEmpty ?? true))

                    Button {
                        addScheduleTopics()
                    } label: {
                        Label("Add Topics", systemImage: "list.bullet.rectangle")
                    }
                    .disabled(calendarWriter.isSaving || (syllabus.scheduleOfTopics?.isEmpty ?? true))
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(pageAccentColor)
                        .frame(width: 42, height: 42)
                        .background(pageAccentColor.opacity(0.10))
                        .clipShape(Circle())
                }
                .disabled(calendarWriter.isSaving || !hasCalendarItems)

                Button {
                    addEverything()
                } label: {
                    if calendarWriter.isSaving {
                        ProgressView()
                            .tint(.white)
                            .frame(width: 96, height: 42)
                    } else {
                        Label("Add All", systemImage: "plus")
                            .font(.subheadline.weight(.bold))
                            .frame(width: 96, height: 42)
                    }
                }
                .foregroundStyle(.white)
                .background(pageAccentColor)
                .clipShape(Capsule())
                .disabled(calendarWriter.isSaving || !hasCalendarItems)
                .opacity((calendarWriter.isSaving || !hasCalendarItems) ? 0.55 : 1)
            }
            .padding(14)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .pressableCardShadow(radius: 14, x: 0, y: 7)
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(AppTheme.screenBackground)
    }

    private var hasCalendarItems: Bool {
        !(syllabus.importantDates?.isEmpty ?? true) ||
        !(syllabus.classSessions?.isEmpty ?? true) ||
        !(syllabus.scheduleOfTopics?.isEmpty ?? true)
    }

    private var calendarActionSummary: String {
        var parts: [String] = []

        if let count = syllabus.importantDates?.count, count > 0 {
            parts.append("\(count) dates")
        }

        if let count = syllabus.classSessions?.count, count > 0 {
            parts.append("\(count) classes")
        }

        if let count = syllabus.scheduleOfTopics?.count, count > 0 {
            parts.append("\(count) topics")
        }

        return parts.isEmpty ? "No calendar items" : parts.joined(separator: " • ")
    }

    private func addImportantDates() {
        Task {
            do {
                let count = try await calendarWriter.addImportantDates(from: syllabus)
                calendarMessage = CalendarMessage.success(count: count)
            } catch {
                calendarMessage = CalendarMessage.failure(error)
            }
        }
    }

    private func addImportantDate(_ date: ImportantDate) {
        Task {
            do {
                let count = try await calendarWriter.addImportantDate(date, from: syllabus)
                calendarMessage = CalendarMessage.success(count: count)
            } catch {
                calendarMessage = CalendarMessage.failure(error)
            }
        }
    }

    private func addClassMeetings() {
        Task {
            do {
                let count = try await calendarWriter.addClassMeetings(from: syllabus)
                calendarMessage = CalendarMessage.success(count: count)
            } catch {
                calendarMessage = CalendarMessage.failure(error)
            }
        }
    }

    private func addClassMeeting(_ session: ClassSession) {
        Task {
            do {
                let count = try await calendarWriter.addClassMeeting(session, from: syllabus)
                calendarMessage = CalendarMessage.success(count: count)
            } catch {
                calendarMessage = CalendarMessage.failure(error)
            }
        }
    }

    private func addScheduleTopics() {
        Task {
            do {
                let count = try await calendarWriter.addScheduleTopics(from: syllabus)
                calendarMessage = CalendarMessage.success(count: count)
            } catch {
                calendarMessage = CalendarMessage.failure(error)
            }
        }
    }

    private func addScheduleTopic(_ topic: Topic) {
        Task {
            do {
                let count = try await calendarWriter.addScheduleTopic(topic, from: syllabus)
                calendarMessage = CalendarMessage.success(count: count)
            } catch {
                calendarMessage = CalendarMessage.failure(error)
            }
        }
    }

    private func addEverything() {
        Task {
            do {
                let datesAdded = try await calendarWriter.addImportantDates(from: syllabus)
                let classesAdded = try await calendarWriter.addClassMeetings(from: syllabus)
                let topicsAdded = try await calendarWriter.addScheduleTopics(from: syllabus)
                calendarMessage = CalendarMessage.success(count: datesAdded + classesAdded + topicsAdded)
            } catch {
                calendarMessage = CalendarMessage.failure(error)
            }
        }
    }
}

private struct SyllabusMonthCalendarView: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let syllabus: Syllabus
    @Binding var displayedMonth: Date
    @Binding var selectedDate: Date?

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    var body: some View {
        CollapsibleSection(title: "Month Calendar", icon: "calendar") {
            HStack {
                Button {
                    moveMonth(by: -1)
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .frame(width: 34, height: 34)
                }
                .buttonStyle(.borderless)

                Spacer()

                Text(Self.monthTitleFormatter.string(from: displayedMonth))
                    .font(.headline)
                    .foregroundStyle(.primary)

                Spacer()

                Button {
                    jumpToToday()
                } label: {
                    Text("Today")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(pageAccentColor)
                        .padding(.horizontal, 10)
                        .frame(height: 30)
                        .background(pageAccentColor.opacity(0.10))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)

                Button {
                    moveMonth(by: 1)
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.headline)
                        .frame(width: 34, height: 34)
                }
                .buttonStyle(.borderless)
            }

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(Self.weekdaySymbols, id: \.self) { weekday in
                    Text(weekday)
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }

                ForEach(monthCells) { cell in
                    if let date = cell.date {
                        CalendarDayCell(
                            date: date,
                            isSelected: selectedDate.map { calendar.isDate($0, inSameDayAs: date) } ?? false,
                            events: events(on: date)
                        )
                        .onTapGesture {
                            selectedDate = date
                        }
                    } else {
                        Color.clear
                            .frame(height: 46)
                    }
                }
            }

            if let selectedDate {
                selectedDayDetails(for: selectedDate)
            } else {
                Text("Tap a date to see what is scheduled.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 2)
            }
        }
    }

    private var monthCells: [CalendarMonthCell] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: displayedMonth),
              let dayRange = calendar.range(of: .day, in: .month, for: displayedMonth) else {
            return []
        }

        let firstWeekday = calendar.component(.weekday, from: monthInterval.start)
        let leadingEmptyCells = (firstWeekday - calendar.firstWeekday + 7) % 7

        var cells = (0..<leadingEmptyCells).map { CalendarMonthCell(id: "empty-\($0)", date: nil) }

        for day in dayRange {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: monthInterval.start) {
                cells.append(CalendarMonthCell(id: Self.dayIDFormatter.string(from: date), date: date))
            }
        }

        return cells
    }

    private var visibleEvents: [SyllabusCalendarEvent] {
        SyllabusCalendarBuilder.events(for: syllabus, inMonthContaining: displayedMonth)
    }

    private func events(on date: Date) -> [SyllabusCalendarEvent] {
        visibleEvents.filter { calendar.isDate($0.date, inSameDayAs: date) }
    }

    @ViewBuilder
    private func selectedDayDetails(for date: Date) -> some View {
        let dayEvents = events(on: date)

        VStack(alignment: .leading, spacing: 10) {
            Text(Self.selectedDayFormatter.string(from: date))
                .font(.subheadline)
                .fontWeight(.semibold)

            if dayEvents.isEmpty {
                Text("Nothing scheduled.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(dayEvents) { event in
                    HStack(alignment: .top, spacing: 10) {
                        Circle()
                            .fill(event.kind.displayColor(accent: pageAccentColor))
                            .frame(width: 9, height: 9)
                            .padding(.top, 5)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(event.title)
                                .font(.subheadline)
                                .fontWeight(.semibold)

                            if let subtitle = event.subtitle {
                                Text(subtitle)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Spacer(minLength: 0)
                    }
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .pressableCardShadow(radius: 9, x: 0, y: 4)
    }

    private func moveMonth(by offset: Int) {
        displayedMonth = calendar.date(byAdding: .month, value: offset, to: displayedMonth) ?? displayedMonth
        selectedDate = nil
    }

    private func jumpToToday() {
        let today = Date()
        displayedMonth = today
        selectedDate = today
    }

    private static let weekdaySymbols = Calendar.current.shortWeekdaySymbols

    private static let monthTitleFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }()

    private static let selectedDayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        return formatter
    }()

    private static let dayIDFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}

private struct CalendarMonthCell: Identifiable {
    let id: String
    let date: Date?
}

private struct CalendarDayCell: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let date: Date
    let isSelected: Bool
    let events: [SyllabusCalendarEvent]

    private var dayNumber: String {
        String(Calendar.current.component(.day, from: date))
    }

    var body: some View {
        VStack(spacing: 4) {
            Text(dayNumber)
                .font(.subheadline)
                .fontWeight(isSelected ? .bold : .regular)
                .foregroundStyle(isSelected ? .white : .primary)

            HStack(spacing: 3) {
                ForEach(Array(events.prefix(3).enumerated()), id: \.offset) { _, event in
                    Circle()
                        .fill(isSelected ? Color.white : event.kind.displayColor(accent: pageAccentColor))
                        .frame(width: 5, height: 5)
                }
            }
            .frame(height: 6)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 46)
        .background(isSelected ? pageAccentColor : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

private struct SyllabusCalendarEvent: Identifiable {
    let id: String
    let date: Date
    let title: String
    let subtitle: String?
    let kind: SyllabusCalendarEventKind
}

private struct CalendarSectionCard<Content: View>: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let title: String
    let icon: String
    let isExpanded: Bool
    let toggle: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                withAnimation(.snappy(duration: 0.22)) {
                    toggle()
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: icon)
                        .font(.callout.weight(.bold))
                        .foregroundStyle(pageAccentColor)
                        .frame(width: 22, height: 22)

                    Text(title)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    Spacer(minLength: 0)

                    ExpansionIndicator(isExpanded: isExpanded)
                }
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(spacing: 0) {
                    content
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .pressableCardShadow(radius: 12, x: 0, y: 6)
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

private struct ClassMeetingsListView: View {
    let sessions: [ClassSession]
    let addClassMeeting: (ClassSession) -> Void

    var body: some View {
        ScrollView {
            CardView(title: "Class Meetings", icon: "clock") {
                ForEach(sessions) { session in
                    NavigationLink {
                        ClassMeetingDetailView(session: session) {
                            addClassMeeting(session)
                        }
                    } label: {
                        CalendarTitleRow(title: sessionTitle(session), subtitle: session.type)
                    }
                    .buttonStyle(.plain)
                    Divider()
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 16)
        }
        .background(AppTheme.screenBackground)
        .navigationTitle("Class Meetings")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func sessionTitle(_ session: ClassSession) -> String {
        guard let day = session.dayOfWeek, !day.isEmpty else {
            return session.type ?? "Class Meeting"
        }
        return "\(day)s"
    }
}

private struct ScheduleTopicsListView: View {
    let topics: [Topic]
    let addScheduleTopic: (Topic) -> Void

    var body: some View {
        ScrollView {
            CardView(title: "Schedule Topics", icon: "list.bullet.rectangle") {
                ForEach(topics) { topic in
                    NavigationLink {
                        TopicDetailView(topic: topic) {
                            addScheduleTopic(topic)
                        }
                    } label: {
                        CalendarTitleRow(title: topic.topicName ?? "Topic", subtitle: topic.weekOrDate)
                    }
                    .buttonStyle(.plain)
                    Divider()
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 16)
        }
        .background(AppTheme.screenBackground)
        .navigationTitle("Schedule Topics")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct CalendarImportantDatesListView: View {
    let dates: [ImportantDate]
    let addImportantDate: (ImportantDate) -> Void

    private var sortedDates: [ImportantDate] {
        dates.sorted { ($0.dateIso ?? "") < ($1.dateIso ?? "") }
    }

    var body: some View {
        ScrollView {
            CardView(title: "Important Dates", icon: "calendar.badge.clock") {
                ForEach(sortedDates) { date in
                    ImportantDateRow(date: date) { selectedDate in
                        addImportantDate(selectedDate)
                    }
                    Divider()
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 16)
        }
        .background(AppTheme.screenBackground)
        .navigationTitle("Important Dates")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct CalendarTitleRow: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let title: String
    var subtitle: String?

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 0)

            Image(systemName: "plus")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(pageAccentColor)
                .clipShape(Circle())
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}

private struct ClassMeetingExpandableRow: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    @State private var isExpanded = false
    let session: ClassSession
    let addToCalendar: () -> Void

    var body: some View {
        CalendarExpandableRowChrome(
            title: sessionTitle,
            subtitle: session.type,
            isExpanded: isExpanded,
            toggle: { isExpanded.toggle() }
        ) {
            CalendarInlineField(title: "Day", value: session.dayOfWeek)
            CalendarInlineField(title: "Start Time", value: session.startTime24h)
            CalendarInlineField(title: "End Time", value: session.endTime24h)

            Button {
                addToCalendar()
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

    private var sessionTitle: String {
        guard let day = session.dayOfWeek, !day.isEmpty else {
            return session.type ?? "Class Meeting"
        }
        return "\(day)s"
    }
}

private struct TopicExpandableRow: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    @State private var isExpanded = false
    let topic: Topic
    let addToCalendar: () -> Void

    var body: some View {
        CalendarExpandableRowChrome(
            title: topic.topicName ?? "Topic",
            subtitle: topic.weekOrDate,
            isExpanded: isExpanded,
            toggle: { isExpanded.toggle() }
        ) {
            CalendarInlineField(title: "Week / Date", value: topic.weekOrDate)

            if let tasks = topic.readingsOrTasks, !tasks.isEmpty {
                VStack(alignment: .leading, spacing: 7) {
                    Text("Readings & Tasks")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                    ForEach(tasks, id: \.self) { task in
                        Text(task)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }

            Button {
                addToCalendar()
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

private struct CalendarExpandableRowChrome<Content: View>: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let title: String
    let subtitle: String?
    let isExpanded: Bool
    let toggle: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                withAnimation(.snappy(duration: 0.22)) {
                    toggle()
                }
            } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(title)
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)

                        if let subtitle, !subtitle.isEmpty {
                            Text(subtitle)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }

                    Spacer(minLength: 0)

                    ExpansionIndicator(isExpanded: isExpanded)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(alignment: .leading, spacing: 10) {
                    content
                }
            }
        }
        .padding(.vertical, 8)
    }
}

private struct CalendarInlineField: View {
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

private struct ClassMeetingDetailView: View {
    let session: ClassSession
    let addToCalendar: () -> Void

    var body: some View {
        CalendarDetailScreen(title: session.type ?? "Class Meeting", icon: "clock.fill") {
            CalendarDetailField(title: "Day", value: session.dayOfWeek)
            CalendarDetailField(title: "Start Time", value: session.startTime24h)
            CalendarDetailField(title: "End Time", value: session.endTime24h)

            Button {
                addToCalendar()
            } label: {
                Label("Add to Calendar", systemImage: "calendar.badge.plus")
                    .font(.headline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.white)
            .background(Color.red)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }
}

private struct TopicDetailView: View {
    let topic: Topic
    let addToCalendar: () -> Void

    var body: some View {
        CalendarDetailScreen(title: topic.topicName ?? "Topic", icon: "list.bullet.rectangle.fill") {
            CalendarDetailField(title: "Week / Date", value: topic.weekOrDate)

            if let tasks = topic.readingsOrTasks, !tasks.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Readings & Tasks")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.primary)

                    VStack(alignment: .leading, spacing: 9) {
                        ForEach(tasks, id: \.self) { task in
                            HStack(alignment: .top, spacing: 9) {
                                Circle()
                                    .fill(Color.purple)
                                    .frame(width: 6, height: 6)
                                    .padding(.top, 7)

                                Text(task)
                                    .font(.body)
                                    .foregroundStyle(.primary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .pressableCardShadow(radius: 10, x: 0, y: 5)
                }
            }

            Button {
                addToCalendar()
            } label: {
                Label("Add to Calendar", systemImage: "calendar.badge.plus")
                    .font(.headline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.white)
            .background(Color.purple)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }
}

private struct CalendarDetailScreen<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 12) {
                    Image(systemName: icon)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.red)
                        .frame(width: 24, height: 24)

                    Text(title)
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                content
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 18)
        }
        .background(AppTheme.screenBackground)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct CalendarDetailField: View {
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

private enum SyllabusCalendarEventKind {
    case classMeeting
    case deadline
    case importantDate
    case topic

    func displayColor(accent: Color) -> Color {
        switch self {
        case .classMeeting:
            return accent
        case .deadline:
            return .red
        case .importantDate:
            return .orange
        case .topic:
            return .purple
        }
    }
}

private enum SyllabusCalendarBuilder {
    static func initialMonth(for syllabus: Syllabus) -> Date {
        if let firstImportantDate = syllabus.importantDates?
            .compactMap({ $0.dateIso.flatMap(Self.dateOnlyFormatter.date(from:)) })
            .sorted()
            .first {
            return firstImportantDate
        }

        return semesterDateRange(for: syllabus).start
    }

    static func events(for syllabus: Syllabus, inMonthContaining month: Date) -> [SyllabusCalendarEvent] {
        guard let monthInterval = Calendar.current.dateInterval(of: .month, for: month) else {
            return []
        }

        var events: [SyllabusCalendarEvent] = []

        for importantDate in syllabus.importantDates ?? [] {
            guard let date = importantDate.dateIso.flatMap(Self.dateOnlyFormatter.date(from:)),
                  monthInterval.contains(date) else {
                continue
            }

            let kind: SyllabusCalendarEventKind = importantDate.isDeadline == true ? .deadline : .importantDate
            events.append(
                SyllabusCalendarEvent(
                    id: "date-\(importantDate.id.uuidString)",
                    date: date,
                    title: importantDate.event ?? "Important Date",
                    subtitle: importantDate.isDeadline == true ? "Deadline" : nil,
                    kind: kind
                )
            )
        }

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
                    SyllabusCalendarEvent(
                        id: "class-\(session.id.uuidString)-\(Self.dateOnlyFormatter.string(from: date))",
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

        for topicEvent in topicEvents(for: syllabus) where monthInterval.contains(topicEvent.date) {
            events.append(topicEvent)
        }

        return events.sorted { $0.date < $1.date }
    }

    static func topicEvents(for syllabus: Syllabus) -> [SyllabusCalendarEvent] {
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

            return SyllabusCalendarEvent(
                id: "topic-\(topic.id.uuidString)",
                date: date,
                title: topic.topicName ?? "Schedule Topic",
                subtitle: topicSubtitle(for: topic),
                kind: .topic
            )
        }
    }

    static func semesterDateRange(for syllabus: Syllabus) -> (start: Date, end: Date) {
        let year = syllabus.semesterYear ?? Calendar.current.component(.year, from: Date())
        let season = syllabus.semesterSeason?.lowercased() ?? ""

        let startMonth: Int
        let startDay: Int
        let endMonth: Int
        let endDay: Int

        if season.contains("spring") {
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

    static func firstDate(on weekday: Int, in startDate: Date) -> Date? {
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

    static func firstTopicAnchorDate(for syllabus: Syllabus, termStart: Date) -> Date {
        let firstClassDates = (syllabus.classSessions ?? []).compactMap { session -> Date? in
            guard let weekday = weekdayNumber(from: session.dayOfWeek) else {
                return nil
            }

            return firstDate(on: weekday, in: termStart)
        }

        return firstClassDates.sorted().first ?? termStart
    }

    static func topicDate(for topic: Topic, anchorDate: Date) -> Date? {
        if let explicitDate = topic.weekOrDate.flatMap(Self.dateOnlyFormatter.date(from:)) {
            return explicitDate
        }

        guard let weekNumber = weekNumber(from: topic.weekOrDate), weekNumber > 0 else {
            return nil
        }

        return Calendar.current.date(byAdding: .day, value: (weekNumber - 1) * 7, to: anchorDate)
    }

    static func weekNumber(from value: String?) -> Int? {
        guard let value else {
            return nil
        }

        let digits = value.filter { $0.isNumber }
        return Int(digits)
    }

    static func topicSubtitle(for topic: Topic) -> String? {
        var parts: [String] = []

        if let weekOrDate = topic.weekOrDate, !weekOrDate.isEmpty {
            parts.append(weekOrDate)
        }

        if let tasks = topic.readingsOrTasks, !tasks.isEmpty {
            parts.append(tasks.prefix(3).joined(separator: ", "))
        }

        return parts.isEmpty ? nil : parts.joined(separator: " - ")
    }

    static func weekdayNumber(from day: String?) -> Int? {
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

    static func timeRange(for session: ClassSession) -> String? {
        guard let start = session.startTime24h, let end = session.endTime24h else {
            return nil
        }

        return "\(start) - \(end)"
    }

    private static let dateOnlyFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}

private struct CalendarMessage: Identifiable {
    let id = UUID()
    let title: String
    let message: String

    static func success(count: Int) -> CalendarMessage {
        CalendarMessage(
            title: "Calendar Updated",
            message: count == 0 ? "Those events already appear to be in your calendar." : "Added \(count) event\(count == 1 ? "" : "s") to your calendar."
        )
    }

    static func failure(_ error: Error) -> CalendarMessage {
        CalendarMessage(title: "Could Not Add Events", message: error.localizedDescription)
    }
}

@MainActor
private final class CalendarEventWriter: ObservableObject {
    @Published var isSaving = false

    private let eventStore = EKEventStore()

    func addImportantDates(from syllabus: Syllabus) async throws -> Int {
        isSaving = true
        defer { isSaving = false }

        try await requestCalendarAccess()

        guard let calendar = eventStore.defaultCalendarForNewEvents else {
            throw CalendarWriterError.noWritableCalendar
        }

        var addedCount = 0

        for importantDate in syllabus.importantDates ?? [] {
            addedCount += try saveImportantDate(importantDate, from: syllabus, to: calendar)
        }

        return addedCount
    }

    func addImportantDate(_ importantDate: ImportantDate, from syllabus: Syllabus) async throws -> Int {
        isSaving = true
        defer { isSaving = false }

        try await requestCalendarAccess()

        guard let calendar = eventStore.defaultCalendarForNewEvents else {
            throw CalendarWriterError.noWritableCalendar
        }

        return try saveImportantDate(importantDate, from: syllabus, to: calendar)
    }

    func addClassMeetings(from syllabus: Syllabus) async throws -> Int {
        isSaving = true
        defer { isSaving = false }

        try await requestCalendarAccess()

        guard let calendar = eventStore.defaultCalendarForNewEvents else {
            throw CalendarWriterError.noWritableCalendar
        }

        let term = semesterDateRange(for: syllabus)
        var addedCount = 0

        for session in syllabus.classSessions ?? [] {
            addedCount += try saveClassMeeting(session, from: syllabus, to: calendar, term: term)
        }

        return addedCount
    }

    func addClassMeeting(_ session: ClassSession, from syllabus: Syllabus) async throws -> Int {
        isSaving = true
        defer { isSaving = false }

        try await requestCalendarAccess()

        guard let calendar = eventStore.defaultCalendarForNewEvents else {
            throw CalendarWriterError.noWritableCalendar
        }

        return try saveClassMeeting(session, from: syllabus, to: calendar, term: semesterDateRange(for: syllabus))
    }

    func addScheduleTopics(from syllabus: Syllabus) async throws -> Int {
        isSaving = true
        defer { isSaving = false }

        try await requestCalendarAccess()

        guard let calendar = eventStore.defaultCalendarForNewEvents else {
            throw CalendarWriterError.noWritableCalendar
        }

        var addedCount = 0

        for topicEvent in SyllabusCalendarBuilder.topicEvents(for: syllabus) {
            addedCount += try saveTopicEvent(topicEvent, from: syllabus, to: calendar)
        }

        return addedCount
    }

    func addScheduleTopic(_ topic: Topic, from syllabus: Syllabus) async throws -> Int {
        isSaving = true
        defer { isSaving = false }

        try await requestCalendarAccess()

        guard let calendar = eventStore.defaultCalendarForNewEvents else {
            throw CalendarWriterError.noWritableCalendar
        }

        let term = semesterDateRange(for: syllabus)
        let anchorDate = firstTopicAnchorDate(for: syllabus, termStart: term.start)
        guard let date = topicDate(for: topic, anchorDate: anchorDate) else {
            return 0
        }

        let topicEvent = SyllabusCalendarEvent(
            id: "topic-\(topic.id.uuidString)",
            date: date,
            title: topic.topicName ?? "Schedule Topic",
            subtitle: topicSubtitle(for: topic),
            kind: .topic
        )

        return try saveTopicEvent(topicEvent, from: syllabus, to: calendar)
    }

    private func saveImportantDate(_ importantDate: ImportantDate, from syllabus: Syllabus, to calendar: EKCalendar) throws -> Int {
        guard let date = importantDate.dateIso.flatMap(Self.dateOnlyFormatter.date(from:)) else {
            return 0
        }

        let title = eventTitle(prefix: syllabus.courseCode, name: importantDate.event ?? "Important Date")
        let endDate = Calendar.current.date(byAdding: .day, value: 1, to: date) ?? date

        guard !eventExists(title: title, startDate: date, endDate: endDate) else {
            return 0
        }

        let event = EKEvent(eventStore: eventStore)
        event.calendar = calendar
        event.title = title
        event.startDate = date
        event.endDate = endDate
        event.isAllDay = true
        event.notes = eventNotes(for: syllabus, extra: importantDate.latePolicyPenalty)

        try eventStore.save(event, span: .thisEvent)
        return 1
    }

    private func saveClassMeeting(_ session: ClassSession, from syllabus: Syllabus, to calendar: EKCalendar, term: (start: Date, end: Date)) throws -> Int {
        guard let weekday = weekdayNumber(from: session.dayOfWeek),
              let startComponents = timeComponents(from: session.startTime24h),
              let endComponents = timeComponents(from: session.endTime24h),
              let firstDate = firstDate(on: weekday, in: term.start),
              let startDate = Calendar.current.date(
                bySettingHour: startComponents.hour,
                minute: startComponents.minute,
                second: 0,
                of: firstDate
              ),
              let endDate = Calendar.current.date(
                bySettingHour: endComponents.hour,
                minute: endComponents.minute,
                second: 0,
                of: firstDate
              ) else {
            return 0
        }

        let title = eventTitle(prefix: syllabus.courseCode, name: session.type ?? "Class")

        guard !eventExists(title: title, startDate: startDate, endDate: endDate) else {
            return 0
        }

        let event = EKEvent(eventStore: eventStore)
        event.calendar = calendar
        event.title = title
        event.startDate = startDate
        event.endDate = endDate
        event.notes = eventNotes(for: syllabus, extra: nil)

        let recurrenceEnd = EKRecurrenceEnd(end: term.end)
        let recurrenceRule = EKRecurrenceRule(
            recurrenceWith: .weekly,
            interval: 1,
            daysOfTheWeek: [EKRecurrenceDayOfWeek(dayOfTheWeek: EKWeekday(rawValue: weekday)!, weekNumber: 0)],
            daysOfTheMonth: nil,
            monthsOfTheYear: nil,
            weeksOfTheYear: nil,
            daysOfTheYear: nil,
            setPositions: nil,
            end: recurrenceEnd
        )
        event.addRecurrenceRule(recurrenceRule)

        try eventStore.save(event, span: .futureEvents)
        return 1
    }

    private func saveTopicEvent(_ topicEvent: SyllabusCalendarEvent, from syllabus: Syllabus, to calendar: EKCalendar) throws -> Int {
        let title = eventTitle(prefix: syllabus.courseCode, name: topicEvent.title)
        let endDate = Calendar.current.date(byAdding: .day, value: 1, to: topicEvent.date) ?? topicEvent.date

        guard !eventExists(title: title, startDate: topicEvent.date, endDate: endDate) else {
            return 0
        }

        let event = EKEvent(eventStore: eventStore)
        event.calendar = calendar
        event.title = title
        event.startDate = topicEvent.date
        event.endDate = endDate
        event.isAllDay = true
        event.notes = eventNotes(for: syllabus, extra: topicEvent.subtitle)

        try eventStore.save(event, span: .thisEvent)
        return 1
    }

    private func requestCalendarAccess() async throws {
        let granted = try await eventStore.requestFullAccessToEvents()

        if !granted {
            throw CalendarWriterError.accessDenied
        }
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

    private func eventNotes(for syllabus: Syllabus, extra: String?) -> String {
        var notes = ["Imported from iPhoneSyllabus."]

        if let courseTitle = syllabus.courseTitle {
            notes.append(courseTitle)
        }

        if let extra, !extra.isEmpty {
            notes.append(extra)
        }

        return notes.joined(separator: "\n")
    }

    private func semesterDateRange(for syllabus: Syllabus) -> (start: Date, end: Date) {
        let year = syllabus.semesterYear ?? Calendar.current.component(.year, from: Date())
        let season = syllabus.semesterSeason?.lowercased() ?? ""

        let startMonth: Int
        let startDay: Int
        let endMonth: Int
        let endDay: Int

        if season.contains("spring") {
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

    private func firstDate(on weekday: Int, in startDate: Date) -> Date? {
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

    private func firstTopicAnchorDate(for syllabus: Syllabus, termStart: Date) -> Date {
        let firstClassDates = (syllabus.classSessions ?? []).compactMap { session -> Date? in
            guard let weekday = weekdayNumber(from: session.dayOfWeek) else {
                return nil
            }

            return firstDate(on: weekday, in: termStart)
        }

        return firstClassDates.sorted().first ?? termStart
    }

    private func topicDate(for topic: Topic, anchorDate: Date) -> Date? {
        if let explicitDate = topic.weekOrDate.flatMap(Self.dateOnlyFormatter.date(from:)) {
            return explicitDate
        }

        guard let weekNumber = weekNumber(from: topic.weekOrDate), weekNumber > 0 else {
            return nil
        }

        return Calendar.current.date(byAdding: .day, value: (weekNumber - 1) * 7, to: anchorDate)
    }

    private func weekNumber(from value: String?) -> Int? {
        guard let value else {
            return nil
        }

        let digits = value.filter { $0.isNumber }
        return Int(digits)
    }

    private func topicSubtitle(for topic: Topic) -> String? {
        var parts: [String] = []

        if let weekOrDate = topic.weekOrDate, !weekOrDate.isEmpty {
            parts.append(weekOrDate)
        }

        if let tasks = topic.readingsOrTasks, !tasks.isEmpty {
            parts.append(tasks.prefix(3).joined(separator: ", "))
        }

        return parts.isEmpty ? nil : parts.joined(separator: " - ")
    }

    private func weekdayNumber(from day: String?) -> Int? {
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

    private func timeComponents(from time: String?) -> (hour: Int, minute: Int)? {
        guard let time else {
            return nil
        }

        let parts = time.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2 else {
            return nil
        }

        return (parts[0], parts[1])
    }

    private static let dateOnlyFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}

private enum CalendarWriterError: LocalizedError {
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
