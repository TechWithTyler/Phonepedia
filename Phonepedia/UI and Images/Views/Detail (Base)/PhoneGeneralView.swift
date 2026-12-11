//
//  PhoneGeneralView.swift
//  Phonepedia
//
//  Created by Tyler Sheft on 10/3/24.
//  Copyright © 2023-2026 SheftApps. All rights reserved.
//

// MARK: - Imports

import SwiftUI
import SheftAppsStylishUI
import SheftAppsInternals

struct PhoneGeneralView: View {

    // MARK: - Properties - Objects

    @EnvironmentObject var dialogManager: DialogManager

    @Bindable var phone: Phone

    // MARK: - Properties - Strings

    var cordedCordlessSectionName: String {
        if phone.isCordedCordless {
            return "Corded/Cordless Phone"
        } else if phone.isCordless {
            return "Cordless Phone"
        } else if phone.basePhoneType == 1 {
            return "Wi-Fi Handset"
        } else  if phone.basePhoneType == 2 {
            return "Cellular Handset"
        } else {
            return "Corded Phone"
        }
    }

    // MARK: - Properties - Integers

    var releaseYearRange: ClosedRange<Int> {
        if phone.isCordless {
            return oldestHandsetYear...currentYear
        } else if phone.basePhoneType == 1 {
            return oldestWiFiHandsetYear...currentYear
        } else if phone.basePhoneType == 2 {
            return oldestCellularHandsetYear...currentYear
        } else {
            return oldestPhoneYear...currentYear
        }
    }

    var phoneAcquisitionYearRange: ClosedRange<Int> {
        return phone.releaseYear...currentYear
    }

    var replacesPhoneAcquiredInYearRange: ClosedRange<Int> {
        return releaseYearRange.lowerBound...phone.acquisitionYear
    }

    var maxCordlessDevicesRange: ClosedRange<Int> {
        let includedHandsets = phone.numberOfIncludedCordlessHandsets == 0 ? 1 : phone.numberOfIncludedCordlessHandsets
        return phone.cordlessDeviceLinkingMethod == 4 ? includedHandsets...30 : 1...1
    }

    var maxCordlessDevicesOptions: [Int] {
        let registration =
        Array(1...30) +
        Array(stride(from: 100, through: 1000, by: 100)) +
        Array(stride(from: 2000, through: 16000, by: 1000))
        return phone.cordlessDeviceLinkingMethod == 4 ? registration : [1]
    }

    // MARK: - Properties - Booleans

    @AppStorage(UserDefaults.KeyNames.phoneDescriptionTextSize) var phoneDescriptionTextSize: Double = SATextViewIdealMinFontSize

    // MARK: - Body

    var body: some View {
        Section("Basic Info") {
            basicsGroup
        }
        if phone.basePhoneType == 0 {
            Section(cordedCordlessSectionName) {
                if phone.isCordless {
                    cordlessBasicsGroup
                    digitalCordlessGroup
                    cordlessLocatorRegistrationGroup
                } else {
                    cordedOnlyGroup
                }
                cordedCordlessGroup
            }
        }
    }

