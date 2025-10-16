//
//  deneme_1App.swift
//  deneme-1
//
//  Created by Baris Basmak on 16.10.25.
//

import SwiftUI
import SwiftData

@main
struct deneme_1App: App {
    @State private var modelContainer: ModelContainer?
    @State private var showError = false
    @State private var errorMessage = ""

    init() {
        do {
            let schema = Schema([
                TodoItem.self,
            ])
            let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            _modelContainer = State(initialValue: container)
        } catch {
            _showError = State(initialValue: true)
            _errorMessage = State(initialValue: "Failed to initialize database: \(error.localizedDescription)")
        }
    }

    var body: some Scene {
        WindowGroup {
            if let modelContainer = modelContainer {
                ContentView()
                    .modelContainer(modelContainer)
            } else {
                ErrorView(message: errorMessage)
            }
        }
    }
}

struct ErrorView: View {
    let message: String

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 60))
                .foregroundStyle(.red)

            Text("Database Error")
                .font(.title)
                .fontWeight(.bold)

            Text(message)
                .font(.body)
                .multilineTextAlignment(.center)
                .padding()

            Text("Please restart the app or contact support if the problem persists.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding()
        }
        .padding()
    }
}
