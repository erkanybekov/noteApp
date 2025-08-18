//
//  Note.swift
//  noteApp
//
//  Created by Erlan Kanybekov on 8/19/25.
//

import SwiftData
import SwiftUI

@Model
class Note {
    var content: String
    var isFavourite: Bool = false
    var category: NoteCategory?
    
    init(content: String, category: NoteCategory? = nil) {
        self.content = content
        self.category = category
    }
}