    @ViewBuilder
    var basicsGroup: some View {
        CountPicker("Release Year", selection: $phone.releaseYear, numberRange: releaseYearRange, usesGroupingSeparator: false, unknownTitle: "Unknown")
            .onChange(of: phone.releaseYear) { oldValue, newValue in
                phone.releaseYearChanged(oldValue: oldValue, newValue: newValue)
            }
        HStack {
            Spacer()
            Text(phone.age)
        }
        CountPicker("Acquisition/Purchase Year", selection: $phone.acquisitionYear, numberRange: phoneAcquisitionYearRange, usesGroupingSeparator: false, unknownTitle: phoneAcquisitionYearRange.count == 1 ? nil : "I Don't Remember")
        Button("Set to Release Year") {
            phone.setAcquisitionYearToReleaseYear()
        }
        if phone.acquiredInYearOfRelease {
            HStack {
                Image(systemName: "sparkle")
                Text("You got the \(String(phone.releaseYear)) \(phone.brand) \(phone.model) the year it was released!")
                    .font(.callout)
            }
        }
        FormTextField("Nickname", text: $phone.nickname)
        Picker("How I Got This Phone", selection: $phone.whereAcquired) {
            AcquisitionMethodPickerItems()
        }
        PhonePlaceInCollectionPicker(phone: phone)
        if phone.landlineConnectionType != 4 && phone.basePhoneType == 0 && !phone.isBusinessCordedCordlessSystem {
            Picker("Grade", selection: $phone.grade) {
                Text("1 - Residential/Small-Business").tag(0)
                Text("2 - Hotel").tag(2)
                Text("3 - Large-Business").tag(1)
            }
            InfoButton("About Phone Grades…") {
                dialogManager.showingAboutPhoneGrades = true
            }
        }
        Toggle("Needed One or More Non-Accessory Replacements", isOn: $phone.neededReplacements)
            .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
        InfoText("Sometimes, one or more parts of your phones may break or come broken and can't be fixed easily (e.g. broken base/handset speaker or display, corrupt memory on a base or handset that a factory reset can't fix, handsets unable to register/link to the base).\nYou can replace handsets easily just as you would purchase additional handsets, but you might end up with more parts than what you needed (e.g. you needed just a handset but also got a charger). To replace just a base or charger, you'll need to look on the used market or purchase an entire new phone set.\nIf you don't want to replace broken parts, you can try to send them to someone who can repair them, or if you know how to, repair it yourself.\nIn \(SABundleName), a \"non-accessory\" replacement refers to replacing a base, cordless device, or charger, not accessories like power cords, batteries/battery covers, and belt clips.")
        CountPicker("Replaces Phone Acquired In", selection: $phone.replacesPhoneAcquiredInYear, numberRange: replacesPhoneAcquiredInYearRange, usesGroupingSeparator: false, unknownTitle: "I Don't Remember", noneTitle: "None")
        VStack {
            Text("Write more about your phone (e.g., the story behind why you got it, when/where you got it, whether you had to replace broken parts) in the text area below.\nExample: \"\(phoneDescriptionSampleText)\"")
                .lineLimit(nil)
            Stepper("Font Size: \(Int(phoneDescriptionTextSize))pt", value: $phoneDescriptionTextSize, in: SATextViewIdealFontSizeRange)
            ContrastingTextEditor(text: $phone.phoneDescription)
                .frame(minHeight: 300)
                .padding()
                .font(.system(size: phoneDescriptionTextSize))
        }
        CountPicker("Number of Included Cordless Devices", selection: $phone.numberOfIncludedCordlessHandsets, oneTo: 30, singularSuffix: "Cordless Device", pluralSuffix: "Cordless Devices", noneTitle: phone.isOptionalCordless ? "None" : "Not Cordless")
            .disabled(phone.handsetNumberDigit != nil)
            .onChange(of: phone.numberOfIncludedCordlessHandsets) { oldValue, newValue in
                phone.numberOfIncludedCordlessHandsetsChanged(oldValue: oldValue, newValue: newValue)
            }
            .onChange(of: phone.isCordless) { oldValue, newValue in
                if !dialogManager.checkForCordlessDevices(phone: phone, newIsCordlessValue: newValue) {
                    phone.isCordlessChanged(oldValue: oldValue, newValue: newValue)
                }
            }
            .alert("Specify that this phone is corded-only, or specify that cordless devices are optional?", isPresented: $dialogManager.showingMakeCordedOnly) {
                Button("Corded-Only") {
                    phone.makeCordedOnly()
                    dialogManager.showingMakeCordedOnly = false
                }
                Button("Cordless Devices Optional") {
                    phone.makeCordlessDevicesOptional()
                    dialogManager.showingMakeCordedOnly = false
                }
                Button("Cordless Devices Included", role: .cancel) {
                    phone.makeCordlessDevicesIncluded()
                    dialogManager.showingMakeCordedOnly = false
                }
            } message: {
                Text("Specifying that this phone is corded-only will delete all cordless devices (\(phone.cordlessHandsetsIHave.count)) and chargers \(phone.chargersIHave.count)!")
            }
        InfoText("\"Cordless device\" refers to a cordless handset, cordless deskset, cordless headset, or cordless speakerphone.")
        if !phone.isCordless {
            Picker("Phone Type", selection: $phone.basePhoneType) {
                Text(Phone.PhoneType.corded.rawValue).tag(0)
                Text(Phone.PhoneType.wiFiHandset.rawValue).tag(1)
                Text(Phone.PhoneType.cellularHandset.rawValue).tag(2)
            }
            .onChange(of: phone.basePhoneType) { oldValue, newValue in
                phone.basePhoneTypeChanged(oldValue: oldValue, newValue: newValue)
            }
        }
        if phone.isCordless || phone.basePhoneType == 0 {
            if phone.numberOfIncludedCordlessHandsets == 0 {
                Toggle("Cordless Devices Optional", isOn: $phone.isOptionalCordless)
                    .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                    .onChange(of: phone.isOptionalCordless) { oldValue, newValue in
                        phone.isOptionalCordlessChanged(oldValue: oldValue, newValue: newValue)
                    }
                InfoText("Some corded/cordless business phones come only with a corded base. Some require an adaptor to make them cordless.")
            }
            Picker("Doubles As", selection: $phone.doublesAs) {
                Text("None").tag(0)
                Divider()
                if phone.isCordless && !phone.hasCordedReceiver {
                    Text("Smart Home Hub").tag(1)
                    Text("Modem/Router").tag(2)
                    Divider()
                }
                Text("Fax/Copier").tag(3)
                Text("Printer With Fax").tag(4)
            }
            InfoText("A cordless phone that doubles as a smart home hub works as a smart home hub first, cordless phone second, compared to a phone with smart home device capability which works as a phone first, smart home hub second, and lacks smartphone/tablet integration for smart home control.\nSome modem/router combos have built-in support for registering cordless handsets, combining the modem, router, and a transmit-only base into a single device.\nMany fax machines double as a phone. If a fax machine shares the same line as a phone, or it's a phone/fax, separate numbers can come in on a single line, with distinct ring patterns to distinguish a phone call from a fax call. Outgoing calls will always use the main number. Separate lines are necessary if the 2nd number must be used for outgoing faxes.")
        }
        Toggle("Allows Slowing Down Incoming Phone Call Audio", isOn: $phone.canSlowDownIncomingAudio)
            .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
        InfoText("Slowing down incoming audio during a call works by buffering the incoming audio as it's being received, then slowing down that buffered audio. Incoming audio might return to normal speed if the buffer can't keep up with the incoming audio stream.\nWith this feature enabled, incoming audio is about half a second old by the time it's played back due to the buffering and slowing down. The difference in timing can be heard if another phone is off-hook at the same time, or if you turn off the feature while audio is playing.")
        if phone.hasBaseAccessibleAnsweringSystem {
            Toggle("Has Voice-Guided Setup", isOn: $phone.voiceGuidedSetup)
                .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
            InfoText("Voice-guided setup gives the user spoken instructions to help them set up the phone, either when first plugging in the base or later by selecting a menu option/pressing a sequence of buttons.")
        }
        if phone.isCordlessOrPushButtonDesk {
            Picker("Wall Mounting", selection: $phone.wallMountability) {
                Text("Not Supported").tag(0)
                Divider()
                Text("Holes on Back").tag(1)
                Divider()
                Text("Optional Bracket").tag(2)
                Text("Built-In Bracket").tag(3)
                Text("Desk/Wall Bracket").tag(4)
                Divider()
                Text("Remove Stand").tag(5)
            }
            InfoText("• Holes on Back: The phone can be wall mounted without a bracket.\n• Optional Bracket: A bracket is required for wall mounting but not for desk use.\n• Built-In Bracket: The bracket is built-in and can be moved between desk and wall position.\n• Desk/Wall Bracket: The bracket is removable, but is required for both desk and wall use.\n• Remove Stand: A stand is used for desk use and needs to be removed for wall mounting.")
        }
        if phone.isMultilineOrBluetoothCellLinking {
            Picker("Switching Lines During Call", selection: $phone.switchingLinesDuringCallBehavior) {
                Text("Not Supported").tag(0)
                Divider()
                Text("Hold").tag(1)
                Text("Hang Up").tag(2)
            }
            InfoText("• Not Supported: Calls must be placed on hold first even if the phone has physical line buttons.\n• Hold: The current call is placed on hold when switching to another line.\n• Hang Up: The current call is hung up when switching to another line, so it must be placed on hold, if supported, if you don't want it to hang up.")
        }
    }

