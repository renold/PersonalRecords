//
//  PersonRepositoryTests.swift
//  PersonalRecordsTests
//
//  Created by Renold Rajan on 10/5/25.
//

import XCTest
import Combine
import CoreData
@testable import PersonalRecords

class PersonRepositoryTests: XCTestCase {
    
    var repository: PersonRepository!
    var mockContext: NSManagedObjectContext!
    var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockContext = MockCoreDataStack.shared.context
        MockCoreDataStack.shared.clearDatabase()
        repository = PersonRepository()
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() {
        repository = nil
        mockContext = nil
        cancellables = nil
        super.tearDown()
    }
    
    // MARK: - Fetch Tests
    
    func testFetchAllPersons_EmptyDatabase() {
        // Given
        let expectation = XCTestExpectation(description: "Fetch empty database")
        
        // When
        repository.fetchAllPersons()
            .sink(receiveCompletion: { completion in
                if case .failure = completion {
                    XCTFail("Should not fail")
                }
            }, receiveValue: { persons in
                // Then
                XCTAssertEqual(persons.count, 0)
                expectation.fulfill()
            })
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    // MARK: - Save Tests
    
    func testSavePerson_Success() {
        // Given
        let expectation = XCTestExpectation(description: "Save person")
        
        // When
        repository.savePerson(name: "Test User", gender: "Male", dateOfBirth: Date())
            .sink(receiveCompletion: { completion in
                if case .failure(let error) = completion {
                    XCTFail("Should not fail: \(error)")
                }
            }, receiveValue: {
                // Then - Verify by fetching
                self.repository.fetchAllPersons()
                    .sink(receiveCompletion: { _ in }, receiveValue: { persons in
                        XCTAssertEqual(persons.count, 1)
                        XCTAssertEqual(persons.first?.name, "Test User")
                        XCTAssertEqual(persons.first?.gender, "Male")
                        expectation.fulfill()
                    })
                    .store(in: &self.cancellables)
            })
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 2.0)
    }
    
    // MARK: - Update Tests
    
    func testUpdatePerson_Success() {
        // Given
        let person = PersonalRecords.Person(context: mockContext)
        person.id = UUID()
        person.name = "Original Name"
        person.gender = "Male"
        person.dateOfBirth = Date()
        person.createdAt = Date()
        
        try? mockContext.save()
        
        let expectation = XCTestExpectation(description: "Update person")
        
        // When
        repository.updatePerson(person, name: "Updated Name", gender: "Female", dateOfBirth: Date())
            .sink(receiveCompletion: { completion in
                if case .failure(let error) = completion {
                    XCTFail("Should not fail: \(error)")
                }
            }, receiveValue: {
                // Then
                XCTAssertEqual(person.name, "Updated Name")
                XCTAssertEqual(person.gender, "Female")
                expectation.fulfill()
            })
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    // MARK: - Delete Tests
    
    func testDeletePerson_Success() {
        // Given
        let person = PersonalRecords.Person(context: mockContext)
        person.id = UUID()
        person.name = "To Delete"
        person.gender = "Male"
        person.dateOfBirth = Date()
        person.createdAt = Date()
        
        try? mockContext.save()
        
        let expectation = XCTestExpectation(description: "Delete person")
        
        // When
        repository.deletePerson(person)
            .sink(receiveCompletion: { completion in
                if case .failure(let error) = completion {
                    XCTFail("Should not fail: \(error)")
                }
            }, receiveValue: {
                // Then - Verify by fetching
                self.repository.fetchAllPersons()
                    .sink(receiveCompletion: { _ in }, receiveValue: { persons in
                        XCTAssertEqual(persons.count, 0)
                        expectation.fulfill()
                    })
                    .store(in: &self.cancellables)
            })
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 2.0)
    }
}
