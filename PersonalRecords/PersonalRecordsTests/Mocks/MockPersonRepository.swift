//
//  MockPersonRepository.swift
//  PersonalRecordsTests
//
//  Created by Renold Rajan on 10/5/25.
//


import Foundation
import Combine
import CoreData
@testable import PersonalRecords

class MockPersonRepository: PersonRepositoryProtocol {
    
    // Mock data storage
    var persons: [PersonalRecords.Person] = []
    
    // Flags for testing
    var shouldFail = false
    var fetchCallCount = 0
    var saveCallCount = 0
    var updateCallCount = 0
    var deleteCallCount = 0
    
    // Mock Core Data context
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    // MARK: - PersonRepositoryProtocol Implementation
    
    func fetchAllPersons() -> AnyPublisher<[PersonalRecords.Person], any Error> {
        fetchCallCount += 1
        
        return Future<[PersonalRecords.Person], any Error> { [weak self] promise in
            guard let self = self else {
                let error = NSError(domain: "Test", code: 0, userInfo: nil)
                promise(.failure(error))
                return
            }
            
            if self.shouldFail {
                let error = NSError(
                    domain: "Test",
                    code: 1,
                    userInfo: [NSLocalizedDescriptionKey: "Fetch failed"]
                )
                promise(.failure(error))
            } else {
                promise(.success(self.persons))
            }
        }.eraseToAnyPublisher()
    }
    
    func savePerson(name: String, gender: String, dateOfBirth: Date) -> AnyPublisher<Void, any Error> {
        saveCallCount += 1
        
        return Future<Void, any Error> { [weak self] promise in
            guard let self = self else {
                let error = NSError(domain: "Test", code: 0, userInfo: nil)
                promise(.failure(error))
                return
            }
            
            if self.shouldFail {
                let error = NSError(
                    domain: "Test",
                    code: 2,
                    userInfo: [NSLocalizedDescriptionKey: "Save failed"]
                )
                promise(.failure(error))
            } else {
                let person = PersonalRecords.Person(context: self.context)
                person.id = UUID()
                person.name = name
                person.gender = gender
                person.dateOfBirth = dateOfBirth
                person.createdAt = Date()
                self.persons.append(person)
                promise(.success(()))
            }
        }.eraseToAnyPublisher()
    }
    
    func updatePerson(_ person: PersonalRecords.Person, name: String, gender: String, dateOfBirth: Date) -> AnyPublisher<Void, any Error> {
        updateCallCount += 1
        
        return Future<Void, any Error> { [weak self] promise in
            guard let self = self else {
                let error = NSError(domain: "Test", code: 0, userInfo: nil)
                promise(.failure(error))
                return
            }
            
            if self.shouldFail {
                let error = NSError(
                    domain: "Test",
                    code: 3,
                    userInfo: [NSLocalizedDescriptionKey: "Update failed"]
                )
                promise(.failure(error))
            } else {
                person.name = name
                person.gender = gender
                person.dateOfBirth = dateOfBirth
                promise(.success(()))
            }
        }.eraseToAnyPublisher()
    }
    
    func deletePerson(_ person: PersonalRecords.Person) -> AnyPublisher<Void, any Error> {
        deleteCallCount += 1
        
        return Future<Void, any Error> { [weak self] promise in
            guard let self = self else {
                let error = NSError(domain: "Test", code: 0, userInfo: nil)
                promise(.failure(error))
                return
            }
            
            if self.shouldFail {
                let error = NSError(
                    domain: "Test",
                    code: 4,
                    userInfo: [NSLocalizedDescriptionKey: "Delete failed"]
                )
                promise(.failure(error))
            } else {
                if let index = self.persons.firstIndex(where: { $0.id == person.id }) {
                    self.persons.remove(at: index)
                }
                promise(.success(()))
            }
        }.eraseToAnyPublisher()
    }
    
    // MARK: - Helper Methods
    
    func reset() {
        persons.removeAll()
        shouldFail = false
        fetchCallCount = 0
        saveCallCount = 0
        updateCallCount = 0
        deleteCallCount = 0
    }
}
