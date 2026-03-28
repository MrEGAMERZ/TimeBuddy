import SwiftUI

struct HomeView: View {
    @EnvironmentObject var taskManager: TaskManager
    @State private var showingAddTask = false
    
    // Color Scheme - computed once
    private let primaryColor = Color(hex: "667eea")
    private let secondaryColor = Color(hex: "764ba2")
    
    // Memoized computed properties
    private var todayTasks: [FirestoreTask] {
        let calendar = Calendar.current
        return taskManager.tasks.filter { calendar.isDateInToday($0.dueDate) }
    }
    
    private var upcomingTasks: [FirestoreTask] {
        let calendar = Calendar.current
        let today = Date()
        return taskManager.tasks.filter { 
            $0.dueDate > today && !calendar.isDateInToday($0.dueDate) 
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Gradient Background
                LinearGradient(
                    colors: [
                        Color(hex: "667eea").opacity(0.05),
                        Color(hex: "764ba2").opacity(0.05),
                        Color.tbPageBackground
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 24) {
                        // Modern Welcome Header Card
                        WelcomeHeaderCard(
                            todayTasks: todayTasks,
                            primaryColor: primaryColor,
                            secondaryColor: secondaryColor
                        )
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        .drawingGroup()
                        
                        // Loading Indicator
                        if taskManager.isLoading {
                            ProgressView("Loading tasks...")
                                .padding()
                        }
                        
                        // Today's Tasks Section
                        if !todayTasks.isEmpty {
                            TaskSectionCard(
                                title: "Today",
                                icon: "sun.max.fill",
                                tasks: todayTasks,
                                primaryColor: primaryColor,
                                secondaryColor: secondaryColor
                            )
                            .padding(.horizontal, 20)
                            .id("today-section")
                        }
                        
                        // Upcoming Tasks Section
                        if !upcomingTasks.isEmpty {
                            TaskSectionCard(
                                title: "Upcoming",
                                icon: "calendar",
                                tasks: Array(upcomingTasks.prefix(5)),
                                primaryColor: primaryColor,
                                secondaryColor: secondaryColor
                            )
                            .padding(.horizontal, 20)
                            .id("upcoming-section")
                        }
                        
                        // Empty State
                        if taskManager.tasks.isEmpty && !taskManager.isLoading {
                            EmptyTasksView(
                                primaryColor: primaryColor,
                                secondaryColor: secondaryColor
                            )
                            .padding(.horizontal, 20)
                            .padding(.top, 40)
                            .id("empty-state")
                        }
                        
                        Spacer(minLength: 20)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 8) {
                        Image(systemName: "checklist")
                            .font(.title3)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [primaryColor, secondaryColor],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        Text("My Tasks")
                            .font(.system(size: 20, weight: .bold))
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddTask = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [primaryColor, secondaryColor],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                }
            }
            .sheet(isPresented: $showingAddTask) {
                AddTaskView()
            }
        }
    }
}

// MARK: - Welcome Header Card
struct WelcomeHeaderCard: View {
    let todayTasks: [FirestoreTask]
    let primaryColor: Color
    let secondaryColor: Color
    
    // Pre-compute counts to avoid recalculation
    private var incompleteCount: Int {
        todayTasks.reduce(0) { $0 + ($1.isCompleted ? 0 : 1) }
    }
    
    private var completedCount: Int {
        todayTasks.reduce(0) { $0 + ($1.isCompleted ? 1 : 0) }
    }
    
