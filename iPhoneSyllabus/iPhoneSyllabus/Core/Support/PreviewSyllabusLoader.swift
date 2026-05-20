//
//  tester.swift
//  iPhoneSyllabus
//
//  Created by Pierce Seigne on 5/19/26.
//



import Foundation

func loadLocalSyllabus(named filename: String, bundle: Bundle = .main) -> Syllabus? {
    guard let resourceURL = bundle.resourceURL,
          let enumerator = FileManager.default.enumerator(
            at: resourceURL,
            includingPropertiesForKeys: nil
          ) else {
        print("⚠️ Could not find \(filename).json in bundle \(bundle)")
        return nil
    }

    let url = enumerator
        .compactMap { $0 as? URL }
        .first { $0.deletingPathExtension().lastPathComponent == filename && $0.pathExtension == "json" }

    guard let url else {
        print("⚠️ Could not find \(filename).json in bundle \(bundle)")
        return nil
    }

    do {
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        // CodingKeys are already defined in your models, so default decoder is fine.
        return try decoder.decode(Syllabus.self, from: data)
    } catch {
        print("⚠️ Failed to decode \(filename).json: \(error)")
        return nil
    }
}
