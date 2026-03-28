import SwiftUI

// MARK: - Dashboard View with Calendar
struct DashboardView: View {
    @EnvironmentObject var taskManager: TaskManager
    
    @State private var selectedDate = Date()
    @State private var currentWeek: [Date] = []
    @State private var showDatePicker = false
    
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
                    VStack(spacing: 0) {
                        // Modern Header Card
                        HeaderCard(selectedDate: $selectedDate, showDatePicker: $showDatePicker)
                            .padding(.horizontal, 20)
                            .padding(.top, 8)
                        
                        // Week Selector with Glassmorphism
                        WeekSelectorView(
                            selectedDate: $selectedDate,
                            currentWeek: $currentWeek,
                            taskManager: taskManager
                        )
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        
                        // Calendar Time Grid
                        CalendarGridView(
                            selectedDate: selectedDate,
                            tasks: tasksForSelectedDate
                        )
                        .padding(.horizontal, 20)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 8) {
                        Image(systemName: "calendar.circle.fill")
                            .font(.title3)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        Text("Dashboard")
                            .font(.system(size: 20, weight: .bold))
                    }
                }
            }
            .onAppear {
                currentWeek = getCurrentWeek()
            }
        }
    }
    
    private var tasksForSelectedDate: [FirestoreTask] {
        taskManager.tasksForDate(selectedDate)
    }
    
    private func getCurrentWeek() -> [Date] {
        let calendar = Calendar.current
        let today = Date()
        let weekday = calendar.component(.weekday, from: today)
        let startOfWeek = calendar.date(byAdding: .day, value: -(weekday - 1), to: today)!
        
        return (0..<7).compactMap { day in
            calendar.date(byAdding: .day, value: day, to: startOfWeek)
        }
    }
}

// MARK: - Header Card
struct HeaderCard: View {
    @Binding var selectedDate: Date
    @Binding var showDatePicker: Bool
    
    private var dateText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: selectedDate)
    }
    
    private var isToday: Bool {
        Calendar.current.isDateInToday(selectedDate)
    }
    
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(isToday ? "Today" : dateText)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.primary)
                
                if !isToday {
                    Text(relativeDateText)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Button(action: {
                withAnimation(.spring(response: 0.3)) {
                    selectedDate = Date()
                }
            }) {
                VStack(spacing: 4) {
                    Text(Calendar.current.component(.day, from: Date()).description)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    Text("Today")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.white.opacity(0.9))
                }
                .frame(width: 60, height: 60)
                .background(
                    LinearGradient(
                        colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: Color(hex: "667eea").opacity(0.4), radius: 8, x: 0, y: 4)
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(24)
        .shadow(color: Color.tbCardShadow, radius: 16, x: 0, y: 4)
    }
    
    private var relativeDateText: String {
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: Date(), to: selectedDate).day ?? 0
        
        if days == -1 { return "Yesterday" }
        if days == 1 { return "Tomorrow" }
        if days < 0 { return "\(abs(days)) days ago" }
        if days > 0 { return "In \(days) days" }
        return "Today"
    }
}

// MARK: - Week Selector
struct WeekSelectorView: View {
    @Binding var selectedDate: Date
    @Binding var currentWeek: [Date]
    let taskManager: TaskManager
    
    var body: some View {
        VStack(spacing: 16) {
            // Month navigation
            HStack {
                Button {
                    changeWeek(by: -1)
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(hex: "667eea"))
                        .frame(width: 36, height: 36)
                        .background(Color(hex: "667eea").opacity(0.1))
                        .cornerRadius(10)
                }
                
                Spacer()
                
                Text(monthYearText)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button {
                    changeWeek(by: 1)
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(hex: "667eea"))
                        .frame(width: 36, height: 36)
                        .background(Color(hex: "667eea").opacity(0.1))
                        .cornerRadius(10)
                }
            }
            
            // Days grid
            HStack(spacing: 8) {
                ForEach(currentWeek, id: \.self) { date in
                    ModernDayCell(
                        date: date,
                        isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate),
                        hasTasks: taskManager.hasTasksOnDate(date)
                    )
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedDate = date
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color(.systemBackground))
                .shadow(color: Color.tbCardShadow, radius: 16, x: 0, y: 4)
        )
    }
    
    private var monthYearText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: selectedDate)
    }
    
    private func changeWeek(by weeks: Int) {
        guard let newDate = Calendar.current.date(byAdding: .weekOfYear, value: weeks, to: selectedDate) else { return }
        withAnimation(.spring(response: 0.3)) {
            selectedDate = newDate
            currentWeek = getCurrentWeek(for: newDate)
        }
    }
    
    private func getCurrentWeek(for date: Date) -> [Date] {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: date)
        let startOfWeek = calendar.date(byAdding: .day, value: -(weekday - 1), to: date)!
        
        return (0..<7).compactMap { day in
            calendar.date(byAdding: .day, value: day, to: startOfWeek)
        }
    }
}

