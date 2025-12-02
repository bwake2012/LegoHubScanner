// SpinControl.swift
//
// Created by Bob Wakefield on 11/25/25.
// for LegoHubScanner
//
// Using Swift 6.0
// Running on macOS 26.1
//

import UIKit
import Combine

class SpinControl<T: BinaryInteger>: UIControl, SelfAssemblingView, ObservableObject {

    func setZero() { self.value = 0 }

    private func min(_ lhs: T, _ rhs: T) -> T {
        lhs < rhs ? lhs : rhs
    }

    private func max(_ lhs: T, _ rhs: T) -> T {
        lhs < rhs ? rhs : lhs
    }

    init(frame: CGRect, min: T = -100, max: T = 100) {

        self.min = min
        self.max = max

        super.init(frame: frame)

        setupView()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    @Published private(set) var value: T = 0 {
        didSet {
            label.text = "\(abs(Int32(value)))"
            if value == 0 {
                upButton.setImage(upArrow, for: .normal)
                downButton.setImage(downArrow, for: .normal)
            } else if value == -1 {
                downButton.setImage(downArrowFill, for: .normal)
            } else if value == 1 {
                upButton.setImage(upArrowFill, for: .normal)
            }
        }
    }

    private var min: T
    private var max: T

    private lazy var upArrow = UIImage(systemName: "arrowtriangle.up")
    private lazy var upArrowFill = UIImage(systemName: "arrowtriangle.up.fill")
    private lazy var downArrow = UIImage(systemName: "arrowtriangle.down")
    private lazy var downArrowFill = UIImage(systemName: "arrowtriangle.down.fill")

    private lazy var upAction = UIAction(title: "", image: upArrow) { [weak self] _ in
        guard let self else { return }
        self.value = min(self.max, self.value + 1)
    }

    private lazy var downAction = UIAction(title: "", image: downArrow) { [weak self] action in
        guard let self else { return }
        self.value = max(self.min, self.value - 1)
    }

    private lazy var upButton: UIButton = {
        let button = UIButton(primaryAction: upAction)
        button.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            button.widthAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget),
            button.heightAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget),
        ])
        button.layer.cornerRadius = .minTouchTarget / 2
        button.backgroundColor = .lightGray
        return button
    }()

    private lazy var downButton: UIButton = {
        let button = UIButton(primaryAction: downAction)
        button.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            button.widthAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget),
            button.heightAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget),
        ])
        button.backgroundColor = .lightGray
        button.layer.cornerRadius = .minTouchTarget / 2
        return button
    }()

    private lazy var label: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.text = "0"
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var spinStack: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [upButton, label, downButton])
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = 8
        return stackView
    }()

    func setupSubViews(in view: UIView) {
        view.addSubview(spinStack)
    }

    func setupConstraints(in view: UIView) {
        NSLayoutConstraint.activate([
            spinStack.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            spinStack.topAnchor.constraint(equalTo: view.topAnchor),
            view.trailingAnchor.constraint(equalTo: spinStack.trailingAnchor),
            view.bottomAnchor.constraint(equalTo: spinStack.bottomAnchor),
        ])
    }

    func setupView() {
        setupSubViews(in: self)

        setupConstraints(in: self)
    }


}

@available(iOS 17, *)
#Preview {
    SpinControl<Int8>(frame: .zero)
}
