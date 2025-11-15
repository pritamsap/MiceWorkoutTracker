//
//  Models.swift
//  Mice
//
//  Created by pritam on 2025-11-08.
//

import Foundation
import SwiftUI

class WorkoutSet: Identifiable, ObservableObject {
    let id: UUID
    @Published var weight: String
    
    init(id: UUID = UUID(), weight: String = "") {
        self.id = id
        self.weight = weight
    }
}

class Exercise: Identifiable, ObservableObject {
    let id: UUID
    @Published var name: String
    @Published var sets: [WorkoutSet]
    @Published var type: String
    
    init(id: UUID = UUID(), name: String, sets: [WorkoutSet], type: String) {
        self.id = id
        self.name = name
        self.sets = sets
        self.type = type
    }
}

