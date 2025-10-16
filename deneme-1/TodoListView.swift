//
//  TodoListView.swift
//  deneme-1
//
//  Created by Baris Basmak on 16.10.25.
//

import SwiftUI
import SwiftData

struct TodoListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<TodoItem> { !$0.isCompleted }, sort: \TodoItem.order, order: .forward)
    private var todos: [TodoItem]

    @State private var selectedTodo: TodoItem?
    @State private var isEditMode = false
    @State private var isCreatingNew = false

    var body: some View {
        NavigationStack {
            listContent
                .navigationTitle("My To Dos")
                .toolbar(content: toolbarContent)
                .sheet(item: $selectedTodo) { todo in
                    TodoDetailView(todo: todo, isNew: isCreatingNew, onSave: {
                        if isCreatingNew {
                            modelContext.insert(todo)
                            isCreatingNew = false
                        }
                    }, onCancel: {
                        isCreatingNew = false
                    })
                }
                .onAppear {
                    initializeOrderIfNeeded()
                }
        }
    }

    private var listContent: some View {
        List {
            ForEach(todos) { todo in
                Button(action: {
                    selectedTodo = todo
                }) {
                    TodoRowView(todo: todo)
                }
                .buttonStyle(.plain)
            }
            .onDelete(perform: deleteTodos)
            .onMove(perform: moveTodos)
        }
        .environment(\.editMode, Binding.constant(isEditMode ? .active : .inactive))
    }

    @ToolbarContentBuilder
    private func toolbarContent() -> some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            NavigationLink(destination: CompletedListView()) {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                    Text("Completed")
                }
                .font(.subheadline)
            }
        }

        ToolbarItemGroup(placement: .topBarTrailing) {
            Button {
                let newTodo = TodoItem(order: todos.count)
                selectedTodo = newTodo
                isCreatingNew = true
            } label: {
                Image(systemName: "plus")
            }

            Button(action: {
                isEditMode.toggle()
            }) {
                Text(isEditMode ? "Done" : "Edit")
            }
        }
    }

    private func deleteTodos(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(todos[index])
            }
            // Reorder remaining todos
            updateOrderAfterChange()
        }
    }

    private func moveTodos(from source: IndexSet, to destination: Int) {
        // Create a mutable copy of the todos array
        var reorderedTodos = Array(todos)
        reorderedTodos.move(fromOffsets: source, toOffset: destination)

        // Update the order property for all todos
        for (index, todo) in reorderedTodos.enumerated() {
            todo.order = index
        }
    }

    private func updateOrderAfterChange() {
        // Reorder all remaining todos
        for (index, todo) in todos.enumerated() {
            todo.order = index
        }
    }

    private func initializeOrderIfNeeded() {
        // Check if todos need order initialization
        // This handles migration from versions without the order property
        let needsInitialization = todos.contains { $0.order == 0 && todos.count > 1 } ||
                                   (todos.count > 0 && Set(todos.map { $0.order }).count != todos.count)

        if needsInitialization {
            // Sort by createdAt to preserve original order, then assign new order values
            let sortedTodos = todos.sorted { $0.createdAt > $1.createdAt }
            for (index, todo) in sortedTodos.enumerated() {
                todo.order = index
            }
        }
    }
}

#Preview {
    TodoListView()
        .modelContainer(for: TodoItem.self, inMemory: true)
}
