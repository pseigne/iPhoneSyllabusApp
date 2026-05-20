//
//  OverviewView.swift
//  iPhoneSyllabus
//
//  Created by Pierce Seigne on 5/19/26.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: GlobalSyllabusStore
    let syllabus: Syllabus
    var onUploadSyllabus: () -> Void = {}
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(selectedSection.title)
                            .font(.largeTitle.weight(.bold))
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.72)

                        if let code = syllabus.courseCode, !code.isEmpty {
                            Text(code)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(currentAccentColor)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                    }

                    Spacer(minLength: 0)

                    syllabusMenu
                        .padding(.top, 2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.top, 8)
                .padding(.bottom, 2)

                SyllabusSectionChips(selectedTabTitle: $store.selectedTabTitle, accentColor: currentAccentColor)
            }
            .background {
                LiquidGlassTopBarBackground()
                    .ignoresSafeArea(edges: .top)
            }

            Navigator(syllabus: syllabus, selectedTabTitle: $store.selectedTabTitle)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .tint(currentAccentColor)
                .pageAccentColor(currentAccentColor)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(AppTheme.screenBackground)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            if store.selectedTabTitle.isEmpty {
                store.selectedTabTitle = "Information"
            }
        }
    }

    private var syllabusMenu: some View {
        Menu {
            if store.allSyllabi.isEmpty {
                Text("No Syllabi")
            } else {
                ForEach(store.allSyllabi) { syllabus in
                    Button {
                        store.showSyllabus(syllabus)
                    } label: {
                        Label(
                            syllabusMenuTitle(for: syllabus),
                            systemImage: store.selectedSyllabus?.id == syllabus.id ? "checkmark.circle.fill" : "doc.text"
                        )
                    }
                }
            }

            Divider()

            Button {
                onUploadSyllabus()
            } label: {
                Label("Upload", systemImage: "plus.circle.fill")
            }
        } label: {
            Label("Home", systemImage: "house.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .padding(.horizontal, 12)
                .frame(height: 42)
                .background(.ultraThinMaterial)
                .clipShape(Capsule(style: .continuous))
                .overlay {
                    Capsule(style: .continuous)
                        .stroke(AppTheme.stroke, lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
    }

    private var selectedSection: SyllabusSection {
        SyllabusSection.section(for: store.selectedTabTitle)
    }

    private var currentAccentColor: Color {
        store.selectedTabTitle == "Calendar" ? .red : AppTheme.selectedBlue
    }

    private func syllabusMenuTitle(for syllabus: Syllabus) -> String {
        let title = syllabus.courseTitle ?? "Untitled Course"
        guard let code = syllabus.courseCode, !code.isEmpty else {
            return title
        }
        return "\(code) - \(title)"
    }
}

#if DEBUG
struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            if let csSyllabus = loadLocalSyllabus(named: "cs571") {
                HomeView(syllabus: csSyllabus)
                    .previewDisplayName("CS")
            }

            if let economicsSyllabus = loadLocalSyllabus(named: "econ") {
                HomeView(syllabus: economicsSyllabus)
                    .previewDisplayName("Economics")
            }
        }
    }
}
#endif