    @ViewBuilder
    var cordlessBasicsGroup: some View {
        Group {
            if !phone.isOptionalCordless {
                HandsetNumberDigitView(phone: phone)
            }
            Picker("Frequency", selection: $phone.frequency) {
                ForEach(Phone.CordlessFrequency.allCases) { frequency in
                    if frequency.rawValue < 0 {
                        Divider()
                    } else {
                        Text(frequency.name).tag(frequency)
                    }
                }
            }
            .onChange(of: phone.frequency) { oldValue, newValue in
                phone.frequencyChanged(oldValue: oldValue, newValue: newValue)
            }
            InfoButton("Frequencies/Communication Technologies Explanation…") {
                dialogManager.showingFrequenciesExplanation = true
            }
            if phone.frequency == 0 {
                WarningText("You may not be able to specify certain features/aspects of this phone without knowing its frequency! Try looking up the wireless frequency and communication technology (whether it's analog or digital) of the \(phone.brand) \(phone.model) and select the correct option above.")
            }
                Picker("Cordless Device Linking Method", selection: $phone.cordlessDeviceLinkingMethod) {
                    if phone.frequency == Phone.CordlessFrequency.analog1_7MHz.rawValue || phone.frequency == Phone.CordlessFrequency.analog1_7MHzOver46MHz.rawValue {
                        Text("Not Required (Insecure)").tag(0)
                    }
                        Text("Factory-Linked (Fixed)").tag(1)
                    if !phone.isDECTCordless {
                        if phone.maxCordlessHandsets == Int.max {
                            Text("Security Code (Switches)").tag(2)
                        }
                        Text("Security Code (Place Handset On Base)").tag(3)
                    }
                    Text("Registration").tag(4)
                }
                if phone.cordlessDeviceLinkingMethod == 3 && phone.maxCordlessHandsets == 1 {
                    InfoText("Placing a handset on the base changes the digital security code and \"invalidates\" the previous handset.")
                }
            if phone.cordlessDeviceLinkingMethod == 1 {
                WarningText("If either the handset or base/add-on cordless adaptor breaks, you'll need to replace both the handset and base/cordless adaptor.")
            }
            if phone.cordlessDeviceLinkingMethod > 2 {
                MaxCordlessDevicesOptionsView(phone: phone)
                    .onChange(of: phone.maxCordlessHandsets) { oldValue, newValue in
                        phone.maxCordlessHandsetsChanged(oldValue: oldValue, newValue: newValue)
                    }
                InfoText("If the phone uses the \"security codes must match\" method and the base doesn't know or care how many cordless handsets are being used with it, set this to \"Unlimited\". Press the button below to learn more about the differences between registration and \"security codes must match\".\nLarger DECT business cordless phone systems are made up of multiple bases, called multi-cell bases. Unlike a regular cordless phone handset being able to register to multiple bases, these bases all work together and expands the maximum number of cordless devices that can be registered to the system. Each base is called a cell.")
            }
            InfoButton("Registration/Security Code Explanation…") {
                dialogManager.showingRegistrationExplanation = true
            }
            if phone.frequency == Phone.CordlessFrequency.analog1_7MHz.rawValue || phone.frequency == Phone.CordlessFrequency.analog1_7MHzOver46MHz.rawValue {
                Toggle("Base-to-Handset Uses Power Line", isOn: $phone.baseTransmitThroughPowerLine)
                    .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                InfoText("Some early cordless phones used the building's electrical wiring as the base's transmit antenna, with the actual antenna only used for receive. This design might cause issues on modern electrical systems.")
            }
            Picker("Antenna(s)", selection: $phone.antennas) {
                Text("Hidden").tag(0)
                Divider()
                Text("Telescopic").tag(1)
                Text("Standard (Left)").tag(2)
                Text("Standard (Right)").tag(3)
                Text("One On Each Side").tag(4)
            }
            AntennaInfoView()
            if !phone.isCordedCordless {
                Toggle("Base Is Transmit-Only", isOn: $phone.hasTransmitOnlyBase)
                    .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                    .onChange(of: phone.hasTransmitOnlyBase) { oldValue, newValue in
                        phone.transmitOnlyBaseChanged(oldValue: oldValue, newValue: newValue)
                    }
                if !phone.hasBaseKeypad && !phone.hasTransmitOnlyBase {
                    Toggle("Has Charger-Style Base", isOn: $phone.hasChargerSizeBase)
                        .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                    InfoText("Some cordless phone bases look similar to/have a similar size to chargers. In some cases, such as when the base has no answering system controls, they can be easily mistaken for chargers, although a base is always slightly bigger than a charger.\nThese kinds of bases are ideal for those who want a small-footprint base. The differentiating factor between a charger-style base vs a standard base is that the handset charging area is in the same horizontal position as that of the charger (usually the center).\nTip: The main base has at least a phone jack or handset locator button. Chargers just plug into power.")
                }
            }
            if phone.baseChargesHandset {
                Toggle("Has Charge Light", isOn: $phone.hasChargeLight)
                    .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                if phone.hasChargeLight {
                    ColorPicker("Charge Light Color (Charging)", selection: phone.chargeLightColorChargingBinding)
                    ClearSupportedColorPicker("Charge Light Color (Charged)", selection: phone.chargeLightColorChargedBinding) {
                        Text("Off When Charged")
                    }
                    Button("Use Charging Color") {
                        phone.setChargeLightChargedColorToCharging()
                    }
                }
                Picker("Base Charging Direction", selection: $phone.baseChargingDirection) {
                    ChargingDirectionPickerItems()
                }
                InfoText("Variations in charging area designs are one of the many ways cordless phones look different from one another.\n\"Lean Back\" means the handset leans back in the charging area but isn't fully flat (\"Lay Down\").\nA reversible handset can charge with the keypad facing either up or down. While there's no benefit to this design if the handset doesn't have a display, the phone may still have this design if the base or handset casing is shared with a model that has a handset display, or if the model with a handset display uses a base that's physically and electronically identical (they might still be different model numbers) as the model without.\n\"Corded Phone-Inspired\" means the handset charges face-down and can be placed in either direction (i.e. with the earpiece at the top or bottom for a slim corded-inspired cordless phone or at the left or right for a rotary-inspired cordless phone). The base either has a single set of charging contacts in the center of the charging area/face of the handset, or a set at the top and bottom of the charging area/face of the handset.")
                if phone.baseChargingDirection == 6 {
                    InfoText("This charging area design is often seen on phones where the base sits flush with the wall when wall-mounted. When wall-mounted, the face-down lay down position is the only way the handset can charge securely.")
                }
                if phone.wallMountability > 0 && phone.hasLayDownCharging {
                    Picker("Lay-Down Hook Type", selection: $phone.cordlessHandsetLayDownHookType) {
                        Text("None").tag(0)
                        Divider()
                        Text("Fixed").tag(1)
                        Text("Flip/Rotate (Face/Back)").tag(2)
                        Text("Flip (Top)").tag(3)
                    }
                    InfoText("• None: The handset doesn't need an extra hook to stay in place while the base is wall-mounted (e.g. if the base isn't flush with the wall).\n• Fixed: The base has a hook that slots into a hole on the handset.\n• Flip/Rotate (Face/Back): The base has a hook that can be flipped or rotated so it sticks out when you want to mount the base on the wall, or so it doesn't stick out when you don't want to mount it on the wall.\n• Flip (Top): The hook is located at the top of the charging area and needs to be flipped down to hold the handset in place while the base is wall-mounted, and flipped back up to take the handset off the base.")
                }
                if phone.baseChargeContactType > 8 {
                    Picker("Base Charge Contact Placement", selection: $phone.baseChargeContactPlacement) {
                        ChargeContactPlacementPickerItems()
                    }
                }
                Picker("Base Charge Contact Type", selection: $phone.baseChargeContactType) {
                    ChargeContactTypePickerItems()
                }
                ChargingContactInfoView()
                Toggle("Base Has Separate Data Contact", isOn: $phone.baseHasSeparateDataContact)
                    .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                InfoText("""
Most modern cordless phones pass data through the 2 charging contacts for various features including the following. However, many older cordless phones, especially 46-49MHz and 900MHz models, used a separate, 3rd contact for these features.
• Detecting the handset being placed on the base for registration (place-on-base auto-register).
• Detecting the handset being lifted off the base to switch from the base speakerphone to the handset (pick up to switch).
In most cases, if the base has a charge light/display message, the completion of the charge circuit turns it on. On many older single-handset cordless phones, this also disables the handset locator button as there's no need to locate a handset you know is right there. Sometimes these are handled by the separate data contact if the phone has one.
""")
            }
            if phone.baseChargesHandset {
                Picker("Handset Locator Button Location", selection: $phone.locatorButtonLocation) {
                    Text(phone.cordlessBaseMenuType > 0 && phone.handsetLocatorUsesIntercom ? "Standard/In Menu" : "Standard").tag(0)
                    Text("Behind Handset").tag(1)
                    Text("Side of Base").tag(2)
                    Text("Bottom of Base").tag(3)
                }
                InfoText("• Standard/In Menu: The handset locator button is with the rest of the base controls, if any. If the base has a menu, it may instead be located there.\n• Behind Handset: The handset locator button is in the handset charging area. You need to remove the handset to access it.\n• Side/Bottom of Base: The handset locator button is on the side of the base.\n• Bottom of Base: The handset locator button is on the bottom of the base. You'll need to flip the base over to access it.")
            }
        }
    }

