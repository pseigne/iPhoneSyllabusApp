//
//  ContentView.swift
//  iPhoneSyllabus
//
//  Created by Pierce Seigne on 5/19/26.
//

import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var store: GlobalSyllabusStore
    @State private var isShowingFileImporter = false
    @State private var isUploadingSyllabus = false
    @State private var uploadErrorMessage: String?

    private let uploadService = SyllabusUploadService()

    var body: some View {
        ZStack {
            NavigationStack {
                if let selectedSyllabus = store.selectedSyllabus ?? store.allSyllabi.first {
                    HomeView(syllabus: selectedSyllabus) {
                        haptic(.light)
                        isShowingFileImporter = true
                    }
                } else {
                    noSyllabiView
                }
            }

            if isUploadingSyllabus {
                uploadingOverlay
                    .zIndex(1)
            }
        }
        .fileImporter(
            isPresented: $isShowingFileImporter,
            allowedContentTypes: [.pdf],
            allowsMultipleSelection: false
        ) { result in
            handleFileImport(result)
        }
        .alert("Upload Failed", isPresented: uploadErrorBinding) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(uploadErrorMessage ?? "Something went wrong.")
        }
        .onAppear {
            if store.selectedSyllabus == nil {
                store.selectedSyllabus = store.allSyllabi.first
            }
            store.selectedRootTab = .syllabus
        }
    }

    private var uploadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.18)
                .ignoresSafeArea()

            VStack(spacing: 12) {
                ProgressView()
                    .tint(AppTheme.selectedBlue)

                Text("Analyzing syllabus...")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)

                Text("This can take a moment.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(20)
            .frame(width: 230)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .pressableCardShadow(radius: 16, x: 0, y: 8)
        }
    }

    private var uploadErrorBinding: Binding<Bool> {
        Binding(
            get: { uploadErrorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    uploadErrorMessage = nil
                }
            }
        )
    }

    private func handleFileImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else {
                return
            }
            uploadSyllabus(from: url)
        case .failure(let error):
            uploadErrorMessage = error.localizedDescription
        }
    }

    private func uploadSyllabus(from url: URL) {
        isUploadingSyllabus = true

        Task {
            do {
                let syllabus = try await uploadService.uploadSyllabus(from: url)
                await MainActor.run {
                    store.addUploadedSyllabus(syllabus)
                    isUploadingSyllabus = false
                    haptic(.medium)
                }
            } catch {
                await MainActor.run {
                    isUploadingSyllabus = false
                    uploadErrorMessage = error.localizedDescription
                    haptic(.medium)
                }
            }
        }
    }

    private func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }

    private var noSyllabiView: some View {
        VStack(spacing: 18) {
            ContentUnavailableView(
                "No Syllabi",
                systemImage: "doc.text",
                description: Text("Upload a PDF syllabus to analyze it.")
            )

            Button {
                haptic(.light)
                isShowingFileImporter = true
            } label: {
                Label("Upload Syllabus", systemImage: "plus.circle.fill")
                    .font(.headline.weight(.semibold))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.selectedBlue)
            .disabled(isUploadingSyllabus)
        }
        .padding()
    }
}

#if DEBUG
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(GlobalSyllabusStore.preview)
    }
}
#endif
