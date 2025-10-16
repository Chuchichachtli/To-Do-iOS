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
    @State private var isEditMode = false
    @FocusState private var isFocused: Bool
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var showImagePicker = false

    var body: some View {
        VStack(spacing: 0) {
            // Mode Toggle and Formatting Toolbar
            HStack {
                Button(action: {
                    isEditMode.toggle()
                    if isEditMode {
                        isFocused = true
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: isEditMode ? "eye" : "pencil")
                        Text(isEditMode ? "Preview" : "Edit")
                    }
                    .font(.caption)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(.systemGray5))
                    .cornerRadius(6)
                }
                .buttonStyle(.plain)

                if isEditMode {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            FormatButton(icon: "bold", title: "Bold") {
                                wrapSelection("**", "**")
                            }

                            FormatButton(icon: "italic", title: "Italic") {
                                wrapSelection("*", "*")
                            }

                            FormatButton(icon: "strikethrough", title: "Strikethrough") {
                                wrapSelection("~~", "~~")
                            }

                            Divider()
                                .frame(height: 20)

                            FormatButton(icon: "number", title: "Ordered List") {
                                insertAtNewLine("1. ")
                            }

                            FormatButton(icon: "list.bullet", title: "Bullet List") {
                                insertAtNewLine("- ")
                            }

                            FormatButton(icon: "checklist", title: "Task") {
                                insertAtNewLine("- [ ] ")
                            }

                            Divider()
                                .frame(height: 20)

                            FormatButton(icon: "number.square", title: "Code") {
                                wrapSelection("`", "`")
                            }

                            FormatButton(icon: "photo", title: "Image") {
                                showImagePicker = true
                            }
                        }
                    }
                }

                Spacer()
            }
            .padding(.horizontal)
            .frame(height: 44)
            .background(Color(.systemGray6))

            // Content Area
            if isEditMode {
                TextEditor(text: $text)
                    .focused($isFocused)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .scrollContentBackground(.hidden)
                    .font(.body)
            } else {
                ScrollView {
                    Text(LocalizedStringKey(text.isEmpty ? "*No content*" : text))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .textSelection(.enabled)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .photosPicker(isPresented: $showImagePicker, selection: $selectedPhotoItem, matching: .images)
        .onChange(of: selectedPhotoItem) { _, newValue in
            Task {
                if let data = try? await newValue?.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    insertAtNewLine("![image](image-url)")
                }
            }
        }
        .onAppear {
            isEditMode = true
        }
    }

    private func insertAtNewLine(_ insertString: String) {
        if !text.isEmpty && !text.hasSuffix("\n") {
            text += "\n"
        }
        text += insertString
        isFocused = true
    }

    private func wrapSelection(_ prefix: String, _ suffix: String) {
        text += "\(prefix)selected text\(suffix)"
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
