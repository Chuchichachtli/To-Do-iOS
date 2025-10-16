//
//  Item.swift
//  deneme-1
//
//  Created by Baris Basmak on 16.10.25.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
