// CGFloat+constants.swift
//
// Created by Bob Wakefield on 11/21/25.
// for LegoHubScanner
//
// Using Swift 6.0
// Running on macOS 26.1
//

import Foundation

extension CGFloat {

#if os(visionOS)
    static let minTouchTarget: CGFloat = 60
#else
    static let minTouchTarget: CGFloat = 60
#endif

    static let defaultSpacing: CGFloat = 8
}
