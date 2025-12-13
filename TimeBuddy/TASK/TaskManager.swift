import SwiftUI
import FirebaseFirestore
import FirebaseAuth
import Combine

class TaskManager: ObservableObject {
    @Published var tasks: [FirestoreTask] = []
    @Published var isLoading: Bool = false
    
    // Stats
    @Published var completedTasksCount: Int = 0
    @Published var totalHoursSpent: Double = 0.0
    @Published var currentStreak: Int = 0
    
    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?
    
    init() {
        // Start listening for auth changes
        setupAuthListener()
    }
    
    private func setupAuthListener() {
        Auth.auth().addStateDidChangeListener { [weak self] _, user in
            if user != nil {
                self?.fetchTasks()
                self?.fetchStats()
            } else {
                self?.tasks = []
                self?.listener?.remove()
                self?.listener = nil
                self?.resetStats()
            }
        }
    }
    
    // MARK: - Fetch Tasks
    func fetchTasks() {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("❌ No user authenticated")
            return
        }
        
        print("✅ Fetching tasks for user: \(userId)")
        isLoading = true
        
        // Real-time listener
        listener = db.collection("users")
            .document(userId)
            .collection("tasks")
            .order(by: "dueDate")
            .addSnapshotListener { [weak self] snapshot, error in
                self?.isLoading = false
                
                if let error = error {
                    print("❌ Error fetching tasks: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    print("⚠️ No documents found")
                    return
                }
                
                print("✅ Found \(documents.count) tasks")
                
                self?.tasks = documents.compactMap { doc -> FirestoreTask? in
                    let data = doc.data()
                    
                    guard let title = data["title"] as? String,
                          let description = data["description"] as? String,
                          let dueDateTimestamp = data["dueDate"] as? Timestamp,
                          let isCompleted = data["isCompleted"] as? Bool,
                          let priority = data["priority"] as? String,
                          let category = data["category"] as? String,
                          let estimatedMinutes = data["estimatedMinutes"] as? Int,
                          let actualMinutes = data["actualMinutes"] as? Int,
                          let createdAtTimestamp = data["createdAt"] as? Timestamp else {
                        print("⚠️ Invalid task data in document: \(doc.documentID)")
                        return nil
                    }
                    
                    return FirestoreTask(
                        id: doc.documentID,
                        title: title,
                        description: description,
                        dueDate: dueDateTimestamp.dateValue(),
                        isCompleted: isCompleted,
                        priority: priority,
                        category: category,
                        estimatedMinutes: estimatedMinutes,
                        actualMinutes: actualMinutes,
                        createdAt: createdAtTimestamp.dateValue()
                    )
                }
                
                // Update stats whenever tasks change
                self?.calculateStats()
            }
    }
    
    // MARK: - Calculate Stats
    private func calculateStats() {
        // Completed tasks count
        completedTasksCount = tasks.filter { $0.isCompleted }.count
        
        // Total hours spent (from completed tasks)
        let totalMinutes = tasks.filter { $0.isCompleted }
            .reduce(0) { $0 + $1.estimatedMinutes }
        totalHoursSpent = Double(totalMinutes) / 60.0
        
        // Calculate streak
        currentStreak = calculateStreak()
    }
    
    private func calculateStreak() -> Int {
        let calendar = Calendar.current
        var streak = 0
        var currentDate = calendar.startOfDay(for: Date())
        
        // Sort tasks by date
        let sortedTasks = tasks.sorted { $0.dueDate > $1.dueDate }
        
        // Check each day going backwards
        for dayOffset in 0..<30 { // Check last 30 days
            let checkDate = calendar.date(byAdding: .day, value: -dayOffset, to: currentDate)!
            let tasksOnDay = sortedTasks.filter {
                calendar.isDate($0.dueDate, inSameDayAs: checkDate)
            }
            
            let completedOnDay = tasksOnDay.filter { $0.isCompleted }
            
            if !completedOnDay.isEmpty {
                streak += 1
            } else if dayOffset > 0 {
                // Streak is broken if no completed tasks on a day (after the first day)
                break
            }
        }
        
        return streak
    }
    
