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

    var isNew: Bool = false
    var onSave: () -> Void = {}
    var onCancel: () -> Void = {}

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var showReminderPicker = false
    @State private var showValidationAlert = false
    @State private var imageLoadError: String?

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
                        MarkdownEditorView(
                            text: $todo.content,
                            inlineImages: Binding(
                                get: { todo.inlineImagesDictionary },
                                set: { todo.inlineImagesDictionary = $0 }
                            ),
                            onUpdate: {
                                todo.updatedAt = Date()
                            },
                            isNewTodo: isNew
                        )
                        .frame(minHeight: 300)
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
                            ZStack(alignment: .topTrailing) {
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
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.title3)
                                        .foregroundStyle(.white)
                                        .background(Circle().fill(.red))
                                }
                                .padding(8)
                            }
                        }

                        PhotosPicker(selection: $selectedPhoto, matching: .images) {
                            Label("Add Image", systemImage: "photo")
                        }
                        .onChange(of: selectedPhoto) { _, newValue in
                            Task {
                                do {
                                    if let data = try await newValue?.loadTransferable(type: Data.self) {
                                        // Compress image if needed
                                        if let uiImage = UIImage(data: data) {
                                            let maxSize: CGFloat = 1024
                                            let compressedData = compressImage(uiImage, maxSize: maxSize)
                                            todo.imageData = compressedData
                                            todo.updatedAt = Date()
                                        } else {
                                            todo.imageData = data
                                            todo.updatedAt = Date()
                                        }
                                    }
                                } catch {
                                    imageLoadError = "Failed to load image: \(error.localizedDescription)"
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
                            showReminderPicker = true
                        }) {
                            Label(todo.reminder == nil ? "Add Reminder" : "Change Reminder", systemImage: "bell")
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(isNew ? "New To Do" : "To Do")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if isNew {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            onCancel()
                            dismiss()
                        }
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        if isNew {
                            if todo.title.trimmingCharacters(in: .whitespaces).isEmpty {
                                showValidationAlert = true
                                return
                            }
                            onSave()
                        }
                        dismiss()
                    }
                }
            }
            .alert("Title Required", isPresented: $showValidationAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Please enter a title for your to-do item.")
            }
            .alert("Image Error", isPresented: Binding(
                get: { imageLoadError != nil },
                set: { if !$0 { imageLoadError = nil } }
            )) {
                Button("OK", role: .cancel) { imageLoadError = nil }
            } message: {
                Text(imageLoadError ?? "Failed to load image")
            }
            .sheet(isPresented: $showReminderPicker) {
                ReminderPickerView(selectedDate: Binding(
                    get: { todo.reminder ?? Date() },
                    set: { newDate in
                        todo.reminder = newDate
                        todo.updatedAt = Date()
                    }
                ))
            }
        }
    }

    private func compressImage(_ image: UIImage, maxSize: CGFloat) -> Data? {
        var compression: CGFloat = 1.0
        var imageData = image.jpegData(compressionQuality: compression)
        let maxBytes = 5 * 1024 * 1024 // 5MB max

        // Resize if dimensions are too large
        var resizedImage = image
        if image.size.width > maxSize || image.size.height > maxSize {
            let ratio = min(maxSize / image.size.width, maxSize / image.size.height)
            let newSize = CGSize(width: image.size.width * ratio, height: image.size.height * ratio)
            UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
            image.draw(in: CGRect(origin: .zero, size: newSize))
            resizedImage = UIGraphicsGetImageFromCurrentImageContext() ?? image
            UIGraphicsEndImageContext()
            imageData = resizedImage.jpegData(compressionQuality: compression)
        }

        // Compress if file size is too large
        while let data = imageData, data.count > maxBytes && compression > 0.1 {
            compression -= 0.1
            imageData = resizedImage.jpegData(compressionQuality: compression)
        }

        return imageData
    }
}

#Preview {
    @Previewable @State var todo = TodoItem(title: "Sample Todo", content: "This is a sample note")

    TodoDetailView(todo: todo, isNew: false, onSave: {}, onCancel: {})
        .modelContainer(for: TodoItem.self, inMemory: true)
}
