//
//  MiceApp.swift
//  Mice
//
//  Created by pritam on 2025-11-03.
//

import SwiftUI

@main
struct MiceApp: App {
    let persistenceController = PersistenceController.shared
    
    var body: some Scene {
        WindowGroup {
            let viewModel = WorkoutViewModel(context: persistenceController.container.viewContext)
            ContentView(viewModel: viewModel)
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
