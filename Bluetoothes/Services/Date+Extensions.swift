//
//  Date+Extensions.swift
//  Bluetoothes
//
//  Created by Buzurg Rakhimzoda on 14.04.2026.
//

import Foundation

extension Data {
    var hexString: String {
        map { String(format: "%02x", $0) }.joined()
    }
}
