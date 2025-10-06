//
//  PersonRepositoryProtocol.swift
//  PersonalRecords
//
//  Created by Renold Rajan on 10/4/25.
//

import Foundation
import Combine
import CoreData

protocol PersonRepositoryProtocol {
    func fetchAllPersons() -> AnyPublisher<[Person], Error>
    func savePerson(name: String, gender: String, dateOfBirth: Date) -> AnyPublisher<Void, Error>
    func updatePerson(_ person: Person, name: String, gender: String, dateOfBirth: Date) -> AnyPublisher<Void, Error>
    func deletePerson(_ person: Person) -> AnyPublisher<Void, Error>
}
