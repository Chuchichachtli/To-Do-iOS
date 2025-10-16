//
//  TodoDetailView.swift
//  deneme-1
//
//  Created by Baris Basmak on 16.10.25.
//

import SwiftUI
import SwiftData
import PhotosUI

struct TodoDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var todo: TodoItem

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var showReminderPicker = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Title Section
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Title")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        TextField("Enter title", text: $todo.title)
                            .textFieldStyle(.roundedBorder)
                            .onChange(of: todo.title) { _, _ in
                                todo.updatedAt = Date()
                            }
                    }

                    // Content Section
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notes")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        TextEditor(text: $todo.content)
                            .frame(minHeight: 200)
                            .padding(8)
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                            .onChange(of: todo.content) { _, _ in
                                todo.updatedAt = Date()
                            }
                    }

                    // Image Section
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Image")
                            .font(.headline)
                            .foregroundStyle(.secondary)

                        if let imageData = todo.imageData,
                           let uiImage = UIImage(data: imageData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 300)
                                .cornerRadius(8)

                            Button(role: .destructive) {
                                withAnimation {
                                    todo.imageData = nil
                                    todo.updatedAt = Date()
                                }
                            } label: {
                                Label("Remove Image", systemImage: "trash")
                            }
                        }

                        PhotosPicker(selection: $selectedPhoto, matching: .images) {
                            Label("Add Image", systemImage: "photo")
                        }
                        .onChange(of: selectedPhoto) { _, newValue in
                            Task {
                                if let data = try? await newValue?.loadTransferable(type: Data.self) {
                                    todo.imageData = data
                                    todo.updatedAt = Date()
                                }
                            }
                        }
                    }

                    // Reminder Section
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Reminder")
                            .font(.headline)
                            .foregroundStyle(.secondary)

                        if let reminder = todo.reminder {
                            HStack {
                                Image(systemName: "bell.fill")
                                Text(reminder, style: .date)
                                Text(reminder, style: .time)
                                Spacer()
                                Button(role: .destructive) {
                                    withAnimation {
                                        todo.reminder = nil
                                        todo.updatedAt = Date()
                                    }
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                        }

                        Button(action: {
                            showReminderPicker.toggle()
                        }) {
                            Label(todo.reminder == nil ? "Add Reminder" : "Change Reminder", systemImage: "bell")
                        }

                        if showReminderPicker {
                            DatePicker("Select date and time", selection: Binding(
                                get: { todo.reminder ?? Date() },
                                set: { newDate in
                                    todo.reminder = newDate
                                    todo.updatedAt = Date()
                                }
                            ), displayedComponents: [.date, .hourAndMinute])
                            .datePickerStyle(.graphical)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("To Do")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var todo = TodoItem(title: "Sample Todo", content: "This is a sample note")

    TodoDetailView(todo: todo)
        .modelContainer(for: TodoItem.self, inMemory: true)
}
