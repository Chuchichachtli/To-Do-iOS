//
//  CompletedListView.swift
//  deneme-1
//
//  Created by Baris Basmak on 16.10.25.
//

import SwiftUI
import SwiftData

struct CompletedListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<TodoItem> { $0.isCompleted }, sort: \TodoItem.updatedAt, order: .reverse)
    private var completedTodos: [TodoItem]

    @State private var selectedTodo: TodoItem?
    @State private var isEditMode = false

    var body: some View {
        listContent
            .navigationTitle("Completed")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {
                        isEditMode.toggle()
                    }) {
                        Text(isEditMode ? "Done" : "Edit")
                    }
                }
            }
            .sheet(item: $selectedTodo) { todo in
                TodoDetailView(todo: todo)
            }
    }

    private var listContent: some View {
        List {
            ForEach(completedTodos) { todo in
                Button(action: {
                    selectedTodo = todo
                }) {
                    CompletedTodoRowView(todo: todo)
                }
                .buttonStyle(.plain)
            }
            .onDelete(perform: deleteTodos)
        }
        .environment(\.editMode, Binding.constant(isEditMode ? .active : .inactive))
    }

    private func deleteTodos(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(completedTodos[index])
            }
        }
    }
}

struct CompletedTodoRowView: View {
    @Bindable var todo: TodoItem

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(todo.title.isEmpty ? "Untitled" : todo.title)
                    .font(.headline)
                    .strikethrough()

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
                    todo.isCompleted = false
                    todo.updatedAt = Date()
                }
            }) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.green)
            }
            .buttonStyle(.plain)
        }
        .contentShape(Rectangle())
    }
}

#Preview {
    NavigationStack {
        CompletedListView()
            .modelContainer(for: TodoItem.self, inMemory: true)
    }
}