    @ViewBuilder
    var digitalCordlessGroup: some View {
        if phone.isDigitalCordless {
            if phone.cordlessDeviceLinkingMethod == 4 {
                Toggle("Supports Range Extenders", isOn: $phone.supportsRangeExtenders)
                    .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                InfoText("A range extender, also known as a repeater, extends the range (or \"repeats the signal\") of the base it's registered to. Devices communicating with the base choose the base or a range extender based on which has the strongest signal, just like devices connected to a mesh Wi-Fi network.\nIf you register 2 or more range extenders, they can be \"daisy-chained\" (one can communicate with the base via another) to create a larger useable coverage area.\nWhen a cordless device moves between the base or range extender(s), your call may briefly cut out.\nIf a handset is communicating with a range extender and that range extender loses power or its link to the base, the handset will also lose its link to the base for a few seconds, which will cause the handset to either connect to the base or another range extender, or drop the call entirely.")
            }
            Toggle("Briefly Holds Ongoing Call When Out Of Range", isOn: $phone.holdForOutOfRange)
                .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
            InfoText("Typically, with digital cordless phones, when a handset moves out of range from the base during a call, the call is dropped. With some cordless phones, the base can put the call on hold for a short time once it detects that the handset has gone out of range, to allow the call to continue if the handset moves back in range quickly enough. On analog cordless phones, the base can't know that the handset went out of range, so the phone will remain off-hook until the base is unplugged and plugged back in, or the handset goes back in range without having been hung up first (or for some single-handset models, placing a handset on the base).")
            Picker("ECO Mode", selection: $phone.ecoMode) {
                Text("Not Supported").tag(0)
                Divider()
                Text("Reduced Power Only").tag(1)
                Text("Reduced Power or No Transmit").tag(2)
            }
            InfoText("ECO mode allows transmission power to be reduced to save energy, either for cordless devices that are close to or placed on the base, or for the entire system by manual activation.\nSome phones can stop all transmission when in standby mode. \"No transmit\" mode works in one of the following ways:\n• The handset distinguishes between \"base not transmitting\" and \"out of range\" by occasionally sending a signal to the base to wake it up, and whenever it needs to link to the base. A wake-up signal might also be sent when the handset is picked up from charge or when any button is pressed. If the handset fails to receive an acknowledgment from the base, the handset is considered out of range. Since the handset needs to check for the base more frequently in \"no transmit\" mode, the phone will still occasionally transmit in standby mode and the handset battery life may be reduced.\n• The base stops transmitting and also tells all compatible handsets to stop transmitting. Whenever the base and handsets need to communicate, transmission starts again and the system wakes up. The handset won't be able to detect when it goes out of range until it tries to link to the base, which wakes up its transmitter.\nOn some phones, \"no-transmit\" mode only activates when there's only 1 registered handset and it's on the base.")
        }
    }