// MARK: - Modern Day Cell
struct ModernDayCell: View {
    let date: Date
    let isSelected: Bool
    let hasTasks: Bool
    
    private var dayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date).prefix(1).uppercased()
    }
    
    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    private var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
    
    var body: some View {
        VStack(spacing: 8) {
            Text(dayName)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(isSelected ? .white : .secondary)
            
            ZStack {
                if isSelected {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 44, height: 44)
                        .shadow(color: Color(hex: "667eea").opacity(0.4), radius: 8, x: 0, y: 4)
                } else if isToday {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(
                            LinearGradient(
                                colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                        .frame(width: 44, height: 44)
                }
                
                Text(dayNumber)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(isSelected ? .white : (isToday ? Color(hex: "667eea") : .primary))
                
                // Task indicator
                if hasTasks && !isSelected {
                    VStack {
                        Spacer()
                        Circle()
                            .fill(Color(hex: "764ba2"))
                            .frame(width: 6, height: 6)
                            .offset(y: -6)
                    }
                    .frame(height: 44)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Calendar Grid View
struct CalendarGridView: View {
    let selectedDate: Date
    let tasks: [FirestoreTask]
    
    private let hours = Array(0...23) // 12 AM to 11 PM (24 hours)
    
    var body: some View {
        VStack(spacing: 16) {
            if tasks.isEmpty {
                EmptyStateView()
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(hours, id: \.self) { hour in
                                HourRowView(hour: hour, tasks: tasks)
                                    .id(hour)
                            }
                        }
                    }
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            let currentHour = Calendar.current.component(.hour, from: Date())
                            proxy.scrollTo(currentHour, anchor: .top)
                        }
                    }
                }
                .frame(maxHeight: 500)
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(24)
        .shadow(color: Color.tbCardShadow, radius: 16, x: 0, y: 4)
    }
}

// MARK: - Hour Row View
struct HourRowView: View {
    let hour: Int
    let tasks: [FirestoreTask]
    
    private var hourString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h a"
        let calendar = Calendar.current
        let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: Date())!
        return formatter.string(from: date)
    }
    
    private var tasksAtThisHour: [FirestoreTask] {
        tasks.filter { task in
            let calendar = Calendar.current
            let taskHour = calendar.component(.hour, from: task.dueDate)
            return taskHour == hour
        }
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Time label
            Text(hourString)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.secondary)
                .frame(width: 60, alignment: .trailing)
            
            Divider()
                .frame(height: tasksAtThisHour.isEmpty ? 40 : nil)
            
            // Tasks
            VStack(spacing: 8) {
                if tasksAtThisHour.isEmpty {
                    Spacer()
                        .frame(height: 40)
                } else {
                    ForEach(tasksAtThisHour) { task in
                        ModernTaskCard(task: task)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Modern Task Card
struct ModernTaskCard: View {
    let task: FirestoreTask
    
    private var priorityEnum: Priority {
        Priority(rawValue: task.priority) ?? .medium
    }
    
    private var categoryEnum: Category {
        Category(rawValue: task.category) ?? .other
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Priority bar
            RoundedRectangle(cornerRadius: 4)
                .fill(
                    LinearGradient(
                        colors: priorityGradient,
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 4)
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(task.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    if task.isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.green)
                    }
                }
                
                HStack(spacing: 8) {
                    Label(categoryEnum.rawValue, systemImage: categoryEnum.icon)
                        .font(.system(size: 12, weight: .medium))
                    Text("•")
                    Text("\(task.estimatedMinutes)m")
                        .font(.system(size: 12, weight: .medium))
                    Text("•")
                    Text(task.dueDate, style: .time)
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(12)
        .background(priorityBackground)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(priorityBorder, lineWidth: 1)
        )
    }
    
    private var priorityGradient: [Color] {
        switch priorityEnum {
        case .urgent: return [Color.red, Color.orange]
        case .high: return [Color.orange, Color.yellow]
        case .medium: return [Color(hex: "667eea"), Color(hex: "764ba2")]
        case .low: return [Color.green, Color.mint]
        }
    }
    
    private var priorityBackground: Color {
        switch priorityEnum {
        case .urgent: return Color.red.opacity(0.08)
        case .high: return Color.orange.opacity(0.08)
        case .medium: return Color(hex: "667eea").opacity(0.08)
        case .low: return Color.green.opacity(0.08)
        }
    }
    
    private var priorityBorder: Color {
        switch priorityEnum {
        case .urgent: return Color.red.opacity(0.2)
        case .high: return Color.orange.opacity(0.2)
        case .medium: return Color(hex: "667eea").opacity(0.2)
        case .low: return Color.green.opacity(0.2)
        }
    }
}

// MARK: - Empty State View
struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "667eea").opacity(0.1), Color(hex: "764ba2").opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100, height: 100)
                
                Image(systemName: "calendar.badge.checkmark")
                    .font(.system(size: 40))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            Text("No tasks scheduled")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.primary)
            
            Text("Add tasks to see them here")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
}


#Preview {
    DashboardView()
        .environmentObject(TaskManager())
}
