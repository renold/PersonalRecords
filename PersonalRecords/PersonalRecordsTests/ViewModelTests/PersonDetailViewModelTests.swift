//
//  PersonDetailViewModelTests.swift
//  PersonalRecordsTests
//
//  Created by Renold Rajan on 10/5/25.
//

import XCTest
import Combine
import CoreData
@testable import PersonalRecords


class PersonDetailViewModelTests: XCTestCase {
    
    var viewModel: PersonDetailViewModel!
    var mockRepository: MockPersonRepository!
    var mockContext: NSManagedObjectContext!
    var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockContext = MockCoreDataStack.shared.context
        MockCoreDataStack.shared.clearDatabase()
        mockRepository = MockPersonRepository(context: mockContext)
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() {
        viewModel = nil
        mockRepository = nil
        mockContext = nil
        cancellables = nil
        super.tearDown()
    }
    
    // MARK: - Initialization Tests
    
    func testInit_NewPerson() {
        // Given & When
        viewModel = PersonDetailViewModel(person: nil, repository: mockRepository)
        
        // Then
        XCTAssertNil(viewModel.person)
        XCTAssertEqual(viewModel.name, "")
        XCTAssertEqual(viewModel.gender, "Male")
        XCTAssertNotNil(viewModel.dateOfBirth)
        XCTAssertEqual(viewModel.age, 0)
        XCTAssertFalse(viewModel.isValid)
    }
    
    func testInit_ExistingPerson() {
        // Given
        let person = createMockPerson(name: "John Doe", gender: "Female", age: 30)
        
        // When
        viewModel = PersonDetailViewModel(person: person, repository: mockRepository)
        
        // Then
        XCTAssertNotNil(viewModel.person)
        XCTAssertEqual(viewModel.name, "John Doe")
        XCTAssertEqual(viewModel.gender, "Female")
        XCTAssertTrue(viewModel.isValid)
    }
    
    // MARK: - Validation Tests
    
    func testValidation_EmptyName() {
        // Given
        viewModel = PersonDetailViewModel(person: nil, repository: mockRepository)
        
        // When
        viewModel.name = ""
        
        // Then
        XCTAssertFalse(viewModel.isValid)
    }
    
    func testValidation_WhitespaceName() {
        // Given
        viewModel = PersonDetailViewModel(person: nil, repository: mockRepository)
        
        // When
        viewModel.name = "   "
        
        // Then
        XCTAssertFalse(viewModel.isValid)
    }
    
    func testValidation_ValidName() {
        // Given
        viewModel = PersonDetailViewModel(person: nil, repository: mockRepository)
        
        let expectation = XCTestExpectation(description: "Validation")
        
        // When
        viewModel.$isValid
            .dropFirst() // Skip initial value
            .sink { isValid in
                // Then
                XCTAssertTrue(isValid)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.name = "John Doe"
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    // MARK: - Age Calculation Tests
    
    func testAgeCalculation_CurrentDate() {
        // Given
        viewModel = PersonDetailViewModel(person: nil, repository: mockRepository)
        
        let expectation = XCTestExpectation(description: "Age calculation")
        
        // When
        viewModel.$age
            .dropFirst()
            .sink { age in
                // Then
                XCTAssertEqual(age, 0)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.dateOfBirth = Date()
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testAgeCalculation_30YearsAgo() {
        // Given
        viewModel = PersonDetailViewModel(person: nil, repository: mockRepository)
        
        let calendar = Calendar.current
        let thirtyYearsAgo = calendar.date(byAdding: .year, value: -30, to: Date())!
        
        let expectation = XCTestExpectation(description: "Age calculation")
        
        // When
        viewModel.$age
            .dropFirst()
            .sink { age in
                // Then
                XCTAssertEqual(age, 30)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.dateOfBirth = thirtyYearsAgo
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    // MARK: - Save Tests
    
    func testSavePerson_NewPerson_Success() {
        // Given
        viewModel = PersonDetailViewModel(person: nil, repository: mockRepository)
        viewModel.name = "John Doe"
        viewModel.gender = "Male"
        viewModel.dateOfBirth = Date()
        
        let expectation = XCTestExpectation(description: "Save new person")
        
        // When
        viewModel.savePerson { success in
            // Then
            XCTAssertTrue(success)
            XCTAssertEqual(self.mockRepository.saveCallCount, 1)
            XCTAssertEqual(self.mockRepository.updateCallCount, 0)
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testSavePerson_ExistingPerson_Success() {
        // Given
        let person = createMockPerson(name: "John Doe", gender: "Male", age: 30)
        viewModel = PersonDetailViewModel(person: person, repository: mockRepository)
        viewModel.name = "Jane Doe"
        
        let expectation = XCTestExpectation(description: "Update person")
        
        // When
        viewModel.savePerson { success in
            // Then
            XCTAssertTrue(success)
            XCTAssertEqual(self.mockRepository.saveCallCount, 0)
            XCTAssertEqual(self.mockRepository.updateCallCount, 1)
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testSavePerson_InvalidData() {
        // Given
        viewModel = PersonDetailViewModel(person: nil, repository: mockRepository)
        viewModel.name = "" // Invalid
        
        let expectation = XCTestExpectation(description: "Save invalid data")
        
        // When
        viewModel.savePerson { success in
            // Then
            XCTAssertFalse(success)
            XCTAssertEqual(self.mockRepository.saveCallCount, 0)
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testSavePerson_Failure() {
        // Given
        mockRepository.shouldFail = true
        viewModel = PersonDetailViewModel(person: nil, repository: mockRepository)
        viewModel.name = "John Doe"
        
        let expectation = XCTestExpectation(description: "Save failure")
        
        // When
        viewModel.savePerson { success in
            // Then
            XCTAssertFalse(success)
            XCTAssertNotNil(self.viewModel.errorMessage)
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    // MARK: - Gender Options Tests
    
    func testGenderOptions() {
        // Given
        viewModel = PersonDetailViewModel(person: nil, repository: mockRepository)
        
        // When & Then
        XCTAssertEqual(viewModel.genderOptions.count, 3)
        XCTAssertTrue(viewModel.genderOptions.contains("Male"))
        XCTAssertTrue(viewModel.genderOptions.contains("Female"))
        XCTAssertTrue(viewModel.genderOptions.contains("Other"))
    }
    
    // MARK: - Helper Methods
    
    private func createMockPerson(name: String, gender: String, age: Int) -> PersonalRecords.Person {
        let person = PersonalRecords.Person(context: mockContext)
        person.id = UUID()
        person.name = name
        person.gender = gender
        
        let calendar = Calendar.current
        person.dateOfBirth = calendar.date(byAdding: .year, value: -age, to: Date())
        person.createdAt = Date()
        
        return person
    }
}
