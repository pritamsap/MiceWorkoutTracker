//
//  EditSetsView.swift
//  Mice
//
//  Created by pritam on 2025-11-06.
//

import SwiftUI

struct EditSetsView: View {
    @ObservedObject var exercise: Exercise
    var viewModel: WorkoutViewModel
    let onDismiss: () -> Void
    @FocusState private var focusedField: UUID?
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Exercise Name", text: $exercise.name)
                    HStack {
                        TextField("Exercise Type", text: $exercise.type)
                            .textFieldStyle(.roundedBorder)
                    }
                }
                
                Section("Sets") {
                    ForEach($exercise.sets) { $set in
                        HStack {
                            Text("Set \(exercise.sets.firstIndex(where: { $0.id == set.id })! + 1)")
                                .frame(width: 60, alignment: .leading)
                            
                            TextField("Weight", text: $set.weight)
                                .keyboardType(.decimalPad)
                                .textFieldStyle(.roundedBorder)
                                .focused($focusedField, equals: set.id)
                            
                            Text("lbs")
                                .foregroundColor(.secondary)
                        }
                    }
                    .onDelete { indexSet in
                        exercise.sets.remove(atOffsets: indexSet)
                    }
                    
                    Button {
                        exercise.sets.append(WorkoutSet())
                    } label: {
                        Label("Add Set", systemImage: "plus.circle.fill")
                    }
                }
            }
            .navigationTitle("Edit Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        viewModel.updateExercise(exercise)
                        onDismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    let viewModel = WorkoutViewModel(context: context)
    let exercise = Exercise(
        name: "Bench Press",
        sets: [
            WorkoutSet(id: UUID(), weight: "50"),
            WorkoutSet(id: UUID(), weight: "55"),
            WorkoutSet(id: UUID(), weight: "55")
        ],
        type: "pull"
    )
    
    EditSetsView(
        exercise: exercise,
        viewModel: viewModel,
        onDismiss: {}
    )
}
