//
//  PhoneMessagingView.swift
//  Phonepedia
//
//  Created by Tyler Sheft on 10/3/24.
//  Copyright © 2023-2026 SheftApps. All rights reserved.
//

// MARK: - Imports

import SwiftUI
import SheftAppsStylishUI

struct PhoneMessagingView: View {

    // MARK: - Properties - Objects

    @EnvironmentObject var dialogManager: DialogManager

    @Bindable var phone: Phone

    // MARK: - Body

    var body: some View {
        InfoButton("Answering System vs Voicemail…") {
            dialogManager.showingAnsweringSystemVsVoicemail = true
        }
        Section("Answering System") {
            Picker("Has Answering System", selection: $phone.hasAnsweringSystem) {
                Text("No").tag(0)
                if phone.isCordless {
                    Text("Yes (From Base Only)").tag(1)
                    Text("Yes (From Handset Only)").tag(2)
                    Text("Yes (From Base or Handset)").tag(3)
                } else {
                    Text("Yes").tag(1)
                }
            }
            .onChange(of: phone.hasAnsweringSystem) { oldValue, newValue in
                phone.hasAnsweringSystemChanged(oldValue: oldValue, newValue: newValue)
            }
            if phone.hasAnsweringSystem > 0 {
                if phone.hasBaseAccessibleAnsweringSystem {
                    Picker("Type", selection: $phone.answeringSystemType) {
                        Text("Digital").tag(1)
                        Text("Tape Cassette(s)").tag(0)
                    }
                    InfoText("Early answering systems stored messages on a tape cassette. The greeting is stored either on the same cassette as the messages (single-cassette systems), on a separate cassette (dual-cassette systems), or digitally. Storing the greeting on the same cassette as the messages results in a delay between the greeting and the beep, as the system needs to move the tape forward to the end where the message is to be recorded, then back to the beginning so it's ready to answer another call. Some models can count the number of messages on the tape by detecting the beeps on the tape. Beep detection may not work properly if the beeps on the tape were recorded by a different answering system.\nModern answering systems are fully digital, meaning messages are stored on a memory chip. This allows for quicker operation.")
                    if phone.isMultiline {
                        Picker("Multi-Line Button Layout", selection: $phone.answeringSystemMultilineButtonLayout) {
                            Text("Separate Buttons").tag(0)
                            Text("Line Selection Button").tag(1)
                        }
                        InfoText("Multi-line phones either have separate play and answer on/off buttons for each line, or one play and answer on/off button as well as a button which selects the line(s) those buttons will use.")
                    }
                }
                Picker("Message Count", selection: $phone.messageIndicationNewOrTotal) {
                    Text("Total").tag(0)
                    Text("New Then Old").tag(1)
                }
                InfoText("• Total: Displayed/announced message numbers are based on the total number of messages. For example, if there are 3 new and 4 old messages, the phone indicates that there are 5 messages, and if new message 2 is playing, it indicates that the 6th total message is playing.\n• New Then Old: Displayed/announced message numbers are only based on the number of new messages if any, otherwise it's based on the number of old messages. For example, if there are 3 new and 4 old messages, the phone indicates that there are 3 new messages, and if new message 2 is playing, it indicates that the 2nd new message is playing.")
                Toggle("Allows Slowing Down Message Playback", isOn: $phone.canSlowDownMessagePlayback)
                    .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                InfoText("On a digital answering system, message playback can be slowed down without affecting the pitch. On a tape answering system, the tape is driven slower, resulting in not only slower playback speed but also lower pitch.")
                if phone.answeringSystemType == 1 {
                    Picker("All Message Deletion", selection: $phone.allMessageDeletion) {
                        if phone.hasAnsweringSystem == 2 {
                            Text("Not Supported").tag(0)
                            Divider()
                        }
                        Text("All Messages").tag(1)
                        Text("All Old Messages").tag(2)
                        Text("When No New").tag(3)
                    }
                    InfoText("• All Messages: All messages are deleted.\n• All Old Messages: New messages aren't deleted.\n• When No New: Deleting all old messages is only possible when there are no new messages.")
                }
                if phone.baseBluetoothCellPhonesSupported > 0 && phone.answeringSystemType == 1 {
                    Toggle("Answering System For Cell Lines", isOn: $phone.answeringSystemForCellLines)
                        .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                    InfoText("On some Bluetooth cell phone-linking phones with answering system, the answering system can answer calls on the cell line.")
                }
                if phone.hasAnsweringSystem == 1 {
                    Picker("Answering System Menu", selection: $phone.answeringSystemMenuOnBase) {
                        Text("Voice Prompts").tag(0)
                        if phone.baseDisplayType > 2 {
                            Text("Display Menu").tag(1)
                        }
                    }
                } else if phone.isCordless && phone.hasAnsweringSystem == 3 {
                    Picker("Answering System Menu (Base)", selection: $phone.answeringSystemMenuOnBase) {
                        Text("None").tag(0)
                        Divider()
                        Text("Voice Prompts").tag(1)
                        if phone.baseDisplayType > 2 {
                            Text("Display Menu").tag(2)
                        }
                    }
                }
                AnsweringSystemMenuInfoView()
                InfoText("An answering system voice menu might also display the current setting on the message counter if it has one.\nExample answering system menu voice prompt: \"Number of rings: 4 rings. Press skip or repeat to change the setting. Press menu to go to the next option, or press stop to exit.\"")
                if phone.hasBaseAccessibleAnsweringSystem {
                    Toggle("Switches For Basic Answering System Settings", isOn: $phone.answeringSystemSwitches)
                        .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                }
                if phone.hasAnsweringSystem == 3 {
                    Picker("Greeting Management From", selection: $phone.greetingRecordingOnBaseOrHandset) {
                        Text("Base Only").tag(0)
                        Text("Handset Only").tag(1)
                        Text("Base or Handset").tag(2)
                    }
                }
                let exampleName = NameNumberExamples.names.randomElement()!
                InfoText("The greeting, sometimes called the announcement or outgoing message (OGM), is the message the answering system plays to callers when it answers, before optionally allowing the caller to leave a message.\nExample: \"Hello. You have reached \(exampleName). I'm not available to take your call, so please \(AnsweringSystemGreetingComponents.leaveOrRecord()) \(AnsweringSystemGreetingComponents.aOrYour()) message after the \(AnsweringSystemGreetingComponents.beepOrTone()).\"")
                ExampleAudioView(audioFile: .answeringSystemGreetingRecordMessage)
                Toggle("Has Greeting Slots/Scheduled Greetings", isOn: $phone.greetingSlotsAndSchedules)
                    .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                InfoText("Greeting slots allow you to record multiple greetings and switch between them manually or on a schedule. For example, in a business setting, you might record a \"we're open\" greeting to play when the business is open, and a \"we're closed\" greeting to play when the business is closed. If you're away for an extended period (e.g. on vacation), you might record a \"we're away\" greeting in another \"record message\" greeting slot if available.")
                Toggle("Has Greeting Only Mode", isOn: $phone.hasGreetingOnlyMode)
                    .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                InfoText("Greeting Only, sometimes called Announce Only or Answer Only, answers calls but doesn't accept incoming messages. Some phones allow you to record a separate greeting for both modes, allowing you to easily switch between modes without having to re-record your greeting each time. If the phone has greeting slots, greeting only is one of those slots rather than a dedicated mode.\nExample: \"Hello. You have reached \(exampleName). I'm not available to take your call, so please call \(AnsweringSystemGreetingComponents.againOrBack()) later.\"")
                ExampleAudioView(audioFile: .answeringSystemGreetingAnswerOnly)
                Picker("Remote Access Code Type", selection: $phone.remoteAccessCodeType) {
                    Text("Fixed (Factory-Selected)").tag(0)
                    Text("Partially-Selectable").tag(1)
                    Text("Fully-Selectable").tag(2)
                }
                InfoText("The remote access code is a numeric code (at least 2 digits) you dial during the greeting, sometimes with another digit entered first, to remotely access the answering system just as you would with a voicemail service.\nA fixed remote access code is programmed into the phone by the factory and is often unique to each instance of that phone. For example, one instance of a phone model might have the code 47, and another instance of that same model might have the code 26. The code is printed on the back or bottom of the phone.\nWith a partially-selectable remote access code, one or more digits are programmed into the phone by the factory, and you select the remaining digit(s). For example, one instance of a phone model might have the code 6x, and another instance of that same model might have the code 3x, with x representing the digit you can choose (e.g. 60-69 on one instance and 30-39 on another). The fixed portion of the code is printed on the back or bottom of the phone.\nA fully-selectable remote access code means that all digits of the code can be selected by the user, either by scrolling through numbers or by simply entering the desired code using the base/handset keypad.")
                CountPicker("Remote Access Code Length", selection: $phone.remoteAccessCodeLength, numberRange: 2...5, suffix: "Digits")
                Picker("Required Digit Before Remote Access Code", selection: $phone.digitBeforeRemoteAccessCode) {
                    Text("None").tag(String())
                    Divider()
                    Text("1").tag("1")
                    Text("2").tag("2")
                    Text("3").tag("3")
                    Text("4").tag("4")
                    Text("5").tag("5")
                    Text("6").tag("6")
                    Text("7").tag("7")
                    Text("8").tag("8")
                    Text("9").tag("9")
                    Text("Star").tag("star")
                    Text("0").tag("0")
                    Text("Pound").tag("pound")
                }
                Toggle("Remote Access Voice Menu", isOn: $phone.remoteAccessVoiceMenu)
                    .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                if phone.isMultiline {
                    Toggle("Remote Access Code Common to All Lines", isOn: $phone.remoteAccessCodeCommonToAllLines)
                        .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                    InfoText("On multi-line phones, the answering system for each line either has a separate fixed remote access code or remote access code setting, or a single remote access code that applies to all lines.")
                }
                Picker("Message Day/Time Stamp", selection: $phone.answeringSystemMessageTimestamp) {
                    Text("None").tag(0)
                    Divider()
                    Text("Day/Time (Before Message)").tag(1)
                    Text("Day/Time (After Message)").tag(2)
                    Divider()
                    Text("Date/Time (Before Message)").tag(3)
                    Text("Date/Time (After Message").tag(4)
                }
                InfoText("Messages are \"stamped\" with the day/time (or date/time) they're recorded, which is announced before or after each message. On tape answering systems, the day/time stamp is recorded onto the tape. Some answering systems stamp messages with the month and date, instead of or in addition to the day of the week.\nDay/Time Example: \"Thursday, 10:00AM\"\nDate/Time Example: \"Thursday, November 14, 10:00AM\"")
                if phone.baseDisplayType > 3 && phone.answeringSystemType == 1 {
                    Toggle("Has Message List", isOn: $phone.hasMessageList)
                        .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                    MessageListInfoView()
                }
                Toggle("Has Message Alert by Call", isOn: $phone.hasMessageAlertByCall)
                    .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                InfoText("This feature allows the answering system to call out to a stored phone number each time a new message is left, so you don't have to constantly be calling to check for new messages while you're away.")
                Toggle("Marks Caller ID List Entries", isOn: $phone.answeringSystemMarksCallerIDListEntries)
                    .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                InfoText("When a caller leaves a message, the entry in the caller ID list will be marked as having left a message. For phones with separate caller ID lists for each handset/deskset, the handset/deskset needs to have a link to the base at the time the message recording ends.")
                Toggle("Can Record Voice Memos", isOn: $phone.canRecordVoiceMemos)
                    .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                InfoText("Some answering systems allow you to record voice memos, which are saved like incoming messages but don't involve the phone line.")
                Picker("Number of Mailboxes", selection: $phone.numberOfMailboxes) {
                    Text(phone.numberOfLandlines == 1 ? "1" : "1 For Each Line").tag(1)
                    Text(phone.numberOfLandlines == 1 ? "2" : "2 Shared By Both Lines").tag(2)
                    Text(phone.numberOfLandlines == 1 ? "3" : "3 Shared By All Lines").tag(3)
                    Text(phone.numberOfLandlines == 1 ? "4" : "4 Shared By All Lines").tag(4)
                    Text(phone.numberOfLandlines == 1 ? "5" : "5 Shared By All Lines").tag(5)
                }
                InfoText("Mailboxes allow you to organize messages for different people or purposes. In your greeting, instruct callers to choose the desired mailbox by pressing the required digits. If a caller doesn't enter anything, the message goes into the first mailbox. Example: \"For Jack, press 1, or just stay on the line. For Jill, press 2. For Jim, press 3.\"\nMost multi-line phones have one mailbox for each line, but some have multiple mailboxes that are shared by all lines.\nSome phones/answering systems designate one mailbox as the primary/general mailbox, separate from the numbered mailboxes. When determining how many mailboxes your phone has, count the primary mailbox as one of those mailboxes in addition to mailbox 1, 2, etc. For example, if your phone has a general mailbox and 2 others, it has 3 total.\nOn multi-line phones, each line has its own answering system, which can be independently turned on/off. On most multi-line phones, incoming messages will be stored in the answering system corresponding to the line receiving the call. On some phones, you can only remotely access the answering system of the line you're calling, while on others, you can access any line remotely no matter which line you're calling. Some phones store memo messages separately from incoming messages, meaning they won't play if playing a specific line's messages.")
                if phone.numberOfMailboxes > 1 && (phone.hasBaseKeypad || phone.hasAnsweringSystem == 2) {
                    Toggle("Mailbox Password Protection", isOn: $phone.mailboxPasswordProtection)
                        .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                    InfoText("Some people use specific mailboxes for private/confidential messages. Assigning a password to a mailbox used for this purpose prevents people from listening to or deleting its messages unless they have the password. The password isn't necessary for someone to leave messages in the mailbox.\nDepending on the phone, a mailbox's password can't be the same as that of another mailbox, or the remote access code.")
                }
                if phone.isBusinessCordedCordlessSystem {
                    Toggle("Auto Attendant/Personal Mailboxes", isOn: $phone.hasAutoAttendantAndPersonalMailboxes)
                        .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                    InfoText("On a business phone with multiple cordless handsets/desksets, each handset/deskset can have its own mailbox, which can only be accessed by that handset/deskset or the base. There's also a main mailbox, often called the general delivery mailbox, for any messages not directed to a specific personal mailbox, that the base and all handsets/desksets can access.\nAn automated attendant system can route callers to a specific handset/deskset by asking callers to enter the handset's/deskset's extension number, which is the number assigned when the handset/deskset is registered to the base. If the call isn't answered, the caller can leave a message in that cordless device's personal mailbox.\nMessages are stored in the base in the slot corresponding to the registered handset/deskset--you can't access a handset's/deskset's personal mailbox from that cordless device if it's out of range of the base.")
                }
                Picker("Call Recording", selection: $phone.hasCallRecording) {
                    Text("Not Supported").tag(0)
                    Divider()
                    Text("Without Notification").tag(1)
                    Text("Intermittent Beeps").tag(2)
                    Text("Spoken Notification").tag(3)
                }
                InfoText("Call recording allows you to record both sides of a phone call as an answering system message. Some phones won't record the DTMF tones of numbers you dial during a call (e.g., your voicemail password). In some areas, it's illegal to record calls without the other party's consent.\n• Without Notification: The caller isn't notified when call recording starts. It's your responsibility to tell the caller that you're recording the call.\n• Intermittent Beeps: Both you and the caller hear a beep every 15 seconds or so, indicating call recording is in progress. It's your responsibility to tell the caller that you're recording the call.\n• Spoken Notification: A spoken notification is played to you and the caller (e.g., \"This call is being recorded.\") before recording starts. This takes care of the legal requirement to tell the caller that you're recording the call.")
            }
        }
        Section("Voicemail") {
            if phone.hasAnalogLineConnection {
                Picker("\"New Voicemail\" Detection Method", selection: $phone.voicemailIndication) {
                    Text("No Voicemail Indication").tag(0)
                    Divider()
                    if !phone.isLinePoweredCorded {
                        Text("1 - Frequency-Shift-Keying (FSK) Tones").tag(1)
                        Text("2 - Listen For Stutter Dial Tones").tag(2)
                    }
                    Text("3 - High Voltage (NEON)").tag(4)
                    Text("4 - Polarity Reversal").tag(5)
                    Divider()
                    if !phone.isLinePoweredCorded {
                        Text("1 and 2").tag(3)
                        if phone.baseDisplayType > 2 {
                            Text("1 and 3").tag(6)
                        }
                    }
                    Text("Selectable").tag(7)
                }
                InfoText("""
A phone's voicemail indicator works in one of the following ways:
• 1: Your phone provider may send FSK tones to the phone whenever a new voicemail is left and when all new voicemails are played, to tell the phone to turn on or off its voicemail indicator.
• 2: The phone may go off-hook for a few seconds periodically, or when you hang up or it stops ringing, to listen for a stutter dial tone ("bee-bee-bee-beeeeeeeep") which your phone provider may use as an audible indication of new voicemails. If you hear a stutter dial tone instead of just a continuous dial tone, there are new voicemails.
• 3: A high voltage signal on the line turns on and off repeatedly, or stays on, as long as you have new voicemails. This voltage causes the phone's visual ringer or dedicated voicemail light to turn on or flash, if it's connected directly to the line voltage. If you use a device to listen in on the phone line without going off-hook, this signal sounds like purring or hissing. This is often used in conjunction with a constantly-pulsing dial tone.
• 4: The phone can use line polarity reversal to toggle the new voicemail indication on or off. This method is the least reliable as the provider and phone aren't guaranteed to be in sync (e.g. if the phone wasn't connected to the line when the expected indicator state changed).
• 1 and 2: The phone can go off-hook to listen for a stutter dial tone, or respond to FSK tones. This allows the voicemail indicator to work when one of the 2 methods is unreliable (e.g. stutter dial tone detection only happens after going on-hook on this phone or this phone stops ringing, or the FSK tone isn't sent for some reason). The phone may have an option to disable stutter dial tone detection, which is useful if your provider only sends FSK tones.
• 1 and 3: The phone can use FSK tones for a display indicator and NEON for a light.
• Selectable: The phone can be set to use any of the above methods. This selectability is often present on hotel phones, since they're designed to be compatible with a wide range of hotel PBX systems which may not offer the same selectability.
""")
                if phone.voicemailIndication >= 2 {
                    ExampleAudioView(audioFile: .stutterDialTone)
                }
            }
            if (!phone.isCordless || phone.hasBaseSpeakerphone) && (phone.voicemailIndication > 0 || phone.landlineConnectionType > 0) {
                Picker("Voicemail Quick Dial", selection: $phone.voicemailQuickDial) {
                    Text("None").tag(0)
                    Divider()
                    Text("Button").tag(1)
                    if phone.hasBaseKeypad {
                        Text("Speed Dial 1").tag(2)
                    }
                    if phone.baseDisplayType > 2 {
                        Text("Message Menu Item").tag(3)
                        Text("Main Menu Item").tag(4)
                        Text("Main Menu Item and Button").tag(5)
                    }
                }
                .onChange(of: phone.voicemailQuickDial) { oldValue, newValue in
                    phone.voicemailQuickDialChanged(oldValue: oldValue, newValue: newValue)
                }
                VoicemailQuickDialInfoView()
            }
            if phone.voicemailQuickDial > 0 {
                Toggle("Can Store Voicemail Feature Codes", isOn: $phone.voicemailFeatureCodes)
                    .toggleStyle(.stateLabelCheckbox(stateLabelPair: .yesNo))
                InfoText("Storing voicemail feature codes allows you to, for example, play and delete messages using a button or menu item once you've dialed into voicemail, just like with built-in answering systems. Example: If your voicemail system's main menu asks you to press 1 to play messages, you can store \"1\" as the Play code and then quickly dial it using a button/menu item.")
            }
        }
    }

}

// MARK: - Preview

#Preview {
    Form {
        PhoneMessagingView(phone: Phone(brand: "Panasonic", model: "KX-TCM422"))
    }
    .formStyle(.grouped)
}
