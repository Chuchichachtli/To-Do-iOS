//
//  TodoItem.swift
//  deneme-1
//
//  Created by Baris Basmak on 16.10.25.
//

import Foundation
import SwiftData

@Model
final class TodoItem {
    var id: UUID
    var title: String
    var content: String
    var isCompleted: Bool
    var reminder: Date?
    var imageData: Data?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String = "",
        content: String = "",
        isCompleted: Bool = false,
        reminder: Date? = nil,
        imageData: Data? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.isCompleted = isCompleted
        self.reminder = reminder
        self.imageData = imageData
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
