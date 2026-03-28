//
//  FocusModelView.swift
//  TimeBuddy
//
//  Created by MAIN on 11/23/25.
//

import SwiftUI
import Charts

import Combine

// Remove Charts import if you're having issues
struct FocusModeView: View {
    @EnvironmentObject var focusManager: FocusManager
    @State private var showStartSheet = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Timer Card
                    if focusManager.isTimerRunning || focusManager.currentSession != nil {
                        ActiveTimerCard()
                    } else {
                        StartTimerCard(showStartSheet: $showStartSheet)
                    }
                    
                    // Today's Summary
                    TodaySummaryCard()
                    
                    // Weekly Chart
                    WeeklyFocusChart()
                    
                    // Recent Sessions
                    RecentSessionsList()
                }
                .padding()
            }
            .background(Color(.systemBackground))
            .navigationTitle("Focus Mode")
            .sheet(isPresented: $showStartSheet) {
                StartFocusSheet()
            }
        }
    }
}

// MARK: - Active Timer Card
struct ActiveTimerCard: View {
    @EnvironmentObject var focusManager: FocusManager
    
    var body: some View {
        VStack(spacing: 20) {
            // Task Name
            if let session = focusManager.currentSession {
                VStack(spacing: 8) {
                    Text(session.taskName)
                        .font(.system(size: 24, weight: .bold))
                        .multilineTextAlignment(.center)
                    
                    HStack(spacing: 8) {
                        Text(session.category)
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(Color(hex: "667eea").opacity(0.1))
                            .cornerRadius(12)
                        
                        // Auto-save indicator
                        if focusManager.elapsedTime % 10 == 0 && focusManager.isTimerRunning && focusManager.elapsedTime > 0 {
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                    .font(.system(size: 12))
                                Text("Saved")
                                    .font(.system(size: 11))
                                    .foregroundColor(.green)
                            }
                            .transition(.scale.combined(with: .opacity))
                        }
                    }
                }
                .padding(.top, 20)
            }
            
            // Circular Timer
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 20)
                    .frame(width: 250, height: 250)
                
                Circle()
                    .trim(from: 0, to: min(CGFloat(focusManager.elapsedTime % 3600) / 3600.0, 1.0))
                    .stroke(
                        LinearGradient(
                            colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 20, lineCap: .round)
                    )
                    .frame(width: 250, height: 250)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: focusManager.elapsedTime)
                
                VStack(spacing: 8) {
                    Text(formatTime(focusManager.elapsedTime))
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .monospacedDigit()
                    
                    if focusManager.isTimerRunning {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 8, height: 8)
                            Text("Recording")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            // Pulse animation
                            Circle()
                                .fill(Color.green)
                                .frame(width: 6, height: 6)
                                .opacity(0.5)
                                .scaleEffect(focusManager.elapsedTime % 2 == 0 ? 1.0 : 1.5)
                                .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: focusManager.elapsedTime)
                        }
                    } else {
                        Text("Paused")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.orange)
                    }
                }
            }
            .padding(.vertical, 20)
            
            // Control Buttons
            HStack(spacing: 20) {
                if focusManager.isTimerRunning {
                    Button(action: {
                        focusManager.pauseTimer()
                    }) {
                        HStack {
                            Image(systemName: "pause.fill")
                            Text("Pause")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.orange)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(16)
                    }
                } else if focusManager.currentSession != nil {
                    Button(action: {
                        if let session = focusManager.currentSession {
                            focusManager.resumeSession(session)
                        }
                    }) {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("Resume")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.green)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(16)
                    }
                }
                
                Button(action: {
                    focusManager.stopTimer()
                }) {
                    HStack {
                        Image(systemName: "stop.fill")
                        Text("Stop")
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.red)
                    .cornerRadius(16)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 20)
        }
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: Color.tbCardShadow, radius: 10, x: 0, y: 5)
    }
    
    private func formatTime(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, secs)
    }
}

// MARK: - Start Timer Card
struct StartTimerCard: View {
    @Binding var showStartSheet: Bool
    
    var body: some View {
        Button(action: {
            showStartSheet = true
        }) {
            VStack(spacing: 24) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "667eea").opacity(0.2), Color(hex: "764ba2").opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 120, height: 120)
                    
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                
                VStack(spacing: 8) {
                    Text("Start Focus Session")
                        .font(.system(size: 24, weight: .bold))
                    Text("Track your productivity time")
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 40)
            .background(Color(.systemBackground))
            .cornerRadius(20)
            .shadow(color: Color.tbCardShadow, radius: 10, x: 0, y: 5)
        }
    }
}

