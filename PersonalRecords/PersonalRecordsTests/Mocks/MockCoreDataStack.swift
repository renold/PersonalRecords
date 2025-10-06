//
//  MockCoreDataStack.swift
//  PersonalRecordsTests
//
//  Created by Renold Rajan on 10/5/25.
//

//
//  MockCoreDataStack.swift
//  PersonalRecordsTests
//

import CoreData
@testable import PersonalRecords

class MockCoreDataStack {
    
    static let shared = MockCoreDataStack()
    
    private init() {}
    
    lazy var persistentContainer: NSPersistentContainer = {
        // Get the model from the main app bundle
        guard let modelURL = Bundle(for: PersonalRecords.AppDelegate.self)
            .url(forResource: "PersonalRecords", withExtension: "momd"),
              let model = NSManagedObjectModel(contentsOf: modelURL) else {
            fatalError("Unable to load Core Data model")
        }
        
        let container = NSPersistentContainer(name: "PersonalRecords", managedObjectModel: model)
        
        // Using in-memory store for testing
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        container.persistentStoreDescriptions = [description]
        
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Unable to load persistent stores: \(error)")
            }
        }
        
        return container
    }()
    
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    func clearDatabase() {
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = PersonalRecords.Person.fetchRequest()
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        
        do {
            try context.execute(deleteRequest)
            try context.save()
        } catch {
            print("Error clearing database: \(error)")
        }
    }
}
