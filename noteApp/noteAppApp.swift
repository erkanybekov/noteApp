//
//  noteAppApp.swift
//  noteApp
//
//  Created by Erlan Kanybekov on 8/19/25.
//

import SwiftUI

@main
struct noteAppApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView()
                .frame(minWidth: 320, minHeight: 400)
        }
        .windowResizability(.contentSize)
        .modelContainer(for: [Note.self, NoteCategory.self])
    }
}
