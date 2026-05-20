//
//  iPhoneSyllabusApp.swift
//  iPhoneSyllabus
//
//  Created by Pierce Seigne on 5/19/26.
//

import SwiftUI

@main
struct iPhoneSyllabusApp: App {
    
    @StateObject private var globalStore = GlobalSyllabusStore()
    
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(globalStore)
                .task {
                    globalStore.loadBundledSyllabi()
                }
        }
    }
}
