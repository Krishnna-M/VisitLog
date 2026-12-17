//
//  VisitLogApp.swift
//  VisitLog
//
//  Created by Krishna Mistry on 17/12/26.
//

import SwiftUI
import SwiftData

@main
struct VisitLogApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Visit.self)
    }
}