// MARK: - Today's Summary Card
struct TodaySummaryCard: View {
    @EnvironmentObject var focusManager: FocusManager
    
    var todayMinutes: Int {
        focusManager.getTodaysTotalMinutes()
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Today's Focus Time")
                    .font(.system(size: 18, weight: .semibold))
                Spacer()
            }
            
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(todayMinutes)")
                        .font(.system(size: 36, weight: .bold))
                        + Text(" min")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Text("\(String(format: "%.1f", Double(todayMinutes) / 60.0)) hours")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 12)
                        .frame(width: 80, height: 80)
                    
                    Circle()
                        .trim(from: 0, to: min(Double(todayMinutes) / 480.0, 1.0)) // Goal: 8 hours
                        .stroke(
                            Color(hex: "667eea"),
                            style: StrokeStyle(lineWidth: 12, lineCap: .round)
                        )
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))
                    
                    Text("\(Int(min(Double(todayMinutes) / 480.0 * 100, 100)))%")
                        .font(.system(size: 16, weight: .bold))
                }
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.tbCardShadow, radius: 8, x: 0, y: 4)
    }
}

// MARK: - Weekly Focus Chart
struct WeeklyFocusChart: View {
    @EnvironmentObject var focusManager: FocusManager
    @State private var selectedCategoryIndex = 0
    
    var maxMinutes: Int {
        focusManager.weeklyData.map { $0.totalMinutes }.max() ?? 100
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Weekly Overview")
                    .font(.system(size: 18, weight: .semibold))
                Spacer()
                if !focusManager.weeklyData.isEmpty {
                    let totalWeekMinutes = focusManager.weeklyData.reduce(0) { $0 + $1.totalMinutes }
                    Text("\(totalWeekMinutes) min total")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
            }
            
            if focusManager.weeklyData.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "chart.bar.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.gray.opacity(0.5))
                    Text("No data yet")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.secondary)
                    Text("Start a focus session to see your progress!")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                // Overall Weekly Chart
                HStack(alignment: .bottom, spacing: 12) {
                    ForEach(focusManager.weeklyData) { day in
                        VStack(spacing: 8) {
                            // Bar
                            ZStack(alignment: .bottom) {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.gray.opacity(0.1))
                                    .frame(width: 35, height: 150)
                                
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .frame(
                                        width: 35,
                                        height: max(CGFloat(day.totalMinutes) / CGFloat(maxMinutes) * 150, 5)
                                    )
                            }
                            
                            // Day label
                            Text(day.dayName)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            // Minutes
                            if day.totalMinutes > 0 {
                                Text("\(day.totalMinutes)m")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(Color(hex: "667eea"))
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                
                // Category-Specific Carousel
                if !focusManager.categorySummaries.isEmpty {
                    VStack(spacing: 12) {
                        HStack {
                            Text("By Category")
                                .font(.system(size: 16, weight: .semibold))
                            Spacer()
                            // Page indicators
                            HStack(spacing: 6) {
                                ForEach(0..<focusManager.categorySummaries.count, id: \.self) { index in
                                    Circle()
                                        .fill(index == selectedCategoryIndex ? Color(hex: "667eea") : Color.gray.opacity(0.3))
                                        .frame(width: 6, height: 6)
                                }
                            }
                        }
                        
                        // Carousel
                        TabView(selection: $selectedCategoryIndex) {
                            ForEach(Array(focusManager.categorySummaries.enumerated()), id: \.element.id) { index, summary in
                                CategoryChartCard(
                                    title: summary.category,
                                    icon: summary.icon,
                                    color: summary.color,
                                    weeklyData: summary.weeklyData,
                                    totalMinutes: summary.totalMinutes
                                )
                                .tag(index)
                            }
                        }
                        .tabViewStyle(.page(indexDisplayMode: .never))
                        .frame(height: 220)
                    }
                    .padding(.top, 8)
                }
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.tbCardShadow, radius: 8, x: 0, y: 4)
    }
}

/**
// MARK: - Weekly Focus Chart
struct WeeklyFocusChart: View {
    @EnvironmentObject var focusManager: FocusManager
    
    var maxMinutes: Int {
        focusManager.weeklyData.map { $0.totalMinutes }.max() ?? 100
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Weekly Overview")
                    .font(.system(size: 18, weight: .semibold))
                Spacer()
                
                if !focusManager.weeklyData.isEmpty {
                    let totalWeekMinutes = focusManager.weeklyData.reduce(0) { $0 + $1.totalMinutes }
                    Text("\(totalWeekMinutes) min total")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
            }
            
            if focusManager.weeklyData.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "chart.bar.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.gray.opacity(0.5))
                    Text("No data yet")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.secondary)
                    Text("Start a focus session to see your progress!")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                // Custom Bar Chart
                HStack(alignment: .bottom, spacing: 12) {
                    ForEach(focusManager.weeklyData) { day in
                        VStack(spacing: 8) {
                            // Bar
                            ZStack(alignment: .bottom) {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.gray.opacity(0.1))
                                    .frame(width: 35, height: 150)
                                
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .frame(
                                        width: 35,
                                        height: max(CGFloat(day.totalMinutes) / CGFloat(maxMinutes) * 150, 5)
                                    )
                            }
                            
                            // Day label
                            Text(day.dayName)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            // Minutes
                            if day.totalMinutes > 0 {
                                Text("\(day.totalMinutes)m")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(Color(hex: "667eea"))
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.tbCardShadow, radius: 8, x: 0, y: 4)
    }
}
 **/
// MARK: - Recent Sessions List
struct RecentSessionsList: View {
    @EnvironmentObject var focusManager: FocusManager
    