    // Cache gradient
    private var gradient: LinearGradient {
        LinearGradient(
            colors: [primaryColor, secondaryColor],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Welcome back!")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.primary)
                
                if incompleteCount > 0 {
                    Text("You have \(incompleteCount) task\(incompleteCount == 1 ? "" : "s") today")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.secondary)
                } else {
                    Text("All caught up! 🎉")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // Stats Circle
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [primaryColor.opacity(0.15), secondaryColor.opacity(0.15)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 70, height: 70)
                
                VStack(spacing: 2) {
                    Text("\(completedCount)")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(gradient)
                    Text("done")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(24)
        .shadow(color: Color.tbCardShadow, radius: 16, x: 0, y: 4)
    }
}

// MARK: - Task Section Card
struct TaskSectionCard: View {
    let title: String
    let icon: String
    let tasks: [FirestoreTask]
    let primaryColor: Color
    let secondaryColor: Color
    
    // Cache gradient
    private var gradient: LinearGradient {
        LinearGradient(
            colors: [primaryColor, secondaryColor],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(gradient)
                Text(title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
                Spacer()
            }
            
            LazyVStack(spacing: 12) {
                ForEach(tasks) { task in
                    ModernTaskRowView(task: task, primaryColor: primaryColor, secondaryColor: secondaryColor)
                        .id(task.id)
                }
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(24)
        .shadow(color: Color.tbCardShadow, radius: 16, x: 0, y: 4)
        .drawingGroup()
    }
}

// MARK: - Modern Task Row View
struct ModernTaskRowView: View {
    let task: FirestoreTask
    let primaryColor: Color
    let secondaryColor: Color
    @EnvironmentObject var taskManager: TaskManager
    @State private var showingEditTask = false
    
    // Cache computed properties
    private var priorityEnum: Priority {
        Priority(rawValue: task.priority) ?? .medium
    }
    
    private var categoryEnum: Category {
        Category(rawValue: task.category) ?? .other
    }
    
    // Pre-compute colors to avoid recalculation
    private var priorityGradient: [Color] {
        switch priorityEnum {
        case .urgent: return [Color.red, Color.orange]
        case .high: return [Color.orange, Color.yellow]
        case .medium: return [primaryColor, secondaryColor]
        case .low: return [Color.green, Color.mint]
        }
    }
    
    private var priorityBackground: Color {
        switch priorityEnum {
        case .urgent: return Color.red.opacity(0.08)
        case .high: return Color.orange.opacity(0.08)
        case .medium: return primaryColor.opacity(0.08)
        case .low: return Color.green.opacity(0.08)
        }
    }
    
    private var priorityBorder: Color {
        switch priorityEnum {
        case .urgent: return Color.red.opacity(0.2)
        case .high: return Color.orange.opacity(0.2)
        case .medium: return primaryColor.opacity(0.2)
        case .low: return Color.green.opacity(0.2)
        }
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Priority Bar
            RoundedRectangle(cornerRadius: 4)
                .fill(
                    LinearGradient(
                        colors: priorityGradient,
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 4)
            
            // Checkbox
            Button {
                withAnimation(.spring(response: 0.3)) {
                    taskManager.toggleTaskCompletion(task)
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(task.isCompleted ? Color.green.opacity(0.15) : Color.gray.opacity(0.1))
                        .frame(width: 28, height: 28)
                    
                    if task.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.green)
                    }
                }
            }
            
            // Task Content
            VStack(alignment: .leading, spacing: 6) {
                Text(task.title)
                    .font(.system(size: 16, weight: .semibold))
                    .strikethrough(task.isCompleted)
                    .foregroundColor(task.isCompleted ? .secondary : .primary)
                
                HStack(spacing: 8) {
                    Label(categoryEnum.rawValue, systemImage: categoryEnum.icon)
                        .font(.system(size: 12, weight: .medium))
                    Text("•")
                        .font(.system(size: 12))
                    Text("\(task.estimatedMinutes)m")
                        .font(.system(size: 12, weight: .medium))
                    Text("•")
                        .font(.system(size: 12))
                    Text(task.dueDate, style: .time)
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(14)
        .background(priorityBackground)
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(priorityBorder, lineWidth: 1)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            showingEditTask = true
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button {
                showingEditTask = true
            } label: {
                Label("Edit", systemImage: "pencil")
            }
            .tint(primaryColor)
        }
        .sheet(isPresented: $showingEditTask) {
            EditTaskView(task: task)
        }
        .drawingGroup()
    }
}

// MARK: - Empty Tasks View
struct EmptyTasksView: View {
    let primaryColor: Color
    let secondaryColor: Color
    
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [primaryColor.opacity(0.1), secondaryColor.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [primaryColor, secondaryColor],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            VStack(spacing: 8) {
                Text("No tasks yet")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.primary)
                
                Text("Tap the + button to add your first task")
                    .font(.system(size: 15))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
        .background(Color(.systemBackground))
        .cornerRadius(24)
        .shadow(color: Color.tbCardShadow, radius: 16, x: 0, y: 4)
    }
}

// MARK: - Legacy Task Row View (for backward compatibility if needed)
struct TaskRowView: View {
    let task: FirestoreTask
    @EnvironmentObject var taskManager: TaskManager
    
    var priorityEnum: Priority {
        Priority(rawValue: task.priority) ?? .medium
    }
    
    var categoryEnum: Category {
        Category(rawValue: task.category) ?? .other
    }
    
    var body: some View {
        ModernTaskRowView(
            task: task,
            primaryColor: Color(hex: "667eea"),
            secondaryColor: Color(hex: "764ba2")
        )
    }
}

#Preview {
    HomeView()
        .environmentObject(TaskManager())
}
