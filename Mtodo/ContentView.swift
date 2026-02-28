import SwiftUI
import Combine

// PreferenceKey for tracking view height
struct ViewHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

struct ContentView: View {
    // Track content height for dynamic sizing
    @State private var listContentHeight: CGFloat = 0
    
    // Callback to notify parent of height changes
    var onResize: ((CGFloat) -> Void)?
    var onClose: (() -> Void)?
    
    // State
    @StateObject private var todoManager = TodoManager()
    @StateObject private var launchManager = LaunchManager()
    @State private var newTaskTitle: String = ""
    @FocusState private var isInputFocused: Bool
    
    // Constants
    private let appWidth: CGFloat = 350
    private let maxListHeight: CGFloat = 500 // Limit list height to avoid taking over screen
    
    var body: some View {
        VStack(spacing: 0) {
            // MARK: - Header (Input & Controls)
            HStack(spacing: 12) {
                // Plus Icon
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
                
                // Input Field
                TextField("Add a task...", text: $newTaskTitle)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13, weight: .regular))
                    .focused($isInputFocused)
                    .onSubmit {
                        addNewTask()
                    }
                
                Spacer()
                
                // Clear All Button
                Button(action: {
                    withAnimation {
                        todoManager.clearAllTodos()
                    }
                }) {
                    Image(systemName: "trash")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .frame(width: 24, height: 24)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help("Clear all tasks")
                
                // Settings Menu
                Menu {
                    Toggle("Launch at Login", isOn: $launchManager.isLaunchAtLoginEnabled)
                    Divider()
                    Button("Quit MTodo") {
                        NSApplication.shared.terminate(nil)
                    }
                } label: {
                    Image(systemName: "gearshape")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .frame(width: 24, height: 24)
                        .contentShape(Rectangle())
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            
            Divider().opacity(0)
            
            // MARK: - Task List
            if todoManager.todos.isEmpty {
                emptyStateView
            } else {
                taskListView
            }
            
            // Spacer to force top alignment
            Spacer(minLength: 0)
        }
        .frame(width: appWidth)
        .background(
            ZStack {
                Rectangle().fill(.ultraThinMaterial)
                Rectangle().fill(Color.white.opacity(0.8))
            }
        )
        .cornerRadius(16)
        .onAppear {
            // Delay focus slightly to ensure window is ready
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isInputFocused = true
            }
        }
        .background(
            GeometryReader { proxy in
                Color.clear.preference(key: ViewHeightKey.self, value: proxy.size.height)
            }
        )
        .onPreferenceChange(ViewHeightKey.self) { height in
            DispatchQueue.main.async {
                onResize?(height)
            }
        }
    }
    
    // MARK: - Subviews
    
    private var emptyStateView: some View {
        VStack(spacing: 8) {
            Spacer()
            Text("No tasks yet")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
            Text("Press Enter to add")
                .font(.caption)
                .foregroundStyle(.tertiary)
            Spacer()
        }
        .frame(height: 100)
    }
    
    private var taskListView: some View {
        ScrollView {
            VStack(spacing: 4) {
                ForEach(todoManager.todos) { todo in
                    TodoRow(
                        todo: todo,
                        onToggle: {
                            toggleCompletion(for: todo)
                        },
                        onUpdate: { newTitle in
                            todoManager.updateTodo(id: todo.id, newTitle: newTitle)
                        }
                    )
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 8)
            .background(
                GeometryReader { proxy in
                    Color.clear.preference(key: ViewHeightKey.self, value: proxy.size.height)
                }
            )
        }
        .frame(height: min(listContentHeight, maxListHeight))
        .onPreferenceChange(ViewHeightKey.self) { height in
            self.listContentHeight = height
        }
    }
    
    // MARK: - Actions
    
    private func addNewTask() {
        guard !newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            todoManager.addTodo(title: newTaskTitle)
        }
        newTaskTitle = ""
    }
    
    private func toggleCompletion(for todo: TodoItem) {
        withAnimation(.easeOut(duration: 0.15)) {
            todoManager.completeTodo(id: todo.id)
        }
    }
}

// MARK: - Todo Row Component
struct TodoRow: View {
    let todo: TodoItem
    let onToggle: () -> Void
    let onUpdate: (String) -> Void
    
    @State private var isHovered: Bool = false
    @State private var isEditing: Bool = false
    @State private var editedTitle: String = ""
    @FocusState private var isFocused: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            // Checkbox
            Button(action: onToggle) {
                ZStack {
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(todo.isCompleted ? Color.accentColor : Color.secondary.opacity(0.5), lineWidth: 1.5)
                        .frame(width: 18, height: 18)
                    
                    if todo.isCompleted {
                        RoundedRectangle(cornerRadius: 5)
                            .fill(Color.accentColor)
                            .frame(width: 18, height: 18)
                        
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .frame(width: 24, height: 24)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            // Text / Edit Field
            if isEditing {
                TextField("Task", text: $editedTitle)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                    .focused($isFocused)
                    .onSubmit {
                        finishEditing()
                    }
                    // Capture ESC key to cancel? SwiftUI doesn't have easy onExitCommand for TextField on macOS sometimes without NSViewRepresentable,
                    // but standard onSubmit handles Enter. Losing focus handles auto-save.
            } else {
                Text(todo.title)
                    .font(.system(size: 13))
                    .strikethrough(todo.isCompleted)
                    .foregroundColor(todo.isCompleted ? .secondary : .primary)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                    .onTapGesture(count: 2) {
                        startEditing()
                    }
            }
            
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.white.opacity(0.3))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.primary.opacity(isHovered ? 0.04 : 0))
                .allowsHitTesting(false)
        )
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.1)) {
                isHovered = hovering
            }
        }
        .opacity(todo.isCompleted ? 0 : 1)
        .onChange(of: isFocused) { focused in
            if !focused && isEditing {
                finishEditing()
            }
        }
    }
    
    private func startEditing() {
        editedTitle = todo.title
        isEditing = true
        isFocused = true
    }
    
    private func finishEditing() {
        if isEditing {
            if !editedTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                onUpdate(editedTitle)
            }
            isEditing = false
        }
    }
}
