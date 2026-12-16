//
//  OverviewContactViewController.swift
//  ft_hangouts
//
//  Created by Zuleykha Pavlichenkova on 31.03.2024.
//  Copyright © 2024 Zuleykha Pavlichenkova. All rights reserved.
//

import UIKit
import CoreData
import MessageUI
import ContactsUI

final class OverviewContactViewController: UIViewController, MFMessageComposeViewControllerDelegate, CNContactViewControllerDelegate {
    
    // MARK: data rows
    private let phoneRow = ContactDetailView(
        title: String(localized: "Phone number")
    )

    private let emailRow = ContactDetailView(
        title: String(localized: "Email")
    )

    private let birthDateRow = ContactDetailView(
        title: String(localized: "Birth date")
    )
    
    // MARK: UI
    private lazy var contactDetailsStackView: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [
            phoneRow,
            emailRow,
            birthDateRow
        ])
        
        stack.axis = .vertical
        stack.alignment = .fill
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        stack.backgroundColor = .secondarySystemBackground
        stack.layer.cornerRadius = 12
        
        return stack
    }()
    
    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.backgroundColor = .secondarySystemBackground
        return scrollView
    }()
    
    private lazy var backgroundView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 15
        view.backgroundColor = .tertiarySystemBackground
        
        return view
    }()
    
    private lazy var mainStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.distribution = .equalSpacing
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.spacing = 32
        return stackView
    }()
    
    private let profileHeaderView = ProfileHeaderView()
    
    // Buttons
    private lazy var buttonsStackView: UIStackView = {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .horizontal
        stack.distribution = .equalSpacing
        stack.spacing = 16
        return stack
    }()
    
    private lazy var sendMessageButton: UIButton = {
        var configuration = UIButton.Configuration.filled()
        configuration.buttonSize = .large
        configuration.cornerStyle = .medium
        configuration.baseBackgroundColor = .secondarySystemBackground
        configuration.imagePlacement = .top
        configuration.baseForegroundColor = .secondaryLabel
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 32, bottom: 16, trailing: 32)

        configuration.title = String(localized: "message")
        configuration.image = UIImage(systemName: "message.fill")

        let button = UIButton(configuration: configuration)
        button.addTarget(self, action: #selector(sendMessagePressed), for: .touchUpInside)
        return button
    }()
    
    private lazy var makeCallButton: UIButton = {
        var configuration = UIButton.Configuration.filled()
        configuration.buttonSize = .large
        configuration.cornerStyle = .medium
        configuration.baseBackgroundColor = .secondarySystemBackground
        configuration.imagePlacement = .top
        configuration.baseForegroundColor = .secondaryLabel
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 52, bottom: 16, trailing: 52)

        configuration.title = String(localized: "call")
        configuration.image = UIImage(systemName: "phone.fill")
        
        let button = UIButton(configuration: configuration)
        button.addTarget(self, action: #selector(makeACallPressed), for: .touchUpInside)
        return button
    }()

    private lazy var deleteButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitleColor(.systemRed, for: .normal)
        button.setTitle(String(localized: " Delete contact"), for: .normal)
        button.addTarget(self, action: #selector(deleteButtonPressed), for: .touchUpInside)
        return button
    }()
    
    private let contact: DBContact
    // MARK: MFMessageComposeViewControllerDelegate, CNContactViewControllerDelegate variables
    private let store = CNContactStore()
    
    // MARK: CoreData variable
    private var context: NSManagedObjectContext {
        let application = UIApplication.shared
        let appDelegate = application.delegate as! AppDelegate
        let context = appDelegate.persistentContainer.viewContext
        return context
    }
    
    // MARK: - Init
    init(for contact: DBContact) {
        self.contact = contact
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    //MARK: - View Lyfe cycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        configure(with: contact)
    }
    
    // MARK: - Set Up UI
    
    private func setUpUI() {
        setUpScrollView()
        setUpBackgroundView()
        setUpMainStackView()
        setUpProfileHeaderView()
        setUpButtons()
        setUpContactDetails()
        setUpDeleteButton()
    }
    
    private func setUpContactDetails() {
        mainStackView.addArrangedSubview(contactDetailsStackView)
        
        NSLayoutConstraint.activate([
            contactDetailsStackView.widthAnchor.constraint(
                equalTo: mainStackView.widthAnchor,
                multiplier: 0.9
            )
        ])
    }

    private func setUpScrollView() {
        view.addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 8),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -8),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -8),
        ])
    }
    
    private func setUpBackgroundView() {
        scrollView.addSubview(backgroundView)
        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 36),
            backgroundView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -16),
            backgroundView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, multiplier: 0.9),
            backgroundView.centerXAnchor.constraint(equalTo: scrollView.centerXAnchor)
        ])
    }
    
    private func setUpMainStackView() {
        backgroundView.addSubview(mainStackView)
        NSLayoutConstraint.activate([
            mainStackView.topAnchor.constraint(equalTo: backgroundView.topAnchor),
            mainStackView.leadingAnchor.constraint(equalTo: backgroundView.leadingAnchor),
            mainStackView.trailingAnchor.constraint(equalTo: backgroundView.trailingAnchor),
            mainStackView.bottomAnchor.constraint(equalTo: backgroundView.bottomAnchor, constant: -36),
        ])
    }
    
    private func setUpProfileHeaderView() {
        mainStackView.addArrangedSubview(profileHeaderView)
        profileHeaderView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            // to set the width of the stackView
            profileHeaderView.widthAnchor.constraint(equalTo: mainStackView.widthAnchor),
        ])
    }
    
    private func setUpButtons() {
        mainStackView.addArrangedSubview(buttonsStackView)
        buttonsStackView.addArrangedSubview(sendMessageButton)
        buttonsStackView.addArrangedSubview(makeCallButton)
    }
    
    private func setUpDeleteButton() {
        mainStackView.addArrangedSubview(deleteButton)
        NSLayoutConstraint.activate([
            deleteButton.centerXAnchor.constraint(equalTo: mainStackView.centerXAnchor)
        ])
    }
    
    private func configure(with contact: DBContact) {
        guard
            case let name = contact.firstName,
            let lastName = contact.lastName
        else { return }
        
        profileHeaderView.profileNameLabel.text = name + " " + lastName
        profileHeaderView.userPicure.image = contact.userPicture
            .flatMap { UIImage(data: $0) }
        ?? UIImage(systemName: "person.crop.circle.fill")
        
        phoneRow.configure(value: contact.phoneNumber)
        emailRow.configure(value: contact.email)
        
        birthDateRow.configure(
            value: contact.birthDate?.formatted(
                date: .long,
                time: .omitted
            )
        )

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .edit,
            target: self,
            action: #selector(onEditTapped)
        )
    }
    
    // MARK: - Buttons Actions
    @objc func onEditTapped() {
        let editViewController = AddEditContactViewController(mode: .edit(contact))
        navigationController?.pushViewController(editViewController, animated: true)
    }
    
    @objc func sendMessagePressed() {
        guard MFMessageComposeViewController.canSendText() else {
            showError(message: "SMS services are not available.")
            return
        }
        
        guard let phoneNumber = contact.phoneNumber,
              !phoneNumber.isEmpty else {
            showError(message: "Phone number is missing.")
            return
        }
        
        let composeVC = MFMessageComposeViewController()
        composeVC.messageComposeDelegate = self
        composeVC.recipients = [phoneNumber]
        present(composeVC, animated: true)
    }
    
    private func showError(message: String) {
        let alert = UIAlertController(
            title: String(localized: "Error"),
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(title: "OK", style: .default)
        )

        present(alert, animated: true)
    }
    
    func messageComposeViewController(_ controller: MFMessageComposeViewController,
                                      didFinishWith result: MessageComposeResult) {
        // Dismiss the message compose view controller.
        controller.dismiss(animated: true, completion: nil)}

    
    @objc func makeACallPressed() {
        guard let phoneNumber = contact.phoneNumber,
              !phoneNumber.isEmpty else { return }

        if let url = URL(string: "tel://" + phoneNumber) {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }
    }
    
    @objc func deleteButtonPressed() {
        showConfirmation()
    }
    
    private func showConfirmation() {
        let alert = UIAlertController(
            title: "",
            message: String(localized: "Delete immediately - \(contact.firstName)"),
            preferredStyle: .alert
        )
        let deleteAction = UIAlertAction(
            title: String(localized: "Delete"),
            style: .destructive,
            handler: {_ in
                self.context.delete(self.contact)
                do {
                    try self.context.save()
                } catch {
                    print("Couldn't delete the contact. \(error)")
                }
                self.navigationController?.popViewController(animated: true)
            }
        )
        
        let cancelAction = UIAlertAction(
//            title: "Cancel",
            title: String(localized: "Cancel"),
            style: .cancel,
            handler: nil
        )
        alert.addAction(deleteAction)
        alert.addAction(cancelAction)
        present(alert, animated: true, completion: nil)
    }
}
