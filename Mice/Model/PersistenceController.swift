//
//  PersistenceController.swift
//  Mice
//
//  Created by pritam on 2025-11-08.
//

import Foundation
import CoreData


struct PersistenceController {
    static let shared = PersistenceController()
    
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "WorkoutModel")
        
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Unable to load persistent stores: \(error)")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
    
    // Preview instance for SwiftUI previews
    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let viewContext = controller.container.viewContext
        
        // Create sample data for preview
        let exercise = ExerciseEntity(context: viewContext)
        exercise.id = UUID()
        exercise.name = "Sample Exercise"
        exercise.orderIndex = 0
        
        for i in 0..<3 {
            let set = SetEntity(context: viewContext)
            set.id = UUID()
            set.weight = ""
            set.orderIndex = Int16(i)
            set.exercise = exercise
        }
        
        try? viewContext.save()
        return controller
    }()
}
