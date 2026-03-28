import SwiftUI

struct EditTaskView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var taskManager: TaskManager
    
    let task: FirestoreTask
    
    @State private var title: String
    @State private var description: String
    @State private var dueDate: Date
    @State private var priority: Priority
    @State private var category: Category
    @State private var estimatedMinutes: Int
    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var showDeleteConfirmation = false
    @State private var isDeleting = false
    
    init(task: FirestoreTask) {
        self.task = task
        _title = State(initialValue: task.title)
        _description = State(initialValue: task.description)
        _dueDate = State(initialValue: task.dueDate)
        _priority = State(initialValue: Priority(rawValue: task.priority) ?? .medium)
        _category = State(initialValue: Category(rawValue: task.category) ?? .other)
        _estimatedMinutes = State(initialValue: task.estimatedMinutes)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Gradient Background
                LinearGradient(
                    colors: [
                        Color(hex: "667eea").opacity(0.03),
                        Color(hex: "764ba2").opacity(0.03),
                        Color.tbPageBackground
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 24) {
                        // Title Section
                        ModernInputCard(
                            icon: "square.and.pencil",
                            title: "Task Title",
                            content: {
                                TextField("What needs to be done?", text: $title)
                                    .font(.system(size: 16, weight: .medium))
                                    .textFieldStyle(.plain)
                                    .submitLabel(.next)
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.sentences)
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 8)
                                    .background(Color(.systemGray6))
                                    .cornerRadius(8)
                            }
                        )
                        
                        // Description Section
                        ModernInputCard(
                            icon: "text.alignleft",
                            title: "Description",
                            content: {
                                VStack(alignment: .leading, spacing: 0) {
                                    if description.isEmpty {
                                        Text("Add a description (optional)")
                                            .font(.system(size: 15))
                                            .foregroundColor(.secondary)
                                            .padding(.horizontal, 4)
                                            .padding(.vertical, 8)
                                    }
                                    
                                    TextEditor(text: $description)
                                        .font(.system(size: 15))
                                        .frame(height: 100)
                                        .padding(.horizontal, -4)
                                        .padding(.vertical, -8)
                                        .autocorrectionDisabled()
                                        .textInputAutocapitalization(.sentences)
                                        .scrollContentBackground(.hidden)
                                        .background(Color(.systemGray6))
                                        .cornerRadius(8)
                                }
                            }
                        )
                        
                        // Date & Time Section
                        ModernInputCard(
                            icon: "calendar.circle",
                            title: "Schedule",
                            content: {
                                VStack(spacing: 16) {
                                    DatePicker("Due Date & Time", selection: $dueDate, in: Date()...)
                                        .datePickerStyle(.compact)
                                        .labelsHidden()
                                    
                                    // Duration Picker
                                    VStack(spacing: 12) {
                                        HStack {
                                            Image(systemName: "clock")
                                                .foregroundStyle(
                                                    LinearGradient(
                                                        colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                                        startPoint: .leading,
                                                        endPoint: .trailing
                                                    )
                                                )
                                            Text("Estimated Duration")
                                                .font(.system(size: 14, weight: .semibold))
                                            Spacer()
                                            Text("\(estimatedMinutes) min")
                                                .font(.system(size: 16, weight: .bold))
                                                .foregroundColor(Color(hex: "667eea"))
                                        }
                                        
                                        HStack(spacing: 12) {
                                            ForEach([15, 30, 45, 60, 90, 120], id: \.self) { minutes in
                                                DurationChip(minutes: minutes, isSelected: estimatedMinutes == minutes) {
                                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                                        estimatedMinutes = minutes
                                                    }
                                                }
                                            }
                                        }
                                        
                                        Slider(value: Binding(
                                            get: { Double(estimatedMinutes) },
                                            set: { estimatedMinutes = Int($0) }
                                        ), in: 5...240, step: 5)
                                        .tint(Color(hex: "667eea"))
                                    }
                                }
                            }
                        )
                        
                        // Category Section
                        ModernInputCard(
                            icon: "folder.circle",
                            title: "Category",
                            content: {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(Category.allCases, id: \.self) { cat in
                                            CategoryChip(category: cat, isSelected: category == cat) {
                                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                                    category = cat
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        )
                        
                        // Priority Section
                        ModernInputCard(
                            icon: "flag.circle",
                            title: "Priority",
                            content: {
                                HStack(spacing: 12) {
                                    ForEach(Priority.allCases, id: \.self) { pri in
                                        PriorityChip(priority: pri, isSelected: priority == pri) {
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                                priority = pri
                                            }
                                        }
                                    }
                                }
                            }
                        )
                        
                        // Error Message
                        if showError {
                            HStack(spacing: 12) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.red)
                                Text(errorMessage)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.red)
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(16)
                        }
                        
                        // Action Buttons
                        VStack(spacing: 12) {
                            HStack(spacing: 16) {
                                Button(action: { dismiss() }) {
                                    Text("Cancel")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(.secondary)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 16)
                                        .background(Color(.systemGray6))
                                        .cornerRadius(16)
                                }
                                .disabled(isLoading || isDeleting)
                                
                                Button(action: updateTask) {
                                    HStack(spacing: 8) {
                                        if isLoading {
                                            ProgressView()
                                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        } else {
                                            Image(systemName: "checkmark.circle.fill")
                                            Text("Save Changes")
                                                .font(.system(size: 16, weight: .bold))
                                        }
                                    }
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(
                                        LinearGradient(
                                            colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(16)
                                    .shadow(color: Color(hex: "667eea").opacity(0.4), radius: 12, x: 0, y: 6)
                                }
                                .disabled(title.isEmpty || isLoading || isDeleting)
                                .opacity((title.isEmpty || isLoading || isDeleting) ? 0.6 : 1.0)
                            }
                            
                            // Delete Button
                            Button(action: {
                                showDeleteConfirmation = true
                            }) {
                                HStack(spacing: 8) {
                                    if isDeleting {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    } else {
                                        Image(systemName: "trash.fill")
                                        Text("Delete Task")
                                            .font(.system(size: 16, weight: .bold))
                                    }
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(
                                        colors: [Color.red, Color.red.opacity(0.8)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(16)
                                .shadow(color: Color.red.opacity(0.3), radius: 12, x: 0, y: 6)
                            }
                            .disabled(isLoading || isDeleting)
                            .opacity((isLoading || isDeleting) ? 0.6 : 1.0)
                        }
                    }
                    .padding(20)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Edit Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .alert("Delete Task", isPresented: $showDeleteConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    deleteTask()
                }
            } message: {
                Text("Are you sure you want to delete this task? This action cannot be undone.")
            }
        }
    }
    
    private func updateTask() {
        isLoading = true
        showError = false
        
        // Create updated task with new values
        let updatedTask = FirestoreTask(
            id: task.id,
            title: title,
            description: description,
            dueDate: dueDate,
            isCompleted: task.isCompleted,
            priority: priority.rawValue,
            category: category.rawValue,
            estimatedMinutes: estimatedMinutes,
            actualMinutes: task.actualMinutes,
            createdAt: task.createdAt
        )
        
        taskManager.updateTask(updatedTask) { success in
            isLoading = false
            
            if success {
                dismiss()
            } else {
                errorMessage = "Failed to update task. Please try again."
                showError = true
            }
        }
    }
    
    private func deleteTask() {
        isDeleting = true
        showError = false
        
        taskManager.deleteTask(task) { success in
            isDeleting = false
            
            if success {
                dismiss()
            } else {
                errorMessage = "Failed to delete task. Please try again."
                showError = true
            }
        }
    }
}

#Preview {
    EditTaskView(task: FirestoreTask(
        id: "test",
        title: "Test Task",
        description: "Test description",
        dueDate: Date(),
        isCompleted: false,
        priority: "Medium",
        category: "Study",
        estimatedMinutes: 30,
        actualMinutes: 0,
        createdAt: Date()
    ))
    .environmentObject(TaskManager())
}

