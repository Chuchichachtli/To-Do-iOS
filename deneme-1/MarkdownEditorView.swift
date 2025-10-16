//
//  MarkdownEditorView.swift
//  deneme-1
//
//  Created by Baris Basmak on 16.10.25.
//

import SwiftUI
import PhotosUI

struct MarkdownEditorView: View {
    @Binding var text: String
    @FocusState private var isFocused: Bool
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var showImagePicker = false

    var body: some View {
        VStack(spacing: 0) {
            // Formatting Toolbar
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    FormatButton(icon: "bold", title: "Bold") {
                        insertFormatting("**", "**")
                    }

                    FormatButton(icon: "italic", title: "Italic") {
                        insertFormatting("_", "_")
                    }

                    FormatButton(icon: "strikethrough", title: "Strikethrough") {
                        insertFormatting("~~", "~~")
                    }

                    Divider()
                        .frame(height: 20)

                    FormatButton(icon: "number", title: "Ordered List") {
                        insertText("1. ")
                    }

                    FormatButton(icon: "list.bullet", title: "Bullet List") {
                        insertText("- ")
                    }

                    FormatButton(icon: "checklist", title: "Task") {
                        insertText("- [ ] ")
                    }

                    Divider()
                        .frame(height: 20)

                    FormatButton(icon: "link", title: "Link") {
                        insertFormatting("[", "](url)")
                    }

                    FormatButton(icon: "number.square", title: "Code") {
                        insertFormatting("`", "`")
                    }

                    FormatButton(icon: "photo", title: "Image") {
                        showImagePicker = true
                    }
                }
                .padding(.horizontal)
            }
            .frame(height: 44)
            .background(Color(.systemGray6))

            // Text Editor
            TextEditor(text: $text)
                .focused($isFocused)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .scrollContentBackground(.hidden)
        }
        .photosPicker(isPresented: $showImagePicker, selection: $selectedPhotoItem, matching: .images)
        .onChange(of: selectedPhotoItem) { _, newValue in
            Task {
                if let data = try? await newValue?.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    // In a real app, you'd upload this and get a URL
                    // For now, we'll just insert markdown image syntax
                    insertText("![image](image-url)")
                }
            }
        }
    }

    private func insertText(_ insertString: String) {
        text += insertString
        isFocused = true
    }

    private func insertFormatting(_ prefix: String, _ suffix: String) {
        // Simple implementation: add formatting at the end
        text += "\(prefix)text\(suffix)"
        isFocused = true
    }
}

struct FormatButton: View {
    let icon: String
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Image(systemName: icon)
                    .font(.system(size: 16))
            }
            .frame(minWidth: 40)
            .foregroundStyle(.primary)
        }
        .accessibilityLabel(title)
    }
}

#Preview {
    @Previewable @State var text = "# Hello\n\nThis is **markdown** text!"
    MarkdownEditorView(text: $text)
}
