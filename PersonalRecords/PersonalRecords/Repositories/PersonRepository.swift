//
//  PersonRepository.swift
//  PersonalRecords
//
//  Created by Renold Rajan on 10/4/25.
//

import Combine
import CoreData
import UIKit


class PersonRepository: PersonRepositoryProtocol {
    private var context: NSManagedObjectContext {
            guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
                fatalError("Unable to get AppDelegate")
            }
            return appDelegate.persistentContainer.viewContext
    }
    
    func fetchAllPersons() -> AnyPublisher<[Person], Error> {
        return Future { promise in
            let fetchRequest: NSFetchRequest<Person> = Person.fetchRequest()
            fetchRequest.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
            
            do {
                let persons = try self.context.fetch(fetchRequest)
                promise(.success(persons))
            } catch {
                promise(.failure(error))
            }
        }.eraseToAnyPublisher()
    }
    
    func savePerson(name: String, gender: String, dateOfBirth: Date) -> AnyPublisher<Void, Error> {
        return Future { promise in
            let person = Person(context: self.context)
            person.id = UUID()
            person.name = name
            person.gender = gender
            person.dateOfBirth = dateOfBirth
            person.createdAt = Date()
            
            do {
                try self.context.save()
                promise(.success(()))
            } catch {
                promise(.failure(error))
            }
        }.eraseToAnyPublisher()
    }
    
    func updatePerson(_ person: Person, name: String, gender: String, dateOfBirth: Date) -> AnyPublisher<Void, Error> {
        return Future { promise in
            person.name = name
            person.gender = gender
            person.dateOfBirth = dateOfBirth
            
            do {
                try self.context.save()
                promise(.success(()))
            } catch {
                promise(.failure(error))
            }
        }.eraseToAnyPublisher()
    }
    
    func deletePerson(_ person: Person) -> AnyPublisher<Void, Error> {
        return Future { promise in
            self.context.delete(person)
            
            do {
                try self.context.save()
                promise(.success(()))
            } catch {
                promise(.failure(error))
            }
        }.eraseToAnyPublisher()
    }
}
