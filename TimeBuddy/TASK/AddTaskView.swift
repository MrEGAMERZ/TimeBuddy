import SwiftUI

struct AddTaskView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var taskManager: TaskManager
    
    @State private var title = ""
    @State private var description = ""
    @State private var dueDate = Date()
    @State private var priority: Priority = .medium
    @State private var category: Category = .study
    @State private var estimatedMinutes = 30
    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""
    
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
                                ZStack(alignment: .topLeading) {
                                    TextEditor(text: $description)
                                        .font(.system(size: 15))
                                        .frame(height: 100)
                                        .padding(4)
                                        .autocorrectionDisabled()
                                        .textInputAutocapitalization(.sentences)
                                        .scrollContentBackground(.hidden)
                                        .background(Color(.systemGray6))
                                        .cornerRadius(8)
                                    
                                    // Placeholder overlay
                                    if description.isEmpty {
                                        Text("Add a description (optional)")
                                            .font(.system(size: 15))
                                            .foregroundColor(.secondary)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 12)
                                            .allowsHitTesting(false)
                                    }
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
                            .disabled(isLoading)
                            
                            Button(action: addTask) {
                                HStack(spacing: 8) {
                                    if isLoading {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    } else {
                                        Image(systemName: "plus.circle.fill")
                                        Text("Add Task")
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
                            .disabled(title.isEmpty || isLoading)
                            .opacity((title.isEmpty || isLoading) ? 0.6 : 1.0)
                        }
                    }
                    .padding(20)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("New Task")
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
        }
    }
    
    private func addTask() {
        isLoading = true
        showError = false
        
        taskManager.addTask(
            title: title,
            description: description,
            dueDate: dueDate,
            priority: priority,
            category: category,
            estimatedMinutes: estimatedMinutes
        ) { success, error in
            isLoading = false
            
            if success {
                dismiss()
            } else {
                errorMessage = error ?? "Failed to add task"
                showError = true
            }
        }
    }
}

// MARK: - Modern Input Card
struct ModernInputCard<Content: View>: View {
    let icon: String
    let title: String
    let content: () -> Content
    
    // Cache gradient to avoid recalculation
    private let gradient = LinearGradient(
        colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(gradient)
                
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.primary)
            }
            
            content()
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: Color.tbCardShadow, radius: 12, x: 0, y: 4)
    }
}

// MARK: - Duration Chip
struct DurationChip: View {
    let minutes: Int
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text("\(minutes)m")
                .font(.system(size: 14, weight: isSelected ? .bold : .semibold))
                .foregroundColor(isSelected ? .white : Color(hex: "667eea"))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    isSelected ?
                    LinearGradient(
                        colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                        startPoint: .leading,
                        endPoint: .trailing
                    ).opacity(1) :
                    LinearGradient(
                        colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                        startPoint: .leading,
                        endPoint: .trailing
                    ).opacity(0.1)
                )
                .cornerRadius(12)
                .shadow(color: isSelected ? Color(hex: "667eea").opacity(0.3) : .clear, radius: 8, x: 0, y: 4)
        }
        .scaleEffect(isSelected ? 1.05 : 1.0)
    }
}

// MARK: - Category Chip
struct CategoryChip: View {
    let category: Category
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: category.icon)
                    .font(.system(size: 14))
                Text(category.rawValue)
                    .font(.system(size: 14, weight: isSelected ? .bold : .semibold))
            }
            .foregroundColor(isSelected ? .white : .primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                isSelected ?
                LinearGradient(
                    colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                    startPoint: .leading,
                    endPoint: .trailing
                ) :
                LinearGradient(
                    colors: [Color.gray.opacity(0.1), Color.gray.opacity(0.1)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(14)
            .shadow(color: isSelected ? Color(hex: "667eea").opacity(0.3) : .clear, radius: 8, x: 0, y: 4)
        }
        .scaleEffect(isSelected ? 1.05 : 1.0)
    }
}

// MARK: - Priority Chip
struct PriorityChip: View {
    let priority: Priority
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(priority.swiftUIColor.opacity(isSelected ? 0.2 : 0.1))
                        .frame(width: 44, height: 44)
                    
                    Circle()
                        .fill(priority.swiftUIColor)
                        .frame(width: isSelected ? 16 : 12, height: isSelected ? 16 : 12)
                }
                
                Text(priority.rawValue)
                    .font(.system(size: 12, weight: isSelected ? .bold : .semibold))
                    .foregroundColor(isSelected ? priority.swiftUIColor : .secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                isSelected ?
                priority.swiftUIColor.opacity(0.1) :
                Color.clear
            )
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? priority.swiftUIColor : Color.clear, lineWidth: 2)
            )
        }
        .scaleEffect(isSelected ? 1.05 : 1.0)
    }
}

#Preview {
    AddTaskView()
        .environmentObject(TaskManager())
}
