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
    @Binding var inlineImages: [String: Data]
    var onUpdate: () -> Void = {}

    @State private var isEditMode = false
    @FocusState private var isFocused: Bool
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var showImagePicker = false
    @State private var selection: Range<String.Index>?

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
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(parseMarkdownWithImages(), id: \.id) { element in
                            switch element {
                            case .text(let content):
                                Text(LocalizedStringKey(content))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .textSelection(.enabled)
                            case .image(let imageId):
                                if let imageData = inlineImages[imageId],
                                   let uiImage = UIImage(data: imageData) {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(maxWidth: .infinity)
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }
                    .padding()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .photosPicker(isPresented: $showImagePicker, selection: $selectedPhotoItem, matching: .images)
        .onChange(of: selectedPhotoItem) { _, newValue in
            Task {
                if let data = try await newValue?.loadTransferable(type: Data.self) {
                    let imageId = UUID().uuidString
                    inlineImages[imageId] = data
                    insertAtNewLine("![image](\(imageId))")
                    onUpdate()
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
        // Try to get selected text from UITextView
        if let textView = findTextView(),
           let selectedRange = textView.selectedTextRange,
           let selectedText = textView.text(in: selectedRange),
           !selectedText.isEmpty {
            // Wrap the selected text
            textView.replace(selectedRange, withText: "\(prefix)\(selectedText)\(suffix)")
            text = textView.text
        } else {
            // No selection, append placeholder text
            if !text.isEmpty && !text.hasSuffix("\n") {
                text += "\n"
            }
            text += "\(prefix)text\(suffix)"
        }
        isFocused = true
    }

    private func findTextView() -> UITextView? {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            return nil
        }
        return findTextView(in: window)
    }

    private func findTextView(in view: UIView) -> UITextView? {
        if let textView = view as? UITextView {
            return textView
        }
        for subview in view.subviews {
            if let found = findTextView(in: subview) {
                return found
            }
        }
        return nil
    }

    private func parseMarkdownWithImages() -> [MarkdownElement] {
        var elements: [MarkdownElement] = []
        let pattern = "!\\[([^\\]]*)\\]\\(([^\\)]*)\\)"

        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return [.text(text.isEmpty ? "*No content*" : text)]
        }

        let nsString = text as NSString
        let matches = regex.matches(in: text, range: NSRange(location: 0, length: nsString.length))

        var lastIndex = 0
        for match in matches {
            // Add text before image
            if match.range.location > lastIndex {
                let textRange = NSRange(location: lastIndex, length: match.range.location - lastIndex)
                let textContent = nsString.substring(with: textRange)
                if !textContent.isEmpty {
                    elements.append(.text(textContent))
                }
            }

            // Add image
            if match.numberOfRanges > 2 {
                let imageIdRange = match.range(at: 2)
                let imageId = nsString.substring(with: imageIdRange)
                elements.append(.image(imageId))
            }

            lastIndex = match.range.location + match.range.length
        }

        // Add remaining text
        if lastIndex < nsString.length {
            let remainingText = nsString.substring(from: lastIndex)
            if !remainingText.isEmpty {
                elements.append(.text(remainingText))
            }
        }

        if elements.isEmpty {
            return [.text(text.isEmpty ? "*No content*" : text)]
        }

        return elements
    }
}

enum MarkdownElement {
    case text(String)
    case image(String)

    var id: String {
        switch self {
        case .text(let content):
            return "text_\(content.hashValue)"
        case .image(let id):
            return "image_\(id)"
        }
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
    @Previewable @State var images: [String: Data] = [:]
    MarkdownEditorView(text: $text, inlineImages: $images)
}
