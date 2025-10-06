//
//  PersonListViewController.swift
//  PersonalRecords
//
//  Created by Renold Rajan on 10/4/25.
//

import UIKit
import Combine

class PersonListViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    
    private let viewModel = PersonListViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    // Empty State View
    private lazy var emptyStateView: UIView = {
        let view = UIView(frame: tableView.bounds)
        view.backgroundColor = .systemBackground
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        // Icon
        let imageView = UIImageView(image: UIImage(systemName: "person.crop.circle.badge.plus"))
        imageView.tintColor = .systemGray3
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.heightAnchor.constraint(equalToConstant: 80).isActive = true
        imageView.widthAnchor.constraint(equalToConstant: 80).isActive = true
        
        // Title
        let titleLabel = UILabel()
        titleLabel.text = "No Personal Records"
        titleLabel.font = .systemFont(ofSize: 24, weight: .semibold)
        titleLabel.textColor = .secondaryLabel
        titleLabel.textAlignment = .center
        
        // Message
        let messageLabel = UILabel()
        messageLabel.text = "Tap the + button to add your first record"
        messageLabel.font = .systemFont(ofSize: 17)
        messageLabel.textColor = .tertiaryLabel
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        
        stackView.addArrangedSubview(imageView)
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(messageLabel)
        
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20)
        ])
        
        return view
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
        viewModel.fetchPersons()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.fetchPersons()
    }
    
    private func setupUI() {
        title = "Personal Records"
        
        let addButton = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(addButtonTapped))
        navigationItem.rightBarButtonItem = addButton
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "PersonCell")
    }
    
    private func setupBindings() {
        viewModel.$persons
            .receive(on: DispatchQueue.main)
            .sink { [weak self] persons in
                self?.updateEmptyState(persons: persons)
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
        
        viewModel.$errorMessage
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] message in
                self?.showAlert(title: "Error", message: message)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Empty State
    private func updateEmptyState(persons: [Person]) {
        if persons.isEmpty {
            tableView.backgroundView = emptyStateView
            tableView.separatorStyle = .none
        } else {
            tableView.backgroundView = nil
            tableView.separatorStyle = .singleLine
        }
    }
    
    @objc private func addButtonTapped() {
        navigateToDetail(person: nil)
    }
    
    private func navigateToDetail(person: Person?) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        
        if let splitVC = storyboard.instantiateViewController(
            withIdentifier: "PersonDetailSplitViewController"
        ) as? UISplitViewController {
            
            if let navVC = splitVC.viewControllers.last as? UINavigationController,
               let detailVC = navVC.topViewController as? PersonDetailViewController {
                
                detailVC.viewModel = PersonDetailViewModel(person: person)
                
                let isLandscape = UIScreen.main.bounds.width > UIScreen.main.bounds.height
                
                if isLandscape {
                    // Landscape - show both panels
                    splitVC.preferredDisplayMode = .oneBesideSecondary
                } else {
                    // Portrait - hide master
                    splitVC.preferredDisplayMode = .secondaryOnly
                }
                
                splitVC.preferredPrimaryColumnWidthFraction = 0.3
                splitVC.presentsWithGesture = false
                splitVC.modalPresentationStyle = .fullScreen
                present(splitVC, animated: true)
            }
        }
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDelegate & UITableViewDataSource

extension PersonListViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.persons.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PersonCell", for: indexPath)
        let person = viewModel.persons[indexPath.row]
        
        var config = cell.defaultContentConfiguration()
        config.text = person.name
        config.secondaryText = "\(person.gender ?? "") • \(person.age) years"
        cell.contentConfiguration = config
        cell.accessoryType = .disclosureIndicator
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let person = viewModel.persons[indexPath.row]
        navigateToDetail(person: person)
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let person = viewModel.persons[indexPath.row]
            viewModel.deletePerson(person)
        }
    }
}
