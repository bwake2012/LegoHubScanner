// SelfAssemblingView.swift
//
// Created by Bob Wakefield on 2/2/25.
// for BotTime
//
// Using Swift 6.0
// Running on macOS 15.2
//
// Copyright © 2025 Cockleburr Software. All rights reserved.
//

import UIKit

protocol SelfAssemblingView {

    func setupSubViews(in view: UIView)
    func setupConstraints(in view: UIView)
    func setupView()
}

extension SelfAssemblingView {
    
    func addButton(
        titleText: String? = nil,
        image: UIImage? = nil,
        textStyle: UIFont.TextStyle = .body,
        backgroundColor: UIColor? = nil,
        voiceOverText: String? = nil
    ) -> UIButton {
        let button = UIButton()
        button.contentMode = .scaleToFill
        button.setContentCompressionResistancePriority(.required, for: .horizontal)
        button.setContentCompressionResistancePriority(.required, for: .vertical)
        button.contentHorizontalAlignment = .center
        button.contentVerticalAlignment = .center
        button.adjustsImageSizeForAccessibilityContentSizeCategory = true
        button.translatesAutoresizingMaskIntoConstraints = false
        button.configuration = .filled()
        if let backgroundColor {
            button.tintColor = backgroundColor
        }
        button.setTitle(titleText, for: .normal)
        button.setImage(image, for: .normal)
        button.titleLabel?.font = .preferredFont(forTextStyle: textStyle)
        button.titleLabel?.textAlignment = .center
        button.titleLabel?.numberOfLines = 0
        button.titleLabel?.lineBreakMode = .byWordWrapping
        button.titleLabel?.adjustsFontForContentSizeCategory = true
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget).isActive = true
        button.accessibilityLabel = voiceOverText ?? (titleText ?? "Unknown Button")
        return button
    }

    func addButton(
        action: UIAction,
        textStyle: UIFont.TextStyle = .body,
        backgroundColor: UIColor? = nil,
        voiceOverText: String? = nil
    ) -> UIButton {
        let button = UIButton(primaryAction: action)
        button.contentMode = .scaleToFill
        button.setContentCompressionResistancePriority(.required, for: .horizontal)
        button.setContentCompressionResistancePriority(.required, for: .vertical)
        button.contentHorizontalAlignment = .center
        button.contentVerticalAlignment = .center
        button.adjustsImageSizeForAccessibilityContentSizeCategory = true
        button.translatesAutoresizingMaskIntoConstraints = false
        button.configuration = .filled()
        if let backgroundColor {
            button.tintColor = backgroundColor
        }
        button.titleLabel?.font = .preferredFont(forTextStyle: textStyle)
        button.titleLabel?.textAlignment = .center
        button.titleLabel?.numberOfLines = 0
        button.titleLabel?.lineBreakMode = .byWordWrapping
        button.titleLabel?.adjustsFontForContentSizeCategory = true
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget).isActive = true
        return button
    }

    func addLabel(text: String, style: UIFont.TextStyle = .body, alignment: NSTextAlignment = .center, voiceOverText: String? = nil) -> UILabel {
        let label = UILabel()
        label.contentMode = .left
        label.text = text
        label.textAlignment = alignment
        label.lineBreakMode = .byWordWrapping
        label.numberOfLines = 0
        label.baselineAdjustment = .alignBaselines
        label.adjustsFontForContentSizeCategory = true
        label.adjustsFontSizeToFitWidth = false
        label.translatesAutoresizingMaskIntoConstraints = false
        label.accessibilityLabel = voiceOverText ?? text
        label.font = .preferredFont(forTextStyle: style)
        return label
    }
}
