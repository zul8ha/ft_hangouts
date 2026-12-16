//
//  HomepageViewController.swift
//  ft_hangouts
//
//  Created by Heidi Merianne on 9/8/23.
//  Copyright © 2023 Zuleykha Pavlichenkova. All rights reserved.
//

import UIKit
import CoreData

final class HomepageViewController: UIViewController {
    
    var contacts: [DBContact] = []
    var context: NSManagedObjectContext {
        let application = UIApplication.shared
        let appDelegate = application.delegate as! AppDelegate
        let context = appDelegate.persistentContainer.viewContext
        return context
    }
    
    private lazy var tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .insetGrouped)
        table.translatesAutoresizingMaskIntoConstraints = false
        table.dataSource = self
        table.delegate = self
        table.register(HomepageTableViewCell.self, forCellReuseIdentifier: "homepageTableViewCell")
        table.backgroundColor = .secondarySystemBackground
        return table
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = String(localized: "ft_hangouts")
        
        // Retrieve the color from User Defaults
        if let retrievedColor = getColorFromUserDefaults(key: "selectedColorKey") {
            navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: retrievedColor]
        } else {
            print("Color not found in UserDefaults.")
        }
        setUpUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        let fs = DBContact.fetchRequest()
        
        do {
            let dbContacts = try context.fetch(fs)
            contacts = dbContacts
        } catch let error as NSError {
            print("Couldn't fetch. \(error), \(error.userInfo)")
        }
        tableView.reloadData()
    }
    
    func setUpUI() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(addTapped))
        
        let setColorImage = UIImage(systemName: "paintbrush.fill")
        let setHeaderColorButton = UIButton(type: .system)
        setHeaderColorButton.setImage(setColorImage, for: .normal)
        setHeaderColorButton.addTarget(self, action: #selector(setHeaderColorTapped), for: .touchUpInside)
        let setColorBarButtonItem = UIBarButtonItem(customView: setHeaderColorButton)
        navigationItem.leftBarButtonItem = setColorBarButtonItem
        
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 8),
            tableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -8),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -8)
        ])
    }
    
    @objc func addTapped() {
        let addViewController = AddEditContactViewController(mode: .add)
        navigationController?.pushViewController(addViewController, animated: true)
    }
    
    @objc func setHeaderColorTapped() {
        presentColorPicker()
    }
    
    func presentColorPicker() {
        let colorPicker = UIColorPickerViewController()
        colorPicker.title = "Background Color"
        colorPicker.supportsAlpha = false
        colorPicker.delegate = self
        colorPicker.modalPresentationStyle = .popover
        colorPicker.popoverPresentationController?.sourceItem = self.navigationItem.rightBarButtonItem
        self.present(colorPicker, animated: true)
    }
}

extension HomepageViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return contacts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let contact = contacts[indexPath.row]
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: "homepageTableViewCell", for: indexPath
            ) as? HomepageTableViewCell else { return UITableViewCell()}
        
        cell.configure(with: contact)
        return cell
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        true
    }
    
    func tableView(
        _ tableView: UITableView,
        commit editingStyle: UITableViewCell.EditingStyle,
        forRowAt indexPath: IndexPath
    ) {
        guard editingStyle == .delete else { return }
        
        context.delete(contacts[indexPath.row])
        do {
            try context.save()
            contacts.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .automatic)
        } catch {
            context.rollback()
            showError(message: "Couldn't delete the contact")
        }
    }
    
    func showError(message: String) -> Void {
        print("SMS services are not available.")
    }

}

extension HomepageViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let contact = contacts[indexPath.row]
        
        let overviewContact = OverviewContactViewController(for: contact)
        navigationController?.pushViewController(overviewContact, animated: true)
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

// MARK: - Setting a Header Color
extension HomepageViewController: UIColorPickerViewControllerDelegate {
    func colorPickerViewControllerDidSelectColor(_ viewController: UIColorPickerViewController) {
        
        let selectedColor = viewController.selectedColor
        navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: selectedColor]
        
        saveColorToUserDefaults(color: selectedColor, key: "selectedColorKey")
        
        dismiss(animated: true)
    }
    
    // Save the selected color to UserDefaults
    func saveColorToUserDefaults(color: UIColor, key: String) {
        if let colorData = color.toData() {
            UserDefaults.standard.set(colorData, forKey: key)
        }
    }

    // Retrieve the color from UserDefaults
    func getColorFromUserDefaults(key: String) -> UIColor? {
        if let colorData = UserDefaults.standard.data(forKey: key) {
            return colorData.toColor()
        }
        return nil
    }
}

// Extension to convert UIColor to Data
extension UIColor {
    func toData() -> Data? {
        return try! NSKeyedArchiver.archivedData(withRootObject: self, requiringSecureCoding: false)
    }
}

// Extension to convert Data to UIColor
extension Data {
    func toColor() -> UIColor? {
        return try! NSKeyedUnarchiver.unarchivedObject(ofClass: UIColor.self, from: self)
    }
}