    @ViewBuilder
    var cordlessLocatorRegistrationGroup: some View {
        if phone.locatorButtons == 0 || phone.cordlessDeviceLinkingMethod < 3 {
            Toggle("Handset Locator Uses Intercom", isOn: $phone.handsetLocatorUsesIntercom)
                .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
            InfoText("Some phones use intercom as the means of locating handsets, even if the base doesn't have intercom. This means that the handset locator and intercom from the base are the same feature, and therefore, the handset may indicate \"call from base\" instead of \"paging\".")
        }
        if phone.cordlessDeviceLinkingMethod == 4 {
            if phone.hasBaseIntercom && phone.maxCordlessHandsets <= 12 {
                Picker("Handset Locator Button(s)", selection: $phone.locatorButtons) {
                    Text(phone.hasBaseKeypad && phone.handsetLocatorUsesIntercom ? "One for All HS/Keypad Entry" : "One For All Handsets").tag(0)
                    Text("One for Each Handset").tag(1)
                    Text("Each HS + All").tag(2)
                    Text("Select + Call Buttons").tag(3)
                }
                .onChange(of: phone.locatorButtons) { oldValue, newValue in
                    phone.locatorButtonsChanged(oldValue: oldValue, newValue: newValue)
                }
                InfoText("Handset locator allows you to locate (page) the handset(s) so you can find them. The term \"page\" comes from the fact that this makes the handset beep or ring, just like how pagers beep when they're called.\n• One for All: A single locator button pages, or makes an intercom call to, all handsets. If the base has a keypad, you can call all handsets or a specific one.\n• One for Each: The base has one locator button for each handset slot. For example, a phone that only expands up to 3 handsets would have 3 handset locator buttons, one for each of the 3 handsets.\nEach HS + All: The base has one locator button for each handset slot, as well as a button to page all handsets.\nSelect + Call Buttons: Press the select button to select the desired handset, then press the call button to call it. This is often seen on phones where the base's physical design is shared between a 2-handset model and a 3-or-more-handset model.")
            }
            if !phone.isCordedCordless && !phone.hasTransmitOnlyBase && phone.deregistration > 0 && phone.locatorButtons == 0 {
                Toggle("Place-On-Base Auto-Register", isOn: $phone.placeOnBaseAutoRegister)
                    .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                InfoText("The base can detect an unregistered handset being placed on it, which will put it into registration mode. Aside from putting the base into registration mode, data isn't exchanged through the contacts like it is on phones using the \"place handset on base to set digital security code\" method. Manually putting the base in registration mode is still available for re-registering handsets or for registering handsets which don't fit on the base.")
                if phone.placeOnBaseAutoRegister && phone.noFittingHandsets {
                    WarningText("This feature can't be used since you don't have any handsets which fit on the base!")
                }
            }
            Picker("Deregistration", selection: $phone.deregistration) {
                if phone.locatorButtons > 0 {
                    Text("Not Supported").tag(0)
                    Divider()
                }
                Text("From This Handset").tag(1)
                Text("One From Any Handset/Base").tag(2)
                Text("Multiple From Any Handset/Base").tag(3)
                Text("All From Base").tag(4)
            }
            .onChange(of: phone.deregistration) { oldValue, newValue in
                phone.deregistrationChanged(oldValue: oldValue, newValue: newValue)
            }
            InfoText("Deregistration allows the base and handset to delete their registration information, allowing you to make room for new handsets and/or to use a handset on a different base.\n• Not Supported: Handsets can't be deregistered. Depending on the phone, you may be able to register a handset over an unwanted slot, then back to the desired slot, to \"deregister\" the unwanted one.\n• From This Handset: Deregistration can only be done from the handset you want to deregister. The base may have the ability to \"forget\" a handset if it's not available.\n• One From Any Handset/Base: Deregistration can be done from any handset or the base, by selecting the desired one from a list of all registered handsets or by pressing the handset number.\n• Multiple From Any Handset/Base: Deregistration can be done from any handset or the base, and multiple handsets can be deregistered at once. If using a handset and you choose to deregister that one, it will be deregistered after the other handset(s) if any others were selected.\n• All From Base: You can deregister all handsets at once using the base. On most phones with this deregistration method, handsets are removed from the base memory, and handsets will see that they've been deregistered the next time they try to come in range of the base.")
            Picker("Cordless Device/Base Renaming", selection: $phone.handsetRenaming) {
                Text("Not Supported").tag(0)
                Text("Cordless Devices Only").tag(1)
                if phone.baseDisplayType > 2 {
                    Text("Base and Cordless Devices").tag(2)
                }
            }
            InfoText("Renaming a cordless device/base makes it easier to find the desired one in a list (e.g., when making intercom calls) and/or so you know where to put it. For example, if you have a handset in your kitchen, living room, and master bedroom, you might give each handset the names \"Kitchen\", \"Living RM\", and \"Bedroom\", respectively.\nIf the handset name shows in handset lists, the name is stored in the base, and the handset either links to the base when showing handset lists or syncs the list from the base.")
            Toggle("Allows Cordless Device Number Reassignment", isOn: $phone.allowsHandsetNumberReassignment)
            InfoText("Some phones allow changing the numbers of registered cordless devices without having to deregister/reregister them. The cordless device name and any settings for the cordless device stored in its slot in the base stay with that cordless device when the number changes.")
        }
    }

