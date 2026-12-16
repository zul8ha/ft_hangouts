//
//  ContactDetailView.swift
//  ft_hangouts
//
//  Created by Zuleykha Pavlichenkova on 16.12.2026.
//  Copyright © 2026 Zuleykha Pavlichenkova. All rights reserved.
//

import UIKit

final class ContactDetailView: UIView {
    private let titleLabel = UILabel()
    private let valueLabel = UILabel()
    
    init(title: String) {
        super.init(frame: .zero)
        
        titleLabel.text = title
        setUpUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setUpUI() {
        titleLabel.font = .preferredFont(forTextStyle: .caption1)
        titleLabel.textColor = .secondaryLabel
        
        valueLabel.font = .preferredFont(forTextStyle: .body)
        valueLabel.textColor = .label
        valueLabel.numberOfLines = 0
        
        titleLabel.adjustsFontForContentSizeCategory = true
        valueLabel.adjustsFontForContentSizeCategory = true
        
        let stack = UIStackView(arrangedSubviews: [
            titleLabel,
            valueLabel
        ])
        
        stack.axis = .vertical
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        addSubview(stack)
        
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(
                equalTo: topAnchor, constant: 12),
            stack.bottomAnchor.constraint(
                equalTo: bottomAnchor, constant: -12),
            stack.leadingAnchor.constraint(
                equalTo: leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(
                equalTo: trailingAnchor, constant: -12)
        ])
    }
    
    func configure(value: String?) {
        valueLabel.text = value ?? "-"
    }
}
