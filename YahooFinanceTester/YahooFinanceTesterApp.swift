//
//  YahooFinanceTesterApp.swift
//  YahooFinanceTester
//
//  Created by Shuhei Kinugasa on 2026/01/04.
//

import SwiftUI
import CoreData

@main
struct YahooFinanceTesterApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
