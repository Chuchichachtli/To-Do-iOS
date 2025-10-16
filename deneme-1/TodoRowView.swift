//
//  TodoRowView.swift
//  deneme-1
//
//  Created by Baris Basmak on 16.10.25.
//

import SwiftUI

struct TodoRowView: View {
    @Bindable var todo: TodoItem

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(todo.title.isEmpty ? "Untitled" : todo.title)
                    .font(.headline)

                if let reminder = todo.reminder {
                    HStack(spacing: 4) {
                        Image(systemName: "bell.fill")
                            .font(.caption)
                        Text(reminder, style: .date)
                            .font(.caption)
                    }
                    .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Button(action: {
                withAnimation {
                    todo.isCompleted.toggle()
                    todo.updatedAt = Date()
                }
            }) {
                Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(todo.isCompleted ? .green : .gray)
            }
            .buttonStyle(.plain)
        }
        .contentShape(Rectangle())
    }
}
