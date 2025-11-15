import SwiftUI

struct ContentView: View {
    @State private var viewModel: WorkoutViewModel
    @State private var newWorkout = ""
    @State private var editingExercise: Exercise?
    
    init(viewModel: WorkoutViewModel) {
        _viewModel = State(initialValue: viewModel)
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Workout List grouped by type
                List {
                    // Group exercises by their type
                    let groupedExercises = Dictionary(grouping: viewModel.exercises) { $0.type.capitalized }
                    
                    ForEach(groupedExercises.keys.sorted(), id: \.self) { type in
                        Section(header: Text("\(type) Exercises")
                            .font(.headline)
                            .foregroundColor(.primary)
                        ) {
                            ForEach(groupedExercises[type] ?? []) { exercise in
                                HStack {
                                    Text(exercise.name)
                                        .font(.body)
                                    
                                    Spacer()
                                    
                                    // Display set count and weights
                                    ForEach(0..<exercise.sets.count, id: \.self) { index in
                                        Text(exercise.sets[index].weight.isEmpty ? "-" : exercise.sets[index].weight)
                                            .frame(width: 44, height: 32)
                                            .font(.subheadline)
                                            .foregroundColor(exercise.sets[index].weight.isEmpty ? .gray : .white)
                                            .background(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .fill(exercise.sets[index].weight.isEmpty ? Color.gray.opacity(0.2) : Color.blue.opacity(0.2))
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .stroke(exercise.sets[index].weight.isEmpty ? Color.gray.opacity(0.4) : Color.blue.opacity(0.4), lineWidth: 1)
                                            )
                                    }
                                }
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    editingExercise = exercise
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        viewModel.deleteExercise(exercise)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                    
                                    Button {
                                        editingExercise = exercise
                                    } label: {
                                        Label("Edit", systemImage: "pencil")
                                    }
                                    .tint(.blue)
                                }
                            }
                        }
                    }
                }
                
                // Add Exercise Section
                HStack {
                    TextField("Add Exercise", text: $newWorkout)
                        .padding(12)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                        )
                    
                    Button {
                        guard !newWorkout.isEmpty else { return }
                        viewModel.addExercise(name: newWorkout)
                        newWorkout = ""
                    } label: {
                        Image(systemName: "plus")
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(newWorkout.isEmpty ? Color.gray.opacity(0.3) : Color.blue)
                            .clipShape(Circle())
                            .shadow(radius: 2)
                    }
                    .disabled(newWorkout.isEmpty)
                }
                .padding()
            }
            .navigationTitle("Mice")
            .sheet(item: $editingExercise) { exercise in
                EditSetsView(
                    exercise: exercise,
                    viewModel: viewModel,
                    onDismiss: {
                        editingExercise = nil
                        viewModel.fetchExercises()
                    }
                )
            }
        }
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    let viewModel = WorkoutViewModel(context: context)
    return ContentView(viewModel: viewModel)
}
