//
//  Syllabus.swift
//  iPhoneSyllabus
//
//  Created by Pierce Seigne on 5/19/26.
//

import Foundation

struct Syllabus: Codable, Identifiable {
    var id = UUID() // Generated locally for SwiftUI iteration
    
    let universityName: String?
    let courseCode: String?
    let courseTitle: String?
    let credits: String?
    let courseDescription: String?
    let courseSummary: String?
    let learningOutcomes: String?
    let whatYouWillLearn: String?
    let gradingScheme: String?
    let semesterYear: Int?
    let semesterSeason: String?
    
    let staff: [Staff]?
    let classSessions: [ClassSession]?
    let gradeMakeup: [GradeMakeup]?
    let gradeCutoffs: [GradeCutoff]?
    let importantDates: [ImportantDate]?
    let scheduleOfTopics: [Topic]?
    let policies: [Policy]?
    let resources: [Resource]?
    
    let expectedHoursPerWeek: String?
    let additionalNotes: String?

    // Map snake_case JSON keys to camelCase Swift properties
    enum CodingKeys: String, CodingKey {
        case universityName = "university_name"
        case courseCode = "course_code"
        case courseTitle = "course_title"
        case credits
        case courseDescription = "course_description"
        case courseSummary = "course_summary"
        case learningOutcomes = "learning_outcomes"
        case whatYouWillLearn = "what_you_will_learn"
        case gradingScheme = "grading_scheme"
        case semesterYear = "semester_year"
        case semesterSeason = "semester_season"
        case staff
        case classSessions = "class_sessions"
        case gradeMakeup = "grade_makeup"
        case gradeCutoffs = "grade_cutoffs"
        case importantDates = "important_dates"
        case scheduleOfTopics = "schedule_of_topics"
        case policies
        case resources
        case expectedHoursPerWeek = "expected_hours_per_week"
        case additionalNotes = "additional_notes"
    }
}

// MARK: - Sub-Models

struct Staff: Codable, Identifiable {
    var id = UUID()
    
    let name: String?
    let role: String?
    let email: String?
    let phone: String?
    let office: String?
    let officeHours: String?
    let communicationPreference: String?
    
    enum CodingKeys: String, CodingKey {
        case name, role, email, phone, office, officeHours
        case communicationPreference = "communication_preference"
    }
}

struct ClassSession: Codable, Identifiable {
    var id = UUID()
    
    let type: String?
    let dayOfWeek: String?
    let startTime24h: String?
    let endTime24h: String?
    
    enum CodingKeys: String, CodingKey {
        case type
        case dayOfWeek = "day_of_week"
        case startTime24h = "start_time_24h"
        case endTime24h = "end_time_24h"
    }
}

struct GradeMakeup: Codable, Identifiable {
    var id = UUID()
    
    let assignmentCategory: String?
    let count: Int?
    let weightPercentage: Double?
    let totalPoints: Double?
    let dropLowest: Int?
    
    enum CodingKeys: String, CodingKey {
        case assignmentCategory = "assignment_category"
        case count
        case weightPercentage = "weight_percentage"
        case totalPoints = "total_points"
        case dropLowest = "drop_lowest"
    }
}

struct GradeCutoff: Codable, Identifiable {
    var id = UUID()
    
    let letterGrade: String?
    let minPercent: Double?
    let maxPercent: Double?
    
    enum CodingKeys: String, CodingKey {
        case letterGrade = "letter_grade"
        case minPercent = "min_percent"
        case maxPercent = "max_percent"
    }
}

struct ImportantDate: Codable, Identifiable {
    var id = UUID()
    
    let event: String?
    let dateIso: String?
    let isDeadline: Bool?
    let gracePeriodHours: Int?
    let latePolicyPenalty: String?
    
    enum CodingKeys: String, CodingKey {
        case event
        case dateIso = "date_iso"
        case isDeadline = "is_deadline"
        case gracePeriodHours = "grace_period_hours"
        case latePolicyPenalty = "late_policy_penalty"
    }
}

struct Topic: Codable, Identifiable {
    var id = UUID()
    
    let weekOrDate: String?
    let topicName: String?
    let readingsOrTasks: [String]?
    
    enum CodingKeys: String, CodingKey {
        case weekOrDate = "week_or_date"
        case topicName = "topic_name"
        case readingsOrTasks = "readings_or_tasks"
    }
}

struct Policy: Codable, Identifiable {
    var id = UUID()
    
    let policyName: String?
    let summary: String?
    
    enum CodingKeys: String, CodingKey {
        case policyName = "policy_name"
        case summary
    }
}

struct Resource: Codable, Identifiable {
    var id = UUID()
    
    let name: String?
    let resourceType: String?
    let isbn: String?
    let link: String?
    let details: String?
    
    enum CodingKeys: String, CodingKey {
        case name
        case resourceType = "resource_type"
        case isbn, link, details
    }
}