    var completedSessions: [FocusSession] {
        focusManager.sessions.filter { !$0.isActive }.prefix(10).map { $0 }
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Recent Sessions")
                    .font(.system(size: 18, weight: .semibold))
                Spacer()
            }
            
            if completedSessions.isEmpty {
                Text("No sessions yet")
                    .foregroundColor(.secondary)
                    .padding(.vertical, 20)
            } else {
                VStack(spacing: 12) {
                    ForEach(completedSessions) { session in
                        SessionRow(session: session)
                    }
                }
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.tbCardShadow, radius: 8, x: 0, y: 4)
    }
}

// MARK: - Session Row
struct SessionRow: View {
    let session: FocusSession
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: "667eea").opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: "clock.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Color(hex: "667eea"))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(session.taskName)
                    .font(.system(size: 16, weight: .medium))
                
                HStack(spacing: 8) {
                    Text(session.category)
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                    Text("•")
                        .foregroundColor(.secondary)
                    Text(session.startTime, style: .time)
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Text(session.formattedDuration)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(hex: "667eea"))
        }
        .padding(12)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Start Focus Sheet
struct StartFocusSheet: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var focusManager: FocusManager
    
    @State private var taskName = ""
    @State private var selectedCategory = "Study"
    
    let categories = ["Study", "Work", "Reading", "Exercise", "Project", "Other"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("What are you focusing on?") {
                    TextField("Task name", text: $taskName)
                        .font(.body)
                }
                
                Section("Category") {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                    .pickerStyle(.menu)
                }
            }
            .navigationTitle("Start Focus Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Start") {
                        focusManager.startTimer(taskName: taskName, category: selectedCategory)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(taskName.isEmpty)
                }
            }
        }
    }
}

// MARK: - Category Chart Card
struct CategoryChartCard: View {
    let title: String
    let icon: String
    let color: String
    let weeklyData: [DailyFocusSummary]
    let totalMinutes: Int
    
    private var maxMinutes: Int {
        weeklyData.map { $0.totalMinutes }.max() ?? 100
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Category Header
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color(hex: color).opacity(0.15))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundColor(Color(hex: color))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 18, weight: .bold))
                    Text("\(totalMinutes) min this week")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Text("\(String(format: "%.1f", Double(totalMinutes) / 60.0))h")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color(hex: color))
            }
            
            // Bar Chart
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(weeklyData) { day in
                    VStack(spacing: 6) {
                        // Bar
                        ZStack(alignment: .bottom) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.gray.opacity(0.1))
                                .frame(height: 120)
                            
                            RoundedRectangle(cornerRadius: 6)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: color), Color(hex: color).opacity(0.6)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(
                                    height: max(
                                        CGFloat(day.totalMinutes) / CGFloat(max(maxMinutes, 1)) * 120,
                                        day.totalMinutes > 0 ? 8 : 0
                                    )
                                )
                            
                            // Value on top of bar
                            if day.totalMinutes > 0 {
                                Text("\(day.totalMinutes)")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.bottom, 4)
                            }
                        }
                        
                        // Day label
                        Text(day.dayName)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding()
    }
}

#Preview("Focus") {
    FocusModeView()
        .environmentObject(FocusManager())
}
