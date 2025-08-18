//
//  Home.swift
//  noteApp
//
//  Created by Erlan Kanybekov on 8/19/25.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @State private var selectedTag: String? = "All notes"
    @State private var addCategory: Bool = false
    @State private var newCategoryTitle: String = ""
    @State private var requestedCategory: NoteCategory?
    @State private var deleteRequest: Bool = false
    @State private var renameRequest: Bool = false
    @State private var isDarkMode: Bool = false
    
    // MARK: DB queries
    @Query(animation: .snappy) private var categories: [NoteCategory]
    
    // MARK: context
    @Environment(\.modelContext) private var context
    
    var body: some View {
        NavigationSplitView {
            sidebarContent
                .navigationTitle(selectedTag ?? "All notes")
                .alert("Add Category", isPresented: $addCategory) {
                    TextField("Category name", text: $newCategoryTitle)
                    
                    Button("Cancel", role: .cancel) {
                        newCategoryTitle = ""
                    }
                    
                    Button("Add") {
                        if !newCategoryTitle.isEmpty {
                            let category = NoteCategory(categoryTitle: newCategoryTitle)
                            context.insert(category)
                            newCategoryTitle = ""
                        }
                    }
                }
                .alert("Rename Category", isPresented: $renameRequest) {
                    TextField("Category name", text: $newCategoryTitle)
                    
                    Button("Cancel", role: .cancel) {
                        newCategoryTitle = ""
                        requestedCategory = nil
                    }
                    
                    Button("Rename") {
                        if let requestedCategory {
                            requestedCategory.categoryTitle = newCategoryTitle
                            newCategoryTitle = ""
                            self.requestedCategory = nil
                        }
                    }
                }
                .alert("Are you sure you want to delete this \(newCategoryTitle)?", isPresented: $deleteRequest) {
                    Button("Cancel", role: .cancel) {
                        newCategoryTitle = ""
                        requestedCategory = nil
                    }
                    Button("Delete", role: .destructive) {
                        if let requestedCategory {
                            context.delete(requestedCategory)
                            newCategoryTitle = ""
                            self.requestedCategory = nil
                        }
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .automatic) {
                        toolbarContent
                    }
                }
                .preferredColorScheme(isDarkMode ? ColorScheme.dark : ColorScheme.light)
        } detail: {
            NotesView(category: $selectedTag, allCategories: categories)
        }
    }
    
    private var sidebarContent: some View {
        List(selection: $selectedTag) {
            Text("All notes").tag("All notes")
                .foregroundStyle(selectedTag == "All notes" ? Color.primary : .gray)
            
            Text("Favourites").tag("Favourites")
                .foregroundStyle(selectedTag == "Favourites" ? Color.primary : .gray)
            
            categoriesSection
        }
    }
    
    private var categoriesSection: some View {
        Section {
            ForEach(categories) { category in
                categoryRow(for: category)
            }
        } header: {
            categoriesSectionHeader
        }
    }
    
    private func categoryRow(for category: NoteCategory) -> some View {
        Text(category.categoryTitle)
            .tag(category.categoryTitle)
            .foregroundStyle(selectedTag == category.categoryTitle ? Color.primary : .gray)
            .contextMenu {
                Button("Rename") {
                    newCategoryTitle = category.categoryTitle
                    requestedCategory = category
                    renameRequest = true
                }
                
                Button("Delete") {
                    newCategoryTitle = category.categoryTitle
                    requestedCategory = category
                    deleteRequest = true
                }
            }
    }
    
    private var categoriesSectionHeader: some View {
        HStack(spacing: 5) {
            Text("Categories")
            
            Button("", systemImage: "plus") {
                addCategory.toggle()
            }
            .buttonStyle(.plain)
        }
    }
    
    private var toolbarContent: some View {
        HStack(spacing: 10) {
            Button("", systemImage: "plus") {
                let note = Note(content: "")
                context.insert(note)
            }
            Button("", systemImage: isDarkMode ? "sun.min" : "moon") {
                isDarkMode.toggle()
            }
            .contentTransition(.symbolEffect(.replace))
            
           
        }
    }
}
