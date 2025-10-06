//
//  PersonDetailViewModel.swift
//  PersonalRecords
//
//  Created by Renold Rajan on 10/4/25.
//

import Foundation
import Combine


class PersonDetailViewModel {
    private let repository: PersonRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    
    var person: Person?
    
    @Published var name: String = ""
    @Published var gender: String = "Male"
    @Published var dateOfBirth: Date = Date()
    @Published var age: Int = 0
    @Published var isValid: Bool = false
    @Published var errorMessage: String?
    
    let genderOptions = ["Male", "Female", "Other"]
    
    init(person: Person? = nil, repository: PersonRepositoryProtocol = PersonRepository()) {
        self.person = person
        self.repository = repository
        
        if let person = person {
            self.name = person.name ?? ""
            self.gender = person.gender ?? "Male"
            self.dateOfBirth = person.dateOfBirth ?? Date()
        }
        
        setupBindings()
    }
    
    private func setupBindings() {
        $dateOfBirth
            .map { [weak self] dob in
                Calendar.current.dateComponents([.year], from: dob, to: Date()).year ?? 0
            }
            .assign(to: &$age)
        
        Publishers.CombineLatest($name, $dateOfBirth)
            .map { name, _ in
                !name.trimmingCharacters(in: .whitespaces).isEmpty
            }
            .assign(to: &$isValid)
    }
    
    func savePerson(completion: @escaping (Bool) -> Void) {
        guard isValid else {
            errorMessage = "Please fill in all required fields"
            completion(false)
            return
        }
        
        if let existingPerson = person {
            repository.updatePerson(existingPerson, name: name, gender: gender, dateOfBirth: dateOfBirth)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] result in
                    if case .failure(let error) = result {
                        self?.errorMessage = error.localizedDescription
                        completion(false)
                    }
                } receiveValue: { _ in
                    completion(true)
                }
                .store(in: &cancellables)
        } else {
            repository.savePerson(name: name, gender: gender, dateOfBirth: dateOfBirth)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] result in
                    if case .failure(let error) = result {
                        self?.errorMessage = error.localizedDescription
                        completion(false)
                    }
                } receiveValue: { _ in
                    completion(true)
                }
                .store(in: &cancellables)
        }
    }
}
