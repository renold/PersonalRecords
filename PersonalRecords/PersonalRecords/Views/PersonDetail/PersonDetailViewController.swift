import UIKit
import Combine

class PersonDetailViewController: UIViewController {
    
    // UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let mainStackView = UIStackView()
    
    // Name Section
    private let nameLabel = UILabel()
    private let nameTextField = UITextField()
    
    // Gender Section
    private let genderLabel = UILabel()
    private let genderSegmentedControl = UISegmentedControl()
    
    // Date of Birth Section
    private let dobLabel = UILabel()
    private let dateOfBirthPicker = UIDatePicker()
    
    // Age Section
    private let ageLabel = UILabel()
    private let ageValueLabel = UILabel()
    
    // MARK: - Properties
    var viewModel: PersonDetailViewModel!
    private var cancellables = Set<AnyCancellable>()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        setupBindings()
        configureInitialValues()
    }
    
    // UI Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = viewModel.person == nil ? "Add Person" : "Edit Person"
        
        // Navigation buttons
        let saveButton = UIBarButtonItem(barButtonSystemItem: .save, target: self, action: #selector(saveButtonTapped))
        let cancelButton = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(cancelButtonTapped))
        navigationItem.rightBarButtonItem = saveButton
        navigationItem.leftBarButtonItem = cancelButton
        
        // Configure Scroll View
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        // Configure Content View
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        // Configure Main Stack View
        mainStackView.axis = .vertical
        mainStackView.spacing = 24
        mainStackView.alignment = .fill
        mainStackView.distribution = .fill
        mainStackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(mainStackView)
        
        // Add all
        setupNameSection()
        setupGenderSection()
        setupDOBSection()
        setupAgeSection()
    }
    
    private func setupNameSection() {
        let sectionStack = createSectionStack()
        
        // Name Label
        nameLabel.text = "Name"
        nameLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        sectionStack.addArrangedSubview(nameLabel)
        
        // Name Text Field
        nameTextField.placeholder = "Enter name"
        nameTextField.borderStyle = .roundedRect
        nameTextField.autocapitalizationType = .words
        nameTextField.returnKeyType = .done
        nameTextField.delegate = self
        nameTextField.heightAnchor.constraint(equalToConstant: 44).isActive = true
        nameTextField.addTarget(self, action: #selector(nameTextFieldChanged), for: .editingChanged)
        sectionStack.addArrangedSubview(nameTextField)
        
        mainStackView.addArrangedSubview(sectionStack)
    }
    
    private func setupGenderSection() {
        let sectionStack = createSectionStack()
        
        // Gender Label
        genderLabel.text = "Gender"
        genderLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        sectionStack.addArrangedSubview(genderLabel)
        
        // Gender Segmented Control
        genderSegmentedControl.removeAllSegments()
        for (index, gender) in viewModel.genderOptions.enumerated() {
            genderSegmentedControl.insertSegment(withTitle: gender, at: index, animated: false)
        }
        genderSegmentedControl.addTarget(self, action: #selector(genderChanged), for: .valueChanged)
        sectionStack.addArrangedSubview(genderSegmentedControl)
        
        mainStackView.addArrangedSubview(sectionStack)
    }
    
    private func setupDOBSection() {
        let sectionStack = createSectionStack()
        
        // DOB Label
        dobLabel.text = "Date of Birth"
        dobLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        sectionStack.addArrangedSubview(dobLabel)
        
        // Date Picker
        dateOfBirthPicker.datePickerMode = .date
        dateOfBirthPicker.preferredDatePickerStyle = .wheels
        dateOfBirthPicker.maximumDate = Date()
        dateOfBirthPicker.addTarget(self, action: #selector(datePickerChanged), for: .valueChanged)
        sectionStack.addArrangedSubview(dateOfBirthPicker)
        
        mainStackView.addArrangedSubview(sectionStack)
    }
    
    private func setupAgeSection() {
        let sectionStack = createSectionStack()
        
        // Age Label
        ageLabel.text = "Age"
        ageLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        sectionStack.addArrangedSubview(ageLabel)
        
        // Age Value Label
        ageValueLabel.text = "0 years"
        ageValueLabel.font = .systemFont(ofSize: 17)
        ageValueLabel.textColor = .secondaryLabel
        sectionStack.addArrangedSubview(ageValueLabel)
        
        mainStackView.addArrangedSubview(sectionStack)
    }
    
    // MARK: - Constraints
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Scroll View
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Content View
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Main Stack View
            mainStackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            mainStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            mainStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            mainStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    // MARK: - Helper Methods
    private func createSectionStack() -> UIStackView {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        stack.alignment = .fill
        stack.distribution = .fill
        return stack
    }
    
    private func configureInitialValues() {
        nameTextField.text = viewModel.name
        dateOfBirthPicker.date = viewModel.dateOfBirth
        
        if let index = viewModel.genderOptions.firstIndex(of: viewModel.gender) {
            genderSegmentedControl.selectedSegmentIndex = index
        }
    }
    
    private func setupBindings() {
        viewModel.$age
            .receive(on: DispatchQueue.main)
            .sink { [weak self] age in
                self?.ageValueLabel.text = "\(age) years"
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
    
    // MARK: - Actions
    @objc private func nameTextFieldChanged() {
        viewModel.name = nameTextField.text ?? ""
    }
    
    @objc private func datePickerChanged() {
        viewModel.dateOfBirth = dateOfBirthPicker.date
    }
    
    @objc private func genderChanged() {
        viewModel.gender = viewModel.genderOptions[genderSegmentedControl.selectedSegmentIndex]
    }
    
    @objc private func saveButtonTapped() {
        viewModel.savePerson { [weak self] success in
            if success {
                self?.dismiss(animated: true)
            }
        }
    }
    
    @objc private func cancelButtonTapped() {
        dismiss(animated: true)
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITextFieldDelegate
extension PersonDetailViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
