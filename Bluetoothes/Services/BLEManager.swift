//
//  BLEManager.swift
//  Bluetoothes
//
//  Created by Buzurg Rakhimzoda on 14.04.2026.
//

import UIKit
import CoreBluetooth
import Combine

protocol BLEManagerProtocol {
    func refreshPeripherals()
    func connectTo(peripheral: CBPeripheral)
    var peripherals: AnyPublisher<[CBPeripheral], Never> { get }
}

final class BLEManager: NSObject, BLEManagerProtocol {
    private var centralManager: CBCentralManager!
    @Published private var discoveredPeripherals: [CBPeripheral] = []
    var peripherals: AnyPublisher<[CBPeripheral], Never> { $discoveredPeripherals.eraseToAnyPublisher() }
    var currentConnectedPeripheral: CBPeripheral?
    
    override init() {
        super.init()
        self.centralManager = CBCentralManager(delegate: self, queue: .main)
    }
    
    func refreshPeripherals() {
        guard centralManager.state == .poweredOn else { return }
        discoveredPeripherals.removeAll()
        centralManager.scanForPeripherals(withServices: nil, options: nil)

        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            self?.centralManager.stopScan()
        }
    }
    
    func connectTo(peripheral: CBPeripheral) {
        centralManager.connect(peripheral)
    }
}

extension BLEManager: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {
            refreshPeripherals()
        }
    }
    
    func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String : Any], rssi RSSI: NSNumber
    ) {
        if !discoveredPeripherals.contains(where: { $0.identifier == peripheral.identifier }) {
            discoveredPeripherals.append(peripheral)
        }
    }
    
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        currentConnectedPeripheral = peripheral
        peripheral.delegate = self
        peripheral.discoverServices(nil)
    }
}

extension BLEManager: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        if let error {
            print("Failed to discover services:", error)
            return
        }

        guard let services = peripheral.services else {
            print("No services found")
            return
        }

        print("Services:", services)

        for service in services {
            peripheral.discoverCharacteristics(nil, for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        if let error {
            print("Failed to discover characteristics for service \(service.uuid):", error)
            return
        }

        guard let characteristics = service.characteristics else {
            print("No characteristics found for service \(service.uuid)")
            return
        }

        print("Characteristics for service \(service.uuid):", characteristics)
        

        for characteristic in characteristics {
            if characteristic.properties.contains(.read) {
                peripheral.readValue(for: characteristic)
            }
            peripheral.discoverDescriptors(for: characteristic)
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        if let error {
            print("Failed to read value for characteristic \(characteristic.uuid):", error)
            return
        }

        guard let value = characteristic.value else {
            print("No value for characteristic \(characteristic.uuid)")
            return
        }

        print("Value for characteristic \(characteristic.uuid):", value as NSData)
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverDescriptorsFor characteristic: CBCharacteristic, error: Error?) {
        if let error {
            print("Failed to discover descriptors for characteristic \(characteristic.uuid):", error)
            return
        }

        guard let descriptors = characteristic.descriptors else {
            print("No descriptors found for characteristic \(characteristic.uuid)")
            return
        }

        print("Descriptors for characteristic \(characteristic.uuid):", descriptors)
    }
}
