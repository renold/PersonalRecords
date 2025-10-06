//
//  PersonListViewModel.swift
//  PersonalRecords
//
//  Created by Renold Rajan on 10/4/25.
//
import Foundation
import Combine

class PersonListViewModel {
    private let repository: PersonRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    
    @Published var persons: [Person] = []
    @Published var errorMessage: String?
    
    init(repository: PersonRepositoryProtocol = PersonRepository()) {
        self.repository = repository
    }
    
    func fetchPersons() {
        repository.fetchAllPersons()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] persons in
                self?.persons = persons
            }
            .store(in: &cancellables)
    }
    
    func deletePerson(_ person: Person) {
           repository.deletePerson(person)
               .receive(on: DispatchQueue.main)
               .sink { [weak self] completion in
                   if case .failure(let error) = completion {
                       self?.errorMessage = error.localizedDescription
                   }
               } receiveValue: { [weak self] _ in
                   self?.fetchPersons()
               }
               .store(in: &cancellables)
    }
}


