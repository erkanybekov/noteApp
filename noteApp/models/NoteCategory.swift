//
//  NoteCategory.swift
//  noteApp
//
//  Created by Erlan Kanybekov on 8/19/25.
//

import SwiftData
import SwiftUI

@Model
class NoteCategory {
    var categoryTitle: String
    @Relationship(deleteRule: .cascade, inverse: \Note.category)
    var notes: [Note]?
    
    init(categoryTitle: String) {
        self.categoryTitle = categoryTitle
    }
}
