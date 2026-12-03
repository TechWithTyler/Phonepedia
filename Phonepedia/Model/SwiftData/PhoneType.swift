//
//  PhoneType.swift
//  Phonepedia
//
//  Created by Tyler Sheft on 12/22/23.
//  Copyright © 2023-2026 SheftApps. All rights reserved.
//

// MARK: - Imports

import Foundation

extension Phone {

    enum PhoneType : String {
        
        // MARK: - Phone Types
        
        case cordless = "Cordless"
        
        case corded = "Corded"

        case cordedCordless = "Corded/Cordless"
        
        case cordlessWithTransmitOnlyBase = "Cordless With Transmit-Only Base"

        case wiFiHandset = "Wi-Fi Handset"

        case cellularHandset = "Cellular Handset"

        // MARK: - Phone Type Definitions
        
        struct DictionaryEntry: Identifiable {

            // The ID of the dictionary entry.
            let id: UUID = UUID()

            // The term of the dictionary entry.
            let term: String

            // The definition of the dictionary entry.
            let definition: String
            
            init(_ term: String, definition: String) {
                self.term = term
                self.definition = definition
            }
            
        }
        
    }

    enum CordlessBaseType : String {

        // MARK: - Cordless Phone Base Types

        case locatorBase = "Locator Base"

        case hiddenBase = "Hidden Base"

        case messagingBase = "Messaging Base"

        case speakerphoneBase = "Speakerphone Base"

        case dialingBase = "Dialing Base"

    }

    enum CordedPhoneStyle : String {

        // MARK: - Corded Phone Styles

        case desk = "Push-Button Desk"

        case rotaryDesk = "Rotary Desk"

        case slim = "Push-Button Slim/Wall"

        case rotarySlim = "Rotary Slim/Wall"

        case candlestick = "Candlestick"

        case woodenBox = "Wooden Box"

        case baseless = "Baseless"

        case novelty = "Novelty"


    }

}
