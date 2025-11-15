//
//  WorkoutViewModel.swift
//  Mice
//
//  Created by pritam on 2025-11-08.
//

import Foundation
import CoreData
import SwiftUI
import Observation


@Observable
class WorkoutViewModel {
    private var viewContext: NSManagedObjectContext
    
    var exercises: [Exercise] = []
    
    init(context: NSManagedObjectContext) {
        self.viewContext = context
        fetchExercises()
    }
        
    // MARK: - fetch Exercises
    func fetchExercises() {
        let request: NSFetchRequest<ExerciseEntity> = ExerciseEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \ExerciseEntity.orderIndex, ascending: true)]
        
        do {
            let entites = try viewContext.fetch(request)
            exercises = entites.map { entity in
                Exercise(from: entity)
            }
        } catch {
            print("Error fetching exercises: \(error)")
        }
    }
    
    // MARK: - Add Exercise
    func addExercise(name: String, type: String = "pull") {
        let entity = ExerciseEntity(context: viewContext)
        entity.id = UUID()
        entity.name = name
        entity.type = type
        entity.orderIndex = Int16(exercises.count)
        
        // Add 3 default empty sets
        for i in 0..<3 {
            let setEntity = SetEntity(context: viewContext)
            setEntity.id = UUID()
            setEntity.weight = ""
            setEntity.orderIndex = Int16(i)
            setEntity.exercise = entity
        }
        
        saveContext()
        fetchExercises()
    }
    
    // MARK: - Update Exercise
    func updateExercise(_ exercise: Exercise) {
        let request: NSFetchRequest<ExerciseEntity> = ExerciseEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", exercise.id as CVarArg)
        
        do {
            let entities = try viewContext.fetch(request)
            if let entity = entities.first {
                entity.name = exercise.name
                entity.type = exercise.type
                
                // Delete existing sets
                if let existingSets = entity.sets as? Set<SetEntity> {
                    existingSets.forEach { viewContext.delete($0)}
                }
                
                //
                for (index, set) in exercise.sets.enumerated() {
                    let setEntity = SetEntity(context: viewContext)
                    setEntity.id = set.id
                    setEntity.weight = set.weight
                    setEntity.orderIndex = Int16(index)
                    setEntity.exercise = entity
                }
                
                saveContext()
                fetchExercises()
            }
        } catch  {
            print("Error updating exercise: \(error)")
        }
    }
    
    
    // MARK: - Delete
    func deleteExercise(_ exercise: Exercise) {
        let request: NSFetchRequest<ExerciseEntity> = ExerciseEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", exercise.id as CVarArg)
        
        do {
            let entities = try viewContext.fetch(request)
            if let entity = entities.first {
                viewContext.delete(entity)
                saveContext()
                fetchExercises()
            }
        } catch {
            print("Error deleting exercise: \(error)")
        }
    }
    
    // MARK: - Save
    private func saveContext() {
        if viewContext.hasChanges {
            do {
                try viewContext.save()
            } catch {
                print("Error saving context: \(error)")
            }
        }
    }
}

// MARK: - Extension to convert between Core Data and SwiftUI models
extension Exercise {
    convenience init(from entity: ExerciseEntity) {
        let id = entity.id ?? UUID()
        let name = entity.name ?? ""
        let type = entity.type ?? "pull"
        
        let setEntities = (entity.sets as? Set<SetEntity> ?? [])
            .sorted { $0.orderIndex < $1.orderIndex }
        
        let sets = setEntities.map { setEntity in
            WorkoutSet(id: setEntity.id ?? UUID(), weight: setEntity.weight ?? "")
        }
        
        self.init(id: id, name: name, sets: sets, type: type)
    }
}



