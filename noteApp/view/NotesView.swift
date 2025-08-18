//
//  NotesView.swift
//  noteApp
//
//  Created by Erlan Kanybekov on 8/19/25.
//
import SwiftUI
import SwiftData

struct NotesView: View {
    var category: String
    
    var allCategories: [NoteCategory]
    
    @Query private var notes: [Note]
    
    @FocusState private var isKeyboardEnabled: Bool
    
    @Environment(\.modelContext) private var context
    
    init(category: Binding<String?>, allCategories: [NoteCategory]) {
        let categoryValue = category.wrappedValue ?? "All notes"
        self.category = categoryValue
        self.allCategories = allCategories
        
        let predicate = #Predicate<Note> { note in
            return note.category?.categoryTitle == categoryValue
        }
        
        let favouritePredicate = #Predicate<Note> { note in
            return note.isFavourite
        }
        
        let finalPredicate = categoryValue == "All notes" ? nil : (categoryValue == "Favourite" ? favouritePredicate : predicate)
        
        _notes = Query(filter: finalPredicate, sort: [], animation: .snappy)
    }
    
    var body: some View {
        GeometryReader {
            let size = $0.size
            let width = size.width
            
            let rowCount = max(Int(width / 250), 1)
            
            ScrollView(.vertical) {
                LazyVGrid(columns: Array(repeating: GridItem(spacing: 10), count: rowCount), spacing: 10) {
                    ForEach(notes) { note in
                        NoteCardView(note: note, isKeyboardEnabled: $isKeyboardEnabled)
                            .contextMenu {
                                contextMenuContent(for: note)
                            }
                    }
                }
                .padding(12)
            }
            .onTapGesture {
                isKeyboardEnabled = false
            }
        }
    }
    
    @ViewBuilder
    private func contextMenuContent(for note: Note) -> some View {
        favouriteButton(for: note)
        deleteButton(for: note)
        categoryMenu(for: note)
    }
    
    @ViewBuilder
    private func favouriteButton(for note: Note) -> some View {
        Button(note.isFavourite ? "Remove from Favourites" : "Add to Favourites") {
            note.isFavourite.toggle()
        }
    }
    
    @ViewBuilder
    private func deleteButton(for note: Note) -> some View {
        Button("Delete", role: .destructive) {
            context.delete(note)
        }
    }
    
    @ViewBuilder
    private func categoryMenu(for note: Note) -> some View {
        Menu("Change Category") {
            categoryMenuContent(for: note)
        }
    }
    
    @ViewBuilder
    private func categoryMenuContent(for note: Note) -> some View {
        ForEach(allCategories) { category in
            Button {
                note.category = category
            } label: {
                HStack {
                    if category == note.category {
                        Image(systemName: "checkmark")
                            .font(.caption)
                    }
                    Text(category.categoryTitle)
                }
            }
        }
        
        Button("Remove Category") {
            note.category = nil
        }
    }
}

struct NoteCardView: View {
    @Bindable var note : Note
    var isKeyboardEnabled: FocusState<Bool>.Binding
   @State var showNote: Bool = false
    var body: some View {
        ZStack {
            Rectangle()
                .fill(.clear)
            
            if showNote {
                TextEditor(text: $note.content)
                    .focused(isKeyboardEnabled)
                    .overlay(alignment: .leading, content: {
                        Text("Finish the work")
                            .foregroundStyle(.gray)
                            .padding(.leading, 5)
                            .opacity(note.content.isEmpty ? 1 : 0)
                            .allowsHitTesting(false)
                    })
                    .scrollContentBackground(.hidden)
                    .multilineTextAlignment(.leading)
                    .padding(15)
                    .kerning(1.2)
                    .frame(maxWidth: .infinity)
                    .background(.gray.opacity(0.15), in: .rect(cornerRadius: 10))
            }
        }
        .onAppear {
            showNote = true
        }
        .onDisappear {
            showNote = false
        }
    }
}