    @ViewBuilder
    var cordedOnlyGroup: some View {
        Picker("Style", selection: $phone.cordedPhoneType) {
            Section(header: Text("Desk")) {
                Text(Phone.CordedPhoneStyle.desk.rawValue).tag(0)
                Text(Phone.CordedPhoneStyle.rotaryDesk.rawValue).tag(1)
            }
            Section(header: Text("Slim/Wall")) {
                Text(Phone.CordedPhoneStyle.slim.rawValue).tag(2)
                Text(Phone.CordedPhoneStyle.rotarySlim.rawValue).tag(3)
            }
            Section(header: Text("Vintage/Replicas")) {
                Text(Phone.CordedPhoneStyle.candlestick.rawValue).tag(6)
                Text(Phone.CordedPhoneStyle.woodenBox.rawValue).tag(7)
            }
            Section(header: Text("Other")) {
                Text(Phone.CordedPhoneStyle.baseless.rawValue).tag(4)
                Text(Phone.CordedPhoneStyle.novelty.rawValue).tag(5)
            }
        }
        .onChange(of: phone.cordedPhoneType) { oldValue, newValue in
            phone.cordedPhoneTypeChanged(oldValue: oldValue, newValue: newValue)
        }
        InfoText("Most push-button phones send tones made up of a low and high frequency, called Dual-Tone Multi-Frequency (DTMF) tones, when numbers are dialed. Most phone services today only support tone dialing, so a pulse-to-tone converter is required if you want to use a rotary phone or pulse-only push-button phone on your line. A pulse-to-tone converter detects the number of pulses and then sends out the corresponding DTMF tone through the line.\nRotary phones use a dial with numbers on it. You place your finger on the desired number and turn it until it stops, hence the phrase \"dialing a number\". When you release the dial, springs and gears return it to its resting position, causing the phone to go on and off-hook very quickly a certain number of times, corresponding to the number you put your finger on. This quick \"on and off-hook\" is called a pulse. Push-button phones can also send pulses instead of tones. For line-powered push-button phones with button lighting, the light will flash with each pulse.\nOn most corded phones, you can quickly press the switch hook to simulate a pulse dial. This is called \"switch hook dialing\".")
        if phone.isCordedWallPhone {
            Toggle("Is Payphone", isOn: $phone.isPayphone)
                .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
            InfoText("A payphone is a phone where the caller needs to insert coins for the call to be completed. In the beginning, coins were handled mechanically by the operator. Later payphones would play tones through the line when inserting coins, which tells the provider what kind of coin was inserted. This method wasn't foolproof--you could play the tones through the microphone to trick the provider into thinking you inserted a coin. Today's payphones perform coin detection locally, with prompts like \"Please deposit 5 cents for the next 3 minutes\" stored in the phone itself rather than being played by the provider. Tone detection told the payphone whether to keep or return the coins.\nIf you connect an older payphone to a regular line, the phone works as a regular phone. However, modern payphones which handle coins locally will still work like a payphone.")
        }
        if (phone.cordedRingerType == 1 || phone.totalBaseRingtones > 1) && phone.cordedPhoneType == 2 {
            Picker("Ringer/Electronics Location", selection: $phone.cordedRingerLocation) {
                Text("Base").tag(0)
                Text("Receiver").tag(1)
            }
            InfoText("Slim/wall phones with the ringer/electronics in the receiver use the base only for hanging up the phone and plugging in cords.")
        }
        if phone.cordedPhoneType == 0 {
            Toggle("Has Dual Receivers", isOn: $phone.hasDualReceivers)
                .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
            InfoText("A corded phone with dual receivers allows 2 people to use the phone at the same time without having to connect 2 separate phones to the same line. These kinds of phones are often used by those requiring a language interpreter.")
        }
        if phone.isSlimCordedWithBaseCircuitry {
            Picker("\(phone.cordedPhoneType == 2 ? "Keypad" : "Rotary Dial") Location", selection: $phone.dialLocation) {
                Text("Base").tag(0)
                Text("Receiver").tag(1)
            }
        }
        Picker("Corded Receiver Volume Adjustment", selection: $phone.cordedReceiverVolumeAdjustmentType) {
            Text("None").tag(0)
            Divider()
            Text("Volume Switch/Dial").tag(1)
            Text("Volume Button(s)").tag(2)
        }
        if phone.cordedReceiverVolumeAdjustmentType == 0 {
            WarningText("If the corded receiver volume isn't adjustable and you find it too loud, you'll need to adjust your line's incoming volume. If you can't adjust it or you don't want to reduce it for the entire line, adding a series of resistors between the phone and jack is recommended (consult a professional to build this for you if necessary). If the corded receiver's cord is removable, you can replace it with one that has a volume control.")
        }
        if phone.cordedPhoneType != 4 {
            Toggle("Has Hard-Wired Corded Receiver", isOn: $phone.hasHardWiredCordedReceiver)
                .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
            InfoText("Some old phones have hard-wired corded receivers, which means you'll need to have the phone repaired if the cord breaks.")
        }
    }

