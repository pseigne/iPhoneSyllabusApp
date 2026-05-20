//
//  SyllabusUploadService.swift
//  iPhoneSyllabus
//

import Foundation

enum SyllabusUploadError: LocalizedError {
    case invalidResponse
    case serverError(String)
    case unsupportedFile

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "The backend returned an invalid response."
        case .serverError(let message):
            return message
        case .unsupportedFile:
            return "Please upload a PDF syllabus."
        }
    }
}

struct SyllabusUploadService {
    // Matches the backend used by the web app. For local testing, change this to:
    // http://127.0.0.1:5001/upload
    private let uploadURL = URL(string: "https://syllabus-app-d5nll.ondigitalocean.app/upload")!

    func uploadSyllabus(from fileURL: URL) async throws -> Syllabus {
        guard fileURL.pathExtension.localizedCaseInsensitiveCompare("pdf") == .orderedSame else {
            throw SyllabusUploadError.unsupportedFile
        }

        let didAccessSecurityScope = fileURL.startAccessingSecurityScopedResource()
        defer {
            if didAccessSecurityScope {
                fileURL.stopAccessingSecurityScopedResource()
            }
        }

        let fileData = try Data(contentsOf: fileURL)
        let boundary = "Boundary-\(UUID().uuidString)"
        var request = URLRequest(url: uploadURL)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.httpBody = multipartBody(
            fileData: fileData,
            filename: fileURL.lastPathComponent,
            boundary: boundary
        )

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw SyllabusUploadError.invalidResponse
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            let backendError = try? JSONDecoder().decode(BackendUploadError.self, from: data)
            throw SyllabusUploadError.serverError(backendError?.error ?? "Upload failed with status \(httpResponse.statusCode).")
        }

        do {
            return try JSONDecoder().decode(Syllabus.self, from: data)
        } catch {
            throw SyllabusUploadError.serverError("The backend response could not be read as a syllabus.")
        }
    }

    private func multipartBody(fileData: Data, filename: String, boundary: String) -> Data {
        var body = Data()
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(filename)\"\r\n")
        body.append("Content-Type: application/pdf\r\n\r\n")
        body.append(fileData)
        body.append("\r\n--\(boundary)--\r\n")
        return body
    }
}

private struct BackendUploadError: Decodable {
    let error: String
}

private extension Data {
    mutating func append(_ string: String) {
        append(Data(string.utf8))
    }
}
