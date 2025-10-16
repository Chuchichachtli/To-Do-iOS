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
    @Query(filter: #Predicate<TodoItem> { !$0.isCompleted }, sort: \TodoItem.createdAt, order: .reverse)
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
                let newTodo = TodoItem()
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
        }
    }
}

#Preview {
    TodoListView()
        .modelContainer(for: TodoItem.self, inMemory: true)
}
