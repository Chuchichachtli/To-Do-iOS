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
    var title: String
    var content: String
    var isCompleted: Bool
    var reminder: Date?
    @Attribute(.externalStorage) var imageData: Data?
    var createdAt: Date
    var updatedAt: Date

    init(
        title: String = "",
        content: String = "",
        isCompleted: Bool = false,
        reminder: Date? = nil,
        imageData: Data? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.title = title
        self.content = content
        self.isCompleted = isCompleted
        self.reminder = reminder
        self.imageData = imageData
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
