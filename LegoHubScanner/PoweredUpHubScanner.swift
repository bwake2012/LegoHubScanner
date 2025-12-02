// PoweredUpHubScanner.swift
//
// Created by Bob Wakefield on 11/22/25.
// for LegoHubScanner
//
// Using Swift 6.0
// Running on macOS 26.1
//
// 
//

import SmartBotKitLWP

import CoreBluetooth

import Combine

typealias SmartBotHubManager = SmartBotKitLWP.HubManager
typealias SmartBotHub = SmartBotKitLWP.Hub
typealias SmartBotPort = SmartBotKitLWP.Port

typealias SmartBotPeer = CoreBluetooth.CBPeer

typealias SmartBotVehicle = SmartBotKitLWP.TransformationVehicle
typealias SmartBotVehicleSensors = SmartBotKitLWP.TransformationVehicleSensors

class PoweredUpHubScanner: ObservableObject {

    var hubs: [SmartBotHub] = []

    var vehicles: [SmartBotVehicle] = []

    lazy var hubManager: SmartBotHubManager =  {
        let hubManager = SmartBotHubManager()

        hubManager.delegate = self

        return hubManager
    }()

    func startScanning() {
        hubManager.startScanning()
    }

    func stopScanning() {
        hubManager.stopScanning()
    }

    func disconnect() {
        hubs.forEach { hub in hub.disconnect() }
    }
}

extension PoweredUpHubScanner: HubManagerDelegate {

    func hubInitialized(manager: SmartBotHubManager, hub: SmartBotHub) {

        print("Hub initialized")
        hubs.append(hub)
        let vehicle = SmartBotVehicle(hub: hub, queue: .main)
        vehicles.append(vehicle)
    }

    func hubError(manager: HubManager, hub: Hub, error: Error) {

        print("Hub error: \(error.localizedDescription)")
    }

    func hubDisconnected(manager: HubManager, hub: Hub) {

        print("Hub disconnected.")
        hub.delegate = nil

        vehicles.removeAll { $0.hub === hub }
        hubs.removeAll { $0 === hub }
    }
}
