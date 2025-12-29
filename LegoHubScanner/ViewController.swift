// ViewController.swift
//
// Created by Bob Wakefield on 11/21/25.
// for LegoHubScanner
//
// Using Swift 6.0
// Running on macOS 26.1
//
// 
//

import UIKit

import SmartBotKitLWP

import CoreBluetooth

import Combine

typealias SmartSpeed = SmartBotKitLWP.Speed

class ViewController: UIViewController {

    private var cancellables: Set<AnyCancellable> = []

    lazy var hubScanner: PoweredUpHubScanner = PoweredUpHubScanner()

    override init(nibName nibNameOrNil: String? = nil, bundle nibBundleOrNil: Bundle? = nil) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        hubScanner.stopScanning()
        hubScanner.disconnect()
    }

    lazy var startScanning = UIAction(title: "Start") { [weak self] _ in

        self?.startScanningButton.isHidden = true
        self?.stopScanningButton.isHidden = false

        self?.hubScanner.startScanning()
    }

    lazy var stopScanning = UIAction(title: "Stop") { [weak self] _ in

        self?.stopScanningButton.isHidden = true
        self?.startScanningButton.isHidden = false

        self?.hubScanner.stopScanning()
    }

    lazy var disconnectAction = UIAction(title: "Disconnect") { [weak self] _ in

        self?.hubScanner.disconnect()
    }

    lazy var stopImage = UIImage(systemName: "octagon.fill")

    lazy var allStop = UIAction(title: "", image: stopImage) { [weak self] _ in

        self?.leftSpinControl.setZero()
        self?.rightSpinControl.setZero()
    }

    lazy var startScanningButton: UIButton = {
        let button = UIButton(primaryAction: startScanning)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.titleLabel?.font = .preferredFont(forTextStyle: .title3)
        NSLayoutConstraint.activate([
            button.widthAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget),
            button.heightAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget),
        ])
        return button
    }()

    lazy var stopScanningButton: UIButton = {
        let button = UIButton(primaryAction: stopScanning)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.titleLabel?.font = .preferredFont(forTextStyle: .title3)
        button.isHidden = true
        NSLayoutConstraint.activate([
            button.widthAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget),
            button.heightAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget),
        ])
        return button
    }()

    lazy var scanLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Scanning:"
        label.textAlignment = .right
        label.font = .preferredFont(forTextStyle: .title3)
        return label
    }()

    lazy var scanStack: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [scanLabel, startScanningButton, stopScanningButton])
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 16
        NSLayoutConstraint.activate([
            stackView.heightAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget),
        ])
        return stackView
    }()

    lazy var disconnectButton: UIButton = {
        
        let button = UIButton(primaryAction: disconnectAction)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.titleLabel?.font = .preferredFont(forTextStyle: .title2)
        NSLayoutConstraint.activate([
            button.widthAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget),
            button.heightAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget),
        ])
        return button
    }()

    lazy var leftSpinControl = SpinControl<Int8>(frame: .zero)
    lazy var leftReverseToggle: UISwitch = {
        let toggle = UISwitch()
        toggle.isOn = false
        toggle.translatesAutoresizingMaskIntoConstraints = false
        return toggle
    }()

    lazy var rightSpinControl = SpinControl<Int8>(frame: .zero)
    lazy var rightReverseToggle: UISwitch = {
        let toggle = UISwitch()
        toggle.isOn = false
        toggle.translatesAutoresizingMaskIntoConstraints = false
        return toggle
    }()

    lazy var lrSwitchLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Left/Right:"
        label.font = .preferredFont(forTextStyle: .title3)
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()

    lazy var lrSwitchToggle: UISwitch = {
        let toggle = UISwitch()
        toggle.isOn = false
        toggle.translatesAutoresizingMaskIntoConstraints = false
        return toggle
    }()

    lazy var lrSwitchStack: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [lrSwitchLabel, lrSwitchToggle])
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.distribution = .fillEqually
        stackView.spacing = .defaultSpacing
        NSLayoutConstraint.activate([
            stackView.heightAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget),
        ])
        return stackView
    }()

    lazy var reverseSwitchesEnvelope: UIView = {
        let envelope = UIView(frame: .zero)
        envelope.translatesAutoresizingMaskIntoConstraints = false
        envelope.setContentCompressionResistancePriority(.required, for: .horizontal)
        envelope.addSubview(leftReverseToggle)
        envelope.addSubview(rightReverseToggle)
        NSLayoutConstraint.activate([
            leftReverseToggle.topAnchor.constraint(greaterThanOrEqualTo: envelope.topAnchor),
            leftReverseToggle.leadingAnchor.constraint(equalTo: envelope.leadingAnchor),
            envelope.bottomAnchor.constraint(greaterThanOrEqualTo: leftReverseToggle.bottomAnchor),
            leftReverseToggle.centerYAnchor.constraint(equalTo: envelope.centerYAnchor),
            rightReverseToggle.topAnchor.constraint(greaterThanOrEqualTo: envelope.topAnchor),
            rightReverseToggle.trailingAnchor.constraint(equalTo: envelope.trailingAnchor),
            envelope.bottomAnchor.constraint(greaterThanOrEqualTo: rightReverseToggle.bottomAnchor),
            rightReverseToggle.leadingAnchor.constraint(greaterThanOrEqualTo: leftReverseToggle.trailingAnchor, constant: .minTouchTarget),
            rightReverseToggle.centerYAnchor.constraint(equalTo: envelope.centerYAnchor),
            envelope.heightAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget)
        ])
        return envelope
    }()

    lazy var stopButton: UIButton = {
        var configuration = UIButton.Configuration.filled()
        configuration.title = ""
        configuration.image = stopImage
        configuration.titlePadding = 0
        configuration.imagePadding = 0
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
        configuration.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: .minTouchTarget)
        configuration.baseBackgroundColor = UIColor.clear
        configuration.baseForegroundColor = UIColor.systemRed

        let button = UIButton(configuration: configuration, primaryAction: allStop)
        button.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            button.widthAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget),
            button.heightAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget),
        ])

        return button
    }()

    lazy var statusLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = .preferredFont(forTextStyle: .body)
        #if DEBUG
        label.text = "Status"
        #endif
        return label
    }()

    lazy var speedStack: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [leftSpinControl, stopButton, rightSpinControl])
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.distribution = .fill
        stackView.alignment = .center
        stackView.spacing = 16
        return stackView
    }()

    lazy var controlsStack: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [scanStack, speedStack, reverseSwitchesEnvelope, lrSwitchStack, disconnectButton])
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.distribution = .fill
        stackView.spacing = 16
        return stackView
    }()

    var motorPortA: LinearMotorPort? {
        guard hubScanner.vehicles.count > 0 else { return nil }

        if !lrSwitchToggle.isOn {
            return hubScanner.vehicles[0].motorPort1
        } else {
            return hubScanner.vehicles[0].motorPort2
        }
    }

    var motorPortB: LinearMotorPort? {
        guard hubScanner.vehicles.count > 0 else { return nil }

        if !lrSwitchToggle.isOn {
            return hubScanner.vehicles[0].motorPort2
        } else {
            return hubScanner.vehicles[0].motorPort1
          }
    }

    var motorsPort: DualLinearMotorPort? {
        guard hubScanner.vehicles.count > 0 else { return nil }

        return hubScanner.vehicles[0].motorsPort
    }

    override func loadView() {

        super.loadView()

        view.addSubview(controlsStack)

        view.addSubview(statusLabel)

        NSLayoutConstraint.activate([
            startScanningButton.heightAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget),
            stopScanningButton.heightAnchor.constraint(greaterThanOrEqualToConstant: .minTouchTarget),
            controlsStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            controlsStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            controlsStack.leadingAnchor.constraint(greaterThanOrEqualTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            view.safeAreaLayoutGuide.trailingAnchor.constraint(greaterThanOrEqualTo: controlsStack.trailingAnchor, constant: 16),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: .defaultSpacing),
            view.trailingAnchor.constraint(equalTo: statusLabel.trailingAnchor, constant: .defaultSpacing),
            view.safeAreaLayoutGuide.bottomAnchor.constraint(equalTo: statusLabel.bottomAnchor),
            leftReverseToggle.centerXAnchor.constraint(equalTo: leftSpinControl.centerXAnchor),
            rightReverseToggle.centerXAnchor.constraint(equalTo: rightSpinControl.centerXAnchor),
            ])

        view.setNeedsLayout()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.

        leftSpinControl.$value
            .sink { [weak self] (value: Int8) in
                guard let self else { return }
                self.statusLabel.text = "Left spin:\(value) Right spin:\(self.rightSpinControl.value)"
                updateSpeedA(valueA: value)
            }
            .store(in: &cancellables)

        rightSpinControl.$value
            .sink { [weak self] (value: Int8) in
                guard let self else { return }
                self.statusLabel.text = "Right spin:\(self.leftSpinControl.value) Right spin:\(value)"
                updateSpeedB(valueB: value)
            }
            .store(in: &cancellables)
    }

    func updateSpeedA(valueA: Int8) {
        let reverse = leftReverseToggle.isOn ? -1 : 1
        guard
            let speedA = SmartSpeed.fromInt(value: valueA * (Int8(exactly: reverse) ?? 1))
        else { return }
        self.motorPortA?.startSpeed(speed: speedA, maxPower: 100, flags: [.useAcceleration, .useDeceleration])
    }

    func updateSpeedB(valueB: Int8) {
        let reverse = rightReverseToggle.isOn ? -1 : 1
        guard
            let speedB = SmartSpeed.fromInt(value: valueB * (Int8(exactly: reverse) ?? 1))
        else { return }
        self.motorPortB?.startSpeed(speed: speedB, maxPower: 100, flags: [.useAcceleration, .useDeceleration])
    }

    func updateBothSpeeds(valueA: Int8, valueB: Int8) {
        guard
            let speedA = SmartSpeed.fromInt(value: valueA),
            let speedB = SmartSpeed.fromInt(value: valueB)
        else { return }
        self.motorsPort?.startSpeedDual(speed1: speedA, speed2: speedB, maxPower: 100, flags: [.useAcceleration, .useDeceleration])
    }
}

@available(iOS 17, *)
#Preview {
    ViewController(nibName: nil, bundle: nil)
}
