//
//  HandsetDisplayBacklightButtonsView.swift
//  Phonepedia
//
//  Created by Tyler Sheft on 10/3/24.
//  Copyright © 2023-2026 SheftApps. All rights reserved.
//

// MARK: - Imports

import SwiftUI
import SheftAppsStylishUI

struct HandsetDisplayBacklightButtonsView: View {
    
    // MARK: - Properties - Objects
    
    @Bindable var handset: CordlessHandset
    
    @EnvironmentObject var dialogManager: DialogManager
    
    // MARK: - Body
    
    var body: some View {
        if let phone = handset.phone {
            Section("Buttons") {
                if handset.cordlessDeviceType < 2 {
                    Picker("Button Behavior While Charging", selection: $handset.buttonPressOnChargeBehavior) {
                        Text("Locked").tag(0)
                        Text("Prompt to Pick Up").tag(1)
                        Text("Normal").tag(2)
                    }
                    InfoText("• Locked: Button presses are ignored while the handset is on charge.\n• Prompt to Pick Up: Pressing any button while the handset is on charge prompts you to pick it up.\n• Normal: You can use the handset as normal while it's on charge. This is useful if you're trying to configure it but the battery is too low to use off charge.")
                    Toggle("Has Keypad Lock", isOn: $handset.hasKeypadLock)
                        .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                    KeypadLockInfoView()
                }
                if handset.handsetStyle < 2 {
                    if handset.displayType == 0 {
                        Toggle("7 Has Q and 9 Has Z", isOn: $handset.hasQZ)
                            .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                    }
                    PhoneNumberLetterInfoView()
                    if handset.cordlessDeviceType == 0 {
                        Picker("Talk/Off Button Type", selection: $handset.talkOffButtonType) {
                            Text("Single Talk/Off Button/Switch").tag(0)
                            Text("Talk and Off").tag(1)
                            Text("Talk/Flash and Off").tag(2)
                            if handset.hasSpeakerphone {
                                Text("Talk/Speaker and Off").tag(3)
                            }
                            if phone.isMultiline {
                                Text("Line Buttons + Off").tag(4)
                            }
                        }
                        InfoText("On some handsets, the talk button has a secondary function during a call, either switching between the earpiece and speakerphone or acting as the flash button.\nOn Bluetooth cell phone linking-capable models, if the cell button is a physical button and not a soft key, the talk button is often labeled \"Home\".\nOn multi-landline phones, the handset usually has multiple line buttons instead of a talk button.")
                    }
                    if handset.hasTalkButton {
                        Picker("Talk/Off Button Coloring", selection: $handset.talkOffColorLayer) {
                            Text("None").tag(0)
                            Divider()
                            Text("Foreground").tag(1)
                            Text("Background").tag(2)
                            Divider()
                            if handset.keyBacklightAmount > 1 {
                                Text("Backlight Provides Color (Foreground)").tag(3)
                                Text("Backlight Provides Color (Background)").tag(4)
                            }
                        }
                        InfoText("• Foreground: The text/icon is colored.\n• Background: The button is filled with the color.\n• Backlight Provides Color: The button backlight provides the talk/off button coloring instead of the buttons themselves being colored (no color when the backlight is off).\nOn most handsets where the talk/off buttons themselves are colored, their backlight color is the same as the other buttons.")
                        PhoneButtonLegendItem(button: handset.hasPhysicalCellButton ? .home : .talk, colorLayer: handset.talkOffColorLayer)
                        PhoneButtonLegendItem(button: .off, colorLayer: handset.talkOffColorLayer)
                    }
                }
                
                if handset.softKeys > 0 && handset.talkOffButtonType != 4 && (phone.isMultiline || phone.baseBluetoothCellPhonesSupported > 0) {
                    Picker("Line Buttons", selection: $handset.lineButtons) {
                        Text("Physical").tag(0)
                        Text("Soft Keys").tag(1)
                    }
                    InfoText("A handset with soft keys for the line buttons can easily adapt to bases with different numbers of lines. For example, the same handset can be supplied and used with both the cell phone linking and non-cell phone linking models of a series.\nHandsets with physical line buttons may be programmed to expect all of its lines to be supported, potentially causing compatibility issues on bases without those lines.")
                }
                if handset.hasPhysicalCellButton {
                    PhoneButtonLegendItem(button: .cell, colorLayer: 1)
                }
                Picker("Button Type", selection: $handset.buttonType) {
                    ButtonTypePickerItems()
                }
                ButtonTypeInfoView()
                Toggle(isOn: $handset.hasTalkingKeypad) {
                    Text("Talking Keypad")
                }
                .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                Picker("Button Lighting", selection: $handset.keyBacklightAmount) {
                    Text("None").tag(0)
                    Divider()
                    Text("Numbers Only").tag(1)
                    Text("Numbers + Some Function Buttons").tag(2)
                    Text("Numbers + All Function Buttons").tag(3)
                    if handset.navigatorKeyType > 0 {
                        Text("Numbers + Navigation Button").tag(4)
                        Text("All Buttons").tag(5)
                    }
                    Divider()
                    Text("Front Light").tag(6)
                }
                if handset.keyBacklightAmount > 0 {
                    ColorPicker("Button Lighting Color", selection: handset.keyBacklightColorBinding)
                    if handset.keyBacklightAmount < 6 {
                        if handset.hasMonochromeDisplay {
                            Button("Set to Display Backlight Color") {
                                handset.setKeyBacklightColorToDisplayBacklight()
                            }
                        }
                        Picker("Button Backlight Layer", selection: $handset.keyBacklightLayer) {
                            Text("Background").tag(0)
                            Text("Foreground").tag(1)
                        }
                        VStack {
                            Text("Button Backlight Example")
                            Image(systemName: "5.square.fill")
                                .foregroundStyle(
                                    handset.keyBacklightLayer == 0 ? handset.keyForegroundColorBinding.wrappedValue : handset.keyBacklightColorBinding.wrappedValue,
                                    handset.keyBacklightLayer == 0 ? handset.keyBacklightColorBinding.wrappedValue : handset.keyBackgroundColorBinding.wrappedValue
                                )
                                .font(.system(size: 40))
                        }
                    }
                }
                if handset.keyBacklightAmount == 0 || handset.keyBacklightAmount == 6 || handset.keyBacklightLayer == 0 {
                    ColorPicker("Button Foreground Color", selection: handset.keyForegroundColorBinding)
                }
                if handset.keyBacklightAmount == 0 || handset.keyBacklightAmount == 6 || handset.keyBacklightLayer == 1 {
                    ColorPicker("Button Background Color", selection: handset.keyBackgroundColorBinding)
                    Button("Set to \(handset.mainColorLocation) Color") {
                        handset.setKeyBackgroundColorToMain()
                    }
                }
                if handset.keyBacklightAmount == 0 {
                    Button("Swap Foreground/Background Colors", systemImage: "arrow.swap") {
                        handset.swapKeyBackgroundAndForegroundColors()
                    }
                }
                ButtonColorInfoView()
                if handset.cordlessDeviceType < 2 && handset.displayType > 0 {
                    Toggle("Allows One-Touch Call to Preset Number", isOn: $handset.supportsOneTouchCallToPresetNumber)
                        .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                    OneTouchCallInfoView()
                }
            }
            Section("Display") {
                Picker("Display Type", selection: $handset.displayType) {
                    if handset.handsetStyle < 2 {
                        Text("None").tag(0)
                        Divider()
                        Text("Monochrome Display (Segmented)").tag(1)
                        Text("Monochrome Display (Traditional)").tag(2)
                        Text("Monochrome Display (Full-Dot w/ Status Items)").tag(3)
                    }
                    Text("Monochrome Display (Full-Dot)").tag(4)
                    Text("Color Display").tag(5)
                    Text("Color Touchscreen").tag(6)
                }
                .onChange(of: handset.displayType) { oldValue, newValue in
                    handset.displayTypeChanged(oldValue: oldValue, newValue: newValue)
                }
                InfoButton("About Display Types…") {
                    dialogManager.showingAboutDisplayTypes = true
                }
                if handset.hasMonochromeDisplay {
                    ClearSupportedColorPicker("Display Backlight Color", selection: handset.displayBacklightColorBinding) {
                        Text("No Backlight")
                    }
                    if handset.keyBacklightAmount > 0 && handset.keyBacklightAmount < 6 {
                        Button("Set to Button Backlight Color") {
                            handset.setDisplayBacklightColorToKeyBacklight()
                        }
                    }
                }
                if handset.displayType == 0 {
                    ProgrammingWithoutDisplayInfoView()
                    if phone.hasAnsweringSystem > 1 {
                        InfoText("Answering system settings are typically changed from the handset by pressing the program button followed by the message playback button, then entering codes on the keypad. The current settings may be displayed on the base message counter or display (if it has one), in which case the handset will link to the base after entering answering system programming mode or the desired setting code is entered.\nFor example, the remote access code might be changed by pressing the program button > the message playback button > 2 for remote access code > the desired code > the program or message playback button again to save.")
                    }
                } else {
                    if handset.displayType >= 5 {
                        Picker("Display Background Color Themes", selection: $handset.displayColorThemes) {
                            DisplayColorThemesPickerItems()
                        }
                    }
                    Picker("Brightness/Contrast Adjustment", selection: $handset.displayBrightnessContrastAdjustment) {
                        BrightnessContrastAdjustmentPickerItems(colorDisplay: handset.displayType >= 5)
                    }
                    if handset.cordlessDeviceType == 1 && handset.handsetStyle < 2 {
                        Picker("Display Location", selection: $handset.displayLocation) {
                            Text("Front").tag(0)
                            Text("Back").tag(1)
                            Text("Front and Back").tag(2)
                        }
                        InfoText("Some handsets have the display and menu/navigation-related buttons on the back to resemble a slim corded phone with caller ID.\nSome handsets have a display and buttons on both the front and back, with the back ones used for answering system controls and/or an extra set of caller ID navigation controls.")
                        if phone.hasAnsweringSystem > 1 {
                            Toggle("Has Answering System Controls", isOn: $handset.hasAnsweringSystemControls)
                                .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                            InfoText("Dedicated answering system controls allow you to use the answering system from the handset in the same way you'd use it from a base. This is often seen on phones with an answering system but no base controls for it.")
                        }
                    }
                    Picker("Base-Specific Settings On Handset", selection: $handset.baseSettingsChangeMethod) {
                        Text("None").tag(0)
                        Divider()
                        Text("Base Settings Menu").tag(1)
                        Text("Handset/Base Selection").tag(2)
                    }
                    InfoText("Some phones allow you to change base-specific settings, such as the ringer volume, from the handset.\n• None: No base-specific settings can be changed from this handset/all base-specific settings can only be changed from the base.\n• Base Settings Menu: All base-specific settings are contained in a dedicated handset menu. This may be a top-level menu or found in the settings menu.\n• Handset/Base Selection: When selecting a setting in the menu and the base also has a corresponding setting, the handset can prompt you to select Handset or Base.\nSeparate handset/base settings menus example: HS Settings > Ringer Settings > Ringer Volume for the handset and Base Settings > Ringer Settings > Ringer Volume for the base.\nHandset/base selection example: Settings > Ringer Settings > Ringer Volume > Handset or Base.")
                }
                if handset.isDesksetWithDisplay {
                    Toggle("Display Can Tilt", isOn: $handset.desksetDisplayCanTilt)
                        .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                }
                if handset.displayType > 1 && (handset.handsetStyle < 2 || handset.cordlessDeviceType == 1) {
                    Picker("Clock Display", selection: $handset.clock) {
                        ClockDisplayPickerItems()
                    }
                    if handset.clock > 0 {
                        Toggle("Supports Clock Backup", isOn: $handset.supportsTimeBackup)
                            .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                        InfoText("On a handset/deskset which displays a clock, clock backup allows it to store the clock settings for as long as it has power. This allows it to restore them to the base when power returns, since most bases don't preserve them when they lose power.")
                    }
                }
                if handset.displayType >= 3 && handset.handsetStyle < 2 && handset.hasListsOfEntries {
                    Toggle("Allows Display of Multiple Entries", isOn: $handset.displayMultiEntries)
                        .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                    MultiEntryDisplayInfoView()
                }
                if handset.displayType >= 2 && handset.handsetStyle < 2 {
                    Toggle("Menu Shows Multiple Items", isOn: $handset.menuMultiItems)
                        .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                    if handset.displayType >= 3 {
                        if handset.menuMultiItems {
                            Picker("Main Menu Layout", selection: $handset.mainMenuLayout) {
                                Text("Single Item").tag(0)
                                Text("List").tag(1)
                                Text("Carousel").tag(2)
                                Text("Grid").tag(3)
                            }
                        }
                    }
                }
                if handset.displayType > 0 {
                    Picker("Update Available Handset Menus", selection: $handset.menuUpdateMode) {
                        Text("Based on Registered Base").tag(0)
                        Text("In Real-Time").tag(1)
                    }
                    InfoText("When a handset menu is updated based on the base it's registered to, the available options are updated only when registering the handset to a base, and those same options will be available when the handset boots up. When a handset menu is updated in real-time, the available options depend on the state of the registered base (e.g. whether it's on place-on-base power backup or if there's enough devices to support intercom), and some options might not be available when the handset boots up.")
                }
            }
            Section("Navigation Button/Soft Keys") {
                if handset.handsetStyle < 2 {
                    Picker("Navigation Button Type", selection: $handset.navigatorKeyType) {
                        Text("None/Non-Standard Layout").tag(0)
                        Divider()
                        Text("Up/Down Button").tag(1)
                        Text("Up/Down/Left/Right Button").tag(2)
                        Text("Up/Down/Left/Right Joystick").tag(3)
                        Text("Up/Down Side Buttons, Left/Right Face Buttons").tag(4)
                    }
                    .onChange(of: handset.navigatorKeyType) { oldValue, newValue in
                        handset.navigatorKeyTypeChanged(oldValue: oldValue, newValue: newValue)
                    }
                }
                if handset.navigatorKeyType > 0 {
                    Picker("Navigation Button Center Button", selection: $handset.navigatorKeyCenterButton) {
                        Text("None").tag(0)
                        Divider()
                        Text("Select").tag(1)
                        Text("Menu/Select").tag(2)
                        if handset.softKeys == 3 {
                            Text("Middle Soft Key").tag(3)
                        }
                        Text("Other Function").tag(4)
                    }
                    if handset.navigatorKeyCenterButton == 3 {
                        InfoText("The handset has 2 soft keys (left and right) below the display, with the navigation button's center button being used as the middle soft key instead of the middle soft key being in-between the left and right soft keys.")
                    }
                    if handset.navigatorKeyType > 0 && handset.navigatorKeyType < 4 {
                        NavigationButtonExampleView(showLeftRight: handset.navigatorKeyLeftRight, showCenterButton: handset.navigatorKeyCenterButton > 0, isJoystick: handset.navigatorKeyType == 3)
                    }
                    if handset.sideVolumeButtons {
                        Toggle("Navigation Button Up/Down for Volume", isOn: $handset.navigatorKeyUpDownVolume)
                            .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                    }
                    Toggle("Navigation Button Standby Shortcuts", isOn: $handset.navigatorKeyStandbyShortcuts)
                        .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                }
                if handset.displayType > 1 {
                    CountPicker("Soft Keys", selection: $handset.softKeys, numbers: [2, 3], singularSuffix: "Soft Key", pluralSuffix: "Soft Keys", noneTitle: "None")
                        .onChange(of: handset.softKeys) { oldValue, newValue in
                            handset.softKeysChanged(oldValue: oldValue, newValue: newValue)
                        }
                    SoftKeyExplanationView()
                    Toggle("Standby Soft Keys Customizable", isOn: $handset.standbySoftKeysCustomizable)
                        .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                    InfoText("Some handsets offer the ability to customize the soft key functions that are available in standby.")
                }
                if handset.navigatorKeyType != 4 {
                    Toggle("Has Dedicated/Side Volume Buttons", isOn: $handset.sideVolumeButtons)
                        .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                        .onChange(of: handset.sideVolumeButtons) { oldValue, newValue in
                            handset.sideVolumeButtonsChanged(oldValue: oldValue, newValue: newValue)
                        }
                }
            }
        } else {
            Text(cordlessDeviceMissingPhoneText)
        }
    }
    
}

// MARK: - Preview

#Preview {
    Form {
        HandsetDisplayBacklightButtonsView(handset: CordlessHandset(brand: "Panasonic", model: "KX-TGFA61", mainColorRed: 0, mainColorGreen: 0, mainColorBlue: 0, secondaryColorRed: 0, secondaryColorGreen: 0, secondaryColorBlue: 0, accentColorRed: 200, accentColorGreen: 200, accentColorBlue: 200))
            .environmentObject(DialogManager())
    }
    .formStyle(.grouped)
}
