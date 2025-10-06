//
//  PersonExtensionTests.swift
//  PersonalRecordsTests
//
//  Created by Renold Rajan on 10/5/25.
//

import XCTest
import CoreData
@testable import PersonalRecords

class PersonExtensionTests: XCTestCase {
    
    var mockContext: NSManagedObjectContext!
    
    override func setUp() {
        super.setUp()
        mockContext = MockCoreDataStack.shared.context
        MockCoreDataStack.shared.clearDatabase()
    }
    
    override func tearDown() {
        mockContext = nil
        super.tearDown()
    }
    
    func testAge_BornToday() {
        // Given
        let person = Person(context: mockContext)
        person.dateOfBirth = Date()
        
        // When
        let age = person.age
        
        // Then
        XCTAssertEqual(age, 0)
    }
    
    func testAge_Born30YearsAgo() {
        // Given
        let person = Person(context: mockContext)
        let calendar = Calendar.current
        person.dateOfBirth = calendar.date(byAdding: .year, value: -30, to: Date())
        
        // When
        let age = person.age
        
        // Then
        XCTAssertEqual(age, 30)
    }
    
    func testAge_Born1YearAgo() {
        // Given
        let person = Person(context: mockContext)
        let calendar = Calendar.current
        person.dateOfBirth = calendar.date(byAdding: .year, value: -1, to: Date())
        
        // When
        let age = person.age
        
        // Then
        XCTAssertEqual(age, 1)
    }
    
    func testAge_NilDateOfBirth() {
        // Given
        let person = Person(context: mockContext)
        person.dateOfBirth = nil
        
        // When
        let age = person.age
        
        // Then
        XCTAssertEqual(age, 0)
    }
}
