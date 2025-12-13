import SwiftUI
import FirebaseFirestore
import FirebaseAuth
import Combine

class FocusManager: ObservableObject {
    @Published var currentSession: FocusSession?
    @Published var sessions: [FocusSession] = []
    @Published var isTimerRunning = false
    @Published var elapsedTime: Int = 0
    @Published var weeklyData: [DailyFocusSummary] = []
    @Published var categorySummaries: [CategorySummary] = []
    
    private var timer: Timer?
    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?
    
    init() {
        setupAuthListener()
    }
    
    private func setupAuthListener() {
        Auth.auth().addStateDidChangeListener { [weak self] _, user in
            if user != nil {
                self?.fetchSessions()
            } else {
                self?.stopTimer()
                self?.sessions = []
                self?.listener?.remove()
            }
        }
    }
    
    // MARK: - Fetch Sessions
    func fetchSessions() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        listener = db.collection("users")
            .document(userId)
            .collection("focusSessions")
            .order(by: "startTime", descending: true)
            .limit(to: 100)
            .addSnapshotListener { [weak self] snapshot, error in
                if let error = error {
                    print("❌ Error fetching sessions: \(error)")
                    return
                }
                
                guard let documents = snapshot?.documents else { return }
                
                self?.sessions = documents.compactMap { doc -> FocusSession? in
                    let data = doc.data()
                    
                    guard let userId = data["userId"] as? String,
                          let taskName = data["taskName"] as? String,
                          let category = data["category"] as? String,
                          let startTimeTimestamp = data["startTime"] as? Timestamp,
                          let duration = data["duration"] as? Int,
                          let isActive = data["isActive"] as? Bool,
                          let createdAtTimestamp = data["createdAt"] as? Timestamp else {
                        return nil
                    }
                    
                    let endTime = (data["endTime"] as? Timestamp)?.dateValue()
                    
                    return FocusSession(
                        id: doc.documentID,
                        userId: userId,
                        taskName: taskName,
                        category: category,
                        startTime: startTimeTimestamp.dateValue(),
                        endTime: endTime,
                        duration: duration,
                        isActive: isActive,
                        createdAt: createdAtTimestamp.dateValue()
                    )
                }
                
                // Calculate weekly data for graphs
                self?.calculateWeeklyData()
                self?.calculateCategorySummaries()
                
                // Check if there's an active session
                if let activeSession = self?.sessions.first(where: { $0.isActive }) {
                    self?.resumeSession(activeSession)
                }
            }
    }
    
    // MARK: - Start Timer
    func startTimer(taskName: String, category: String) {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        // IMPORTANT: Stop any existing timer first
        timer?.invalidate()
        timer = nil
        
        let session = FocusSession(
            userId: userId,
            taskName: taskName,
            category: category
        )
        
        currentSession = session
        elapsedTime = 0
        isTimerRunning = true
        
        // Save to Firestore
        saveSession(session)
        
        // Start background audio to keep app alive
        BackgroundAudioManager.shared.startBackgroundAudio()
        
        print("⏱️ Timer started - should count 1 per second")
        
        // Start timer - EXACTLY 1.0 second intervals
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.elapsedTime += 1
                
                // Debug log every 5 seconds
                if self.elapsedTime % 5 == 0 {
                    print("⏱️ Elapsed: \(self.elapsedTime) seconds")
                }
                
                // Update Firestore every 10 seconds
                if self.elapsedTime % 10 == 0 {
                    self.updateSessionDuration()
                }
            }
        }
        
        // Add timer to run loop for background execution
        if let timer = timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }
    
    // MARK: - Stop Timer
    func stopTimer() {
        timer?.invalidate()
        timer = nil
        isTimerRunning = false
        
        // Stop background audio
        BackgroundAudioManager.shared.stopBackgroundAudio()
        
        if var session = currentSession {
            session.duration = elapsedTime
            session.endTime = Date()
            session.isActive = false
            
            // Update in Firebase
            updateSession(session)
            
            // Force immediate recalculation
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.calculateWeeklyData()
            }
        }
        
        currentSession = nil
        elapsedTime = 0
    }
    
    // MARK: - Pause Timer
    func pauseTimer() {
        timer?.invalidate()
        timer = nil
        isTimerRunning = false
        
        // Stop background audio when paused
        BackgroundAudioManager.shared.stopBackgroundAudio()
        
        updateSessionDuration()
    }
    
    // MARK: - Resume Session
    func resumeSession(_ session: FocusSession) {
        // IMPORTANT: Stop any existing timer first
        timer?.invalidate()
        timer = nil
        
        currentSession = session
        elapsedTime = session.duration
        isTimerRunning = true
        
        // Restart background audio
        BackgroundAudioManager.shared.startBackgroundAudio()
        
        print("⏱️ Resuming timer from \(elapsedTime) seconds")
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.elapsedTime += 1
                
                if self.elapsedTime % 10 == 0 {
                    self.updateSessionDuration()
                }
            }
        }
        
        // Add to run loop
        if let timer = timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }
    
    // MARK: - Save Session
    private func saveSession(_ session: FocusSession) {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("❌ No user ID when saving session")
            return
        }
        
        let sessionData: [String: Any] = [
            "userId": session.userId,
            "taskName": session.taskName,
            "category": session.category,
            "startTime": Timestamp(date: session.startTime),
            "duration": session.duration,
            "isActive": session.isActive,
            "createdAt": Timestamp(date: session.createdAt)
        ]
        
        print("✅ Saving new session: \(session.id)")
        print("   Task: \(session.taskName)")
        print("   Category: \(session.category)")
        
        db.collection("users")
            .document(userId)
            .collection("focusSessions")
            .document(session.id)
            .setData(sessionData) { error in
                if let error = error {
                    print("❌ Error saving session: \(error.localizedDescription)")
                } else {
                    print("✅ Session saved successfully!")
                }
            }
    }
    
    // MARK: - Update Session Duration
    private func updateSessionDuration() {
        guard var session = currentSession,
              let userId = Auth.auth().currentUser?.uid else { return }
        
        session.duration = elapsedTime
        
        db.collection("users")
            .document(userId)
            .collection("focusSessions")
            .document(session.id)
            .updateData(["duration": elapsedTime])
    }
    
    // MARK: - Update Session
    private func updateSession(_ session: FocusSession) {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("❌ No user ID when updating session")
            return
        }
        
        var updateData: [String: Any] = [
            "duration": session.duration,
            "isActive": session.isActive
        ]
        
        if let endTime = session.endTime {
            updateData["endTime"] = Timestamp(date: endTime)
        }
        
        print("✅ Updating session: \(session.id)")
        print("   Duration: \(session.duration) seconds (\(session.durationInMinutes) minutes)")
        print("   isActive: \(session.isActive)")
        
        db.collection("users")
            .document(userId)
            .collection("focusSessions")
            .document(session.id)
            .updateData(updateData) { error in
                if let error = error {
                    print("❌ Error updating session: \(error.localizedDescription)")
                } else {
                    print("✅ Session updated successfully!")
                }
            }
    }
    
    // MARK: - Calculate Weekly Data
    private func calculateWeeklyData() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        var dailySummaries: [DailyFocusSummary] = []
        
        print("📊 Calculating weekly data from \(sessions.count) sessions")
        
        for dayOffset in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) else { continue }
            
            let sessionsForDay = sessions.filter { session in
                let isSameDay = calendar.isDate(session.startTime, inSameDayAs: date)
                let isNotActive = !session.isActive
                return isSameDay && isNotActive
            }
            
            let totalMinutes = sessionsForDay.reduce(0) { $0 + $1.durationInMinutes }
            
            print("   Day \(dayOffset): \(sessionsForDay.count) sessions, \(totalMinutes) minutes")
            
            dailySummaries.append(DailyFocusSummary(
                date: date,
                totalMinutes: totalMinutes,
                sessionCount: sessionsForDay.count
            ))
        }
        
        weeklyData = dailySummaries.reversed()
        print("✅ Weekly data calculated: \(weeklyData.count) days")
    }
    
    // MARK: - Calculate Category Summaries
    private func calculateCategorySummaries() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // Group sessions by category
        let completedSessions = sessions.filter { !$0.isActive }
        let groupedByCategory = Dictionary(grouping: completedSessions) { $0.category }
        
        var summaries: [CategorySummary] = []
        
        for (category, categorySessions) in groupedByCategory {
            // Calculate weekly data for this category
            var categoryWeeklyData: [DailyFocusSummary] = []
            
            for dayOffset in 0..<7 {
                guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) else { continue }
                
                let sessionsForDay = categorySessions.filter { session in
                    calendar.isDate(session.startTime, inSameDayAs: date)
                }
                
                let totalMinutes = sessionsForDay.reduce(0) { $0 + $1.durationInMinutes }
                
                categoryWeeklyData.append(DailyFocusSummary(
                    date: date,
                    totalMinutes: totalMinutes,
                    sessionCount: sessionsForDay.count
                ))
            }
            
            let totalMinutes = categorySessions.reduce(0) { $0 + $1.durationInMinutes }
            
            summaries.append(CategorySummary(
                category: category,
                totalMinutes: totalMinutes,
                sessionCount: categorySessions.count,
                weeklyData: categoryWeeklyData.reversed()
            ))
        }
        
        // Sort by total minutes (most used categories first)
        categorySummaries = summaries.sorted { $0.totalMinutes > $1.totalMinutes }
        
        print("✅ Category summaries calculated: \(categorySummaries.count) categories")
    }
    
    // MARK: - Get Today's Total Time
    func getTodaysTotalMinutes() -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        let todaySessions = sessions.filter {
            calendar.isDate($0.startTime, inSameDayAs: today) && !$0.isActive
        }
        
        let total = todaySessions.reduce(0) { $0 + $1.durationInMinutes }
        
        print("📊 Today's total: \(total) minutes from \(todaySessions.count) sessions")
        
        return total
    }
    
    deinit {
        timer?.invalidate()
        listener?.remove()
    }
}