    @ViewBuilder
    var cordedCordlessGroup: some View {
        if phone.grade == 0 && phone.isCordlessOrPushButtonDesk && phone.landlineConnectionType == 0 {
            Toggle("Supports PBX-Style Features Without PBX", isOn: $phone.supportsPBXFeatures)
                .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
            InfoText("Some small-business analog phones can communicate with other compatible phones on the same line without a PBX. Each phone sends and receives audio signals on specific frequency bands over the analog line (think analog wireless but wired), allowing them to detect calls or intercom requests from each other. This provides PBX-like features such as intercom, even without a PBX. The audio frequencies used for this communication are above the audible range. Extension numbers are set manually on each phone.\nThe more distance between phones, the weaker the signal can get, which can prevent these features from working.\nThis isn't necessary for multi-handset cordless phones unless more handsets are needed than a single base can support, as most multi-handset systems already have these features. In both cases, going off-hook picks up an outside line, not an internal line.")

        }
        if (phone.isPushButtonCorded && phone.cordedPhoneType != 4) || phone.isCordedCordless {
            Picker("Earpiece Type", selection: $phone.cordedReceiverEarpieceType) {
                Text("Standard").tag(0)
                Text("Bone Conduction").tag(1)
            }
            BoneConductionEarpieceInfoView()
            Picker("Switch Hook", selection: $phone.switchHookType) {
                SwitchHookTypePickerItems(slim: phone.isSlimCordedWithBaseCircuitry)
            }
            SwitchHookInfoView()
            if phone.wallMountability > 0 {
                Picker("Corded Receiver Hook Type", selection: $phone.cordedReceiverHookType) {
                    CordedReceiverHookTypePickerItems()
                }
                CordedReceiverHookInfoView()
            }
        }
    }

}

// MARK: - Preview

#Preview {
    Form {
        PhoneGeneralView(phone: Phone(brand: "Panasonic", model: "KX-TGE263"))
            .environmentObject(DialogManager())
            .environmentObject(PhonePhotoManager())
    }
    .formStyle(.grouped)
}
