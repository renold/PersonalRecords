Develop an iPad application with the requirements below.

Initial Screen Setup

Add a UITableView to display a list of saved records.
Include an Add icon in the top navigation bar.
Add Record Flow

On tapping the Add icon, navigate to a new screen with a split view layout:
Left Panel: Static navigation section titled Personal Details.
Right Panel: A form with the following fields:
Name (UITextField)
Gender (UISegmentedControl or UIPickerView)
DOB (UIDatePicker)
Age (UILabel — auto-calculated from DOB)
Add a Save button in the top navigation bar.
Save Record in DB

Use any local DB to store records.
On tapping Save:
Validate input.
Save the record in DB via a ViewModel.
Navigate back to the initial screen.
List View with Record Management

Bind the UITableView to a ViewModel fetching records from DB.
Implement swipe-to-delete to remove records from both the list and DB.
On tapping a record, navigate to the Add Record screen pre-populated with that record’s details for editing.
Update Record Functionality

On the Add Record screen, when editing an existing record, update it in DB via the ViewModel upon saving.
Ensure the initial screen’s UITableView reflects the updates seamlessly.
Technical Requirements

Follow MVVM architecture — use ViewModels for DB operations and business logic.
Use UIKit and Storyboard for UI.
Use any local DB of your choice.
Use Combine to observe DB changes and update UI in real time.
Follow best practices for clean, maintainable code.
Use Git for source control.

/// TODO: improvements
Add Localization/Language support
Add themes 