    // MARK: - Fetch Stats
    func fetchStats() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        db.collection("users")
            .document(userId)
            .collection("stats")
            .document("summary")
            .getDocument { [weak self] snapshot, error in
                if let data = snapshot?.data() {
                    self?.completedTasksCount = data["completedTasks"] as? Int ?? 0
                    self?.totalHoursSpent = data["totalHours"] as? Double ?? 0.0
                    self?.currentStreak = data["currentStreak"] as? Int ?? 0
                }
            }
    }
    
    // MARK: - Update Stats in Firestore
    private func updateStatsInFirestore() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        let statsData: [String: Any] = [
            "completedTasks": completedTasksCount,
            "totalHours": totalHoursSpent,
            "currentStreak": currentStreak,
            "lastUpdated": Timestamp(date: Date())
        ]
        
        db.collection("users")
            .document(userId)
            .collection("stats")
            .document("summary")
            .setData(statsData, merge: true)
    }
    
    private func resetStats() {
        completedTasksCount = 0
        totalHoursSpent = 0.0
        currentStreak = 0
    }
    
    // MARK: - Add Task
    func addTask(
        title: String,
        description: String,
        dueDate: Date,
        priority: Priority,
        category: Category,
        estimatedMinutes: Int,
        completion: @escaping (Bool, String?) -> Void
    ) {
        guard let userId = Auth.auth().currentUser?.uid else {
            completion(false, "User not authenticated. Please log in again.")
            return
        }
        
        print("✅ Adding task for user: \(userId)")
        
        let taskData: [String: Any] = [
            "title": title,
            "description": description,
            "dueDate": Timestamp(date: dueDate),
            "isCompleted": false,
            "priority": priority.rawValue,
            "category": category.rawValue,
            "estimatedMinutes": estimatedMinutes,
            "actualMinutes": 0,
            "createdAt": Timestamp(date: Date())
        ]
        
        db.collection("users")
            .document(userId)
            .collection("tasks")
            .addDocument(data: taskData) { error in
                if let error = error {
                    print("❌ Error adding task: \(error.localizedDescription)")
                    completion(false, error.localizedDescription)
                } else {
                    print("✅ Task added successfully")
                    completion(true, nil)
                }
            }
    }
    
    // MARK: - Update Task
    func updateTask(_ task: FirestoreTask, completion: @escaping (Bool) -> Void) {
        guard let userId = Auth.auth().currentUser?.uid else {
            completion(false)
            return
        }
        
        let taskData: [String: Any] = [
            "title": task.title,
            "description": task.description,
            "dueDate": Timestamp(date: task.dueDate),
            "isCompleted": task.isCompleted,
            "priority": task.priority,
            "category": task.category,
            "estimatedMinutes": task.estimatedMinutes,
            "actualMinutes": task.actualMinutes
        ]
        
        db.collection("users")
            .document(userId)
            .collection("tasks")
            .document(task.id)
            .updateData(taskData) { error in
                if let error = error {
                    print("❌ Error updating task: \(error.localizedDescription)")
                }
                completion(error == nil)
            }
    }
    
    // MARK: - Toggle Task Completion
    func toggleTaskCompletion(_ task: FirestoreTask) {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        db.collection("users")
            .document(userId)
            .collection("tasks")
            .document(task.id)
            .updateData(["isCompleted": !task.isCompleted]) { error in
                if let error = error {
                    print("❌ Error toggling task: \(error.localizedDescription)")
                }
            }
    }
    
    // MARK: - Delete Task
    func deleteTask(_ task: FirestoreTask, completion: @escaping (Bool) -> Void) {
        guard let userId = Auth.auth().currentUser?.uid else {
            completion(false)
            return
        }
        
        db.collection("users")
            .document(userId)
            .collection("tasks")
            .document(task.id)
            .delete { error in
                if let error = error {
                    print("❌ Error deleting task: \(error.localizedDescription)")
                }
                completion(error == nil)
            }
    }
    
    // MARK: - Get Tasks for Date
    func tasksForDate(_ date: Date) -> [FirestoreTask] {
        tasks.filter { Calendar.current.isDate($0.dueDate, inSameDayAs: date) }
    }
    
    // MARK: - Check if Date has Tasks
    func hasTasksOnDate(_ date: Date) -> Bool {
        !tasksForDate(date).isEmpty
    }
    
    deinit {
        listener?.remove()
    }
}
