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
    @Attribute(.externalStorage) var inlineImages: Data?
    var createdAt: Date
    var updatedAt: Date
    var order: Int

    init(
        title: String = "",
        content: String = "",
        isCompleted: Bool = false,
        reminder: Date? = nil,
        imageData: Data? = nil,
        inlineImages: Data? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        order: Int = 0
    ) {
        self.title = title
        self.content = content
        self.isCompleted = isCompleted
        self.reminder = reminder
        self.imageData = imageData
        self.inlineImages = inlineImages
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.order = order
    }

    var inlineImagesDictionary: [String: Data] {
        get {
            guard let data = inlineImages else { return [:] }
            return (try? JSONDecoder().decode([String: Data].self, from: data)) ?? [:]
        }
        set {
            inlineImages = try? JSONEncoder().encode(newValue)
        }
    }
}
