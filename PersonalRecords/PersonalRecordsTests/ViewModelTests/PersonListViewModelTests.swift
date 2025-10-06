//
//  PersonListViewModelTests.swift
//  PersonalRecordsTests
//
//  Created by Renold Rajan on 10/5/25.
//

import XCTest
import Combine
import CoreData
@testable import PersonalRecords

class PersonListViewModelTests: XCTestCase {
    
    var viewModel: PersonListViewModel!
    var mockRepository: MockPersonRepository!
    var mockContext: NSManagedObjectContext!
    var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockContext = MockCoreDataStack.shared.context
        MockCoreDataStack.shared.clearDatabase()
        mockRepository = MockPersonRepository(context: mockContext)
        viewModel = PersonListViewModel(repository: mockRepository)
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() {
        viewModel = nil
        mockRepository = nil
        mockContext = nil
        cancellables = nil
        super.tearDown()
    }
    
    // MARK: - Fetch Tests
    
    func testFetchPersons_Success() {
        // Given
        let person1 = createMockPerson(name: "John Doe", gender: "Male")
        let person2 = createMockPerson(name: "Jane Smith", gender: "Female")
        mockRepository.persons = [person1, person2]
        
        let expectation = XCTestExpectation(description: "Fetch persons")
        
        // When
        viewModel.$persons
            .dropFirst() // Skip initial empty value
            .sink { persons in
                // Then
                XCTAssertEqual(persons.count, 2)
                XCTAssertEqual(persons[0].name, "John Doe")
                XCTAssertEqual(persons[1].name, "Jane Smith")
                XCTAssertEqual(self.mockRepository.fetchCallCount, 1)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.fetchPersons()
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testFetchPersons_EmptyList() {
        // Given
        mockRepository.persons = []
        
        let expectation = XCTestExpectation(description: "Fetch empty list")
        
        // When
        viewModel.$persons
            .dropFirst()
            .sink { persons in
                // Then
                XCTAssertEqual(persons.count, 0)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.fetchPersons()
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testFetchPersons_Failure() {
        // Given
        mockRepository.shouldFail = true
        
        let expectation = XCTestExpectation(description: "Fetch failure")
        
        // When
        viewModel.$errorMessage
            .compactMap { $0 }
            .sink { errorMessage in
                // Then
                XCTAssertFalse(errorMessage.isEmpty)
                XCTAssertEqual(errorMessage, "Fetch failed")
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.fetchPersons()
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    // MARK: - Delete Tests
    
    func testDeletePerson_Success() {
        // Given
        let person = createMockPerson(name: "To Delete", gender: "Male")
        mockRepository.persons = [person]
        
        let expectation = XCTestExpectation(description: "Delete person")
        expectation.expectedFulfillmentCount = 2 // Delete + refetch
        
        // When
        viewModel.$persons
            .dropFirst()
            .sink { persons in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.deletePerson(person)
        
        // Then
        wait(for: [expectation], timeout: 1.0)
        XCTAssertEqual(mockRepository.deleteCallCount, 1)
        XCTAssertEqual(mockRepository.fetchCallCount, 1) // Should refetch after delete
    }
    
    func testDeletePerson_Failure() {
        // Given
        let person = createMockPerson(name: "Cannot Delete", gender: "Male")
        mockRepository.shouldFail = true
        
        let expectation = XCTestExpectation(description: "Delete failure")
        
        // When
        viewModel.$errorMessage
            .compactMap { $0 }
            .sink { errorMessage in
                // Then
                XCTAssertEqual(errorMessage, "Delete failed")
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.deletePerson(person)
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    // MARK: - Helper Methods
    
    private func createMockPerson(name: String, gender: String) -> PersonalRecords.Person {
        let person = PersonalRecords.Person(context: mockContext)
        person.id = UUID()
        person.name = name
        person.gender = gender
        person.dateOfBirth = Date()
        person.createdAt = Date()
        return person
    }
}
