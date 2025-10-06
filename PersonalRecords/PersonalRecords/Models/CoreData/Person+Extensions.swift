//
//  Person.swift
//  PersonalRecords
//
//  Created by Renold Rajan on 10/4/25.
//

import Foundation
import CoreData


extension Person {
    var age: Int {
        Calendar.current.dateComponents([.year], from: dateOfBirth ?? Date(), to: Date()).year ?? 0
    }
}
