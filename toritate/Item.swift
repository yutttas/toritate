//
//  Item.swift
//  toritate
//
//  Created by 島田侑汰 on 2026/01/08.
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
