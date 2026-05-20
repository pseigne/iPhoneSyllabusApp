//
//  GlobalSyllabusStore.swift
//  iPhoneSyllabus
//
//  Created by Pierce Seigne on 5/19/26.
//

import Foundation
import Combine
import SwiftUI

enum AppRootTab: Hashable {
    case home
    case calendar
    case syllabus
}

final class GlobalSyllabusStore: ObservableObject {
    @Published var allSyllabi: [Syllabus] = []
    @Published var selectedSyllabus: Syllabus?
    @Published var selectedRootTab: AppRootTab = .home
    @Published var selectedTabTitle = "Information"

    private let uploadedSyllabiStorageKey = "uploadedSyllabi"

    var isShowingSemesterHome: Bool {
        selectedRootTab == .home
    }

    func loadBundledSyllabi(bundle: Bundle = .main) {
        guard let resourceURL = bundle.resourceURL,
              let enumerator = FileManager.default.enumerator(
                at: resourceURL,
                includingPropertiesForKeys: nil
              ) else {
            allSyllabi = []
            selectedSyllabus = nil
            return
        }

        let jsonURLs = enumerator
            .compactMap { $0 as? URL }
            .filter { $0.pathExtension == "json" }

        let decodedSyllabi = jsonURLs
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
            .compactMap { url -> Syllabus? in
                do {
                    let data = try Data(contentsOf: url)
                    return try JSONDecoder().decode(Syllabus.self, from: data)
                } catch {
                    print("Failed to load \(url.lastPathComponent): \(error)")
                    return nil
                }
            }

        let uploadedSyllabi = loadUploadedSyllabi()
        allSyllabi = decodedSyllabi + uploadedSyllabi

        if selectedSyllabus == nil {
            selectedSyllabus = allSyllabi.first
        }
    }

    func showSemesterHome() {
        selectedRootTab = .home
        selectedTabTitle = "Information"
    }

    func showSemesterCalendar() {
        selectedRootTab = .calendar
    }

    func showSyllabus(_ syllabus: Syllabus, tab: String? = nil) {
        selectedSyllabus = syllabus
        if let tab {
            selectedTabTitle = tab
        } else if selectedTabTitle.isEmpty {
            selectedTabTitle = "Information"
        }
        selectedRootTab = .syllabus
    }

    func addUploadedSyllabus(_ syllabus: Syllabus) {
        allSyllabi.append(syllabus)
        persistUploadedSyllabi(loadUploadedSyllabi() + [syllabus])
        showSyllabus(syllabus)
    }

    func accentColor(for syllabus: Syllabus?) -> Color {
        guard let syllabus,
              let index = allSyllabi.firstIndex(where: { $0.id == syllabus.id }),
              !AppTheme.syllabusAccentPalette.isEmpty else {
            return AppTheme.selectedBlue
        }

        return AppTheme.syllabusAccentPalette[index % AppTheme.syllabusAccentPalette.count]
    }

    private func loadUploadedSyllabi() -> [Syllabus] {
        guard let data = UserDefaults.standard.data(forKey: uploadedSyllabiStorageKey) else {
            return []
        }

        do {
            return try JSONDecoder().decode([Syllabus].self, from: data)
        } catch {
            print("Failed to load uploaded syllabi: \(error)")
            UserDefaults.standard.removeObject(forKey: uploadedSyllabiStorageKey)
            return []
        }
    }

    private func persistUploadedSyllabi(_ uploadedSyllabi: [Syllabus]) {
        do {
            let data = try JSONEncoder().encode(uploadedSyllabi)
            UserDefaults.standard.set(data, forKey: uploadedSyllabiStorageKey)
        } catch {
            print("Failed to persist uploaded syllabi: \(error)")
        }
    }
}

#if DEBUG
extension GlobalSyllabusStore {
    static var preview: GlobalSyllabusStore {
        let store = GlobalSyllabusStore()
        store.loadBundledSyllabi()
        return store
    }
}
#endif
