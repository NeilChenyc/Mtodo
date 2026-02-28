import Foundation
import SwiftUI
import Combine

// MARK: - Todo Model
struct TodoItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var isCompleted: Bool = false
    var createdAt: Date = Date()
}

// MARK: - Todo Manager (ViewModel)
@MainActor
class TodoManager: ObservableObject {
    @Published var todos: [TodoItem] = [] {
        didSet {
            saveTodos()
        }
    }
    
    private let fileName = "todos.json"
    
    init() {
        loadTodos()
    }
    
    // MARK: - CRUD Operations
    
    func addTodo(title: String) {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }
        
        let newItem = TodoItem(title: trimmedTitle)
        withAnimation {
            todos.insert(newItem, at: 0) // Add to top
        }
    }
    
    func updateTodo(id: UUID, newTitle: String) {
        if let index = todos.firstIndex(where: { $0.id == id }) {
            let trimmedTitle = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmedTitle.isEmpty {
                todos[index].title = trimmedTitle
            }
        }
    }
    
    func completeTodo(id: UUID) {
        // Find index
        if let index = todos.firstIndex(where: { $0.id == id }) {
            // Mark as completed for UI feedback (optional, if we want to show strikethrough before delete)
            todos[index].isCompleted = true
            
            // Remove after a short delay to allow animation
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                withAnimation(.easeOut(duration: 0.2)) {
                    self?.todos.removeAll(where: { $0.id == id })
                }
            }
        }
    }
    
    func deleteTodo(at offsets: IndexSet) {
        todos.remove(atOffsets: offsets)
    }
    
    func clearAllTodos() {
        withAnimation(.easeOut(duration: 0.2)) {
            todos.removeAll()
        }
    }
    
    // MARK: - Persistence
    
    private func getDocumentsDirectory() -> URL {
        // Use Application Support directory
        let paths = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)
        let appSupportDirectory = paths[0].appendingPathComponent("MTodo")
        
        // Ensure directory exists
        if !FileManager.default.fileExists(atPath: appSupportDirectory.path) {
            try? FileManager.default.createDirectory(at: appSupportDirectory, withIntermediateDirectories: true, attributes: nil)
        }
        
        return appSupportDirectory
    }
    
    private func saveTodos() {
        let url = getDocumentsDirectory().appendingPathComponent(fileName)
        do {
            let data = try JSONEncoder().encode(todos)
            try data.write(to: url)
        } catch {
            print("Failed to save todos: \(error.localizedDescription)")
        }
    }
    
    private func loadTodos() {
        let url = getDocumentsDirectory().appendingPathComponent(fileName)
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        
        do {
            let data = try Data(contentsOf: url)
            todos = try JSONDecoder().decode([TodoItem].self, from: data)
        } catch {
            print("Failed to load todos: \(error.localizedDescription)")
        }
    }
}
