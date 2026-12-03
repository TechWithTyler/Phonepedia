//
//  AboutPhoneGradesView.swift
//  Phonepedia
//
//  Created by Tyler Sheft on 3/25/25.
//  Copyright © 2023-2026 SheftApps. All rights reserved.
//

// MARK: - Imports

import SwiftUI

struct AboutPhoneGradesView: View {

    // MARK: - Properties - Dismiss Action

    @Environment(\.dismiss) var dismiss

    // MARK: - Properties - Dialog Manager

    @EnvironmentObject var dialogManager: DialogManager

    // MARK: - Body

    var body: some View {
        NavigationStack {
            Text("The grade specifies where the phone is designed to be used and determines the typical feature set. Expand the following sections to learn about each one.")
                .padding()
            List {
                DisclosureGroup {
                    Text("Residential and small-business phones are designed for home and small-business use. Some include features like speakerphone, quick dialing, caller ID, and answering systems.")
                } label: {
                    Text("Residential/Small-Business Phone")
                }
                DisclosureGroup {
                    Text("Hotel phones are designed for hotel lobbies, hallways, and guest rooms. These phones look like residential phones but have additional features like one-touch dialing for hotel services (e.g. front desk, housekeeping, room service, restaurants, voicemail, wake-up call scheduling, emergency) and printed/displayed instructions for how to call different areas in the hotel or how to make outside calls.")
                    Text("An important difference between hotel phones and residential phones is that hotel phones often have privacy features, such as redial memory timeout, to prevent future guests from accessing data from previous guests. Hotel phones with displays lock configuration behind a code or password to prevent guests from changing settings.")
                    Text("To order one or more hotel phones, the hotel needs to fill out order forms on (or download them from) the phone manufacturer's website. These forms are filled out with the desired number of one-touch dial buttons and their default programming (reprogramming by the hotel staff is possible on most phones), as well as the room numbers and dialing instructions (not always present on phones with displays) to be printed on the faceplate or programmed into the phone's default software configuration. The hotel then sends the forms to the manufacturer. For phones where customization of one-touch dials/dialing instructions/room number labels/faceplates isn't possible, the manufacturer takes care of this before shipping the phones to the hotel.")
                    Text("Because hotel phones are often customized with hotel-specific information, you may not be able to find one for your phone collection that wasn't previously ordered for a specific hotel.")
                    Text("Some hotels use residential phones in their rooms. You can use a residential phone on a hotel line and vice versa as long as their connection types are the same (e.g. an analog residential cordless phone on a hotel room's analog line). If a hotel room's phone is a residential phone, there's a risk of guests changing settings or messing up the phone. Conversely, hotel phones, if they're VoIP, may have the ability to lock out all means of admin configuration (phone menus and web UI), including the ability to factory reset the phone. Full lockout of admin configuration should be used with caution, as it can permanently render the phone unusable if it can't connect to the network/VoIP system it was configured for.")
                    Text("Some large-business phones have a hotel mode which allows them to work like hotel phones by imposing privacy restrictions such as redial memory timeouts and a reduced set of menu options.")
                } label: {
                    Text("Hotel Phone")
                }
                DisclosureGroup {
                    Text("Large-business phones are designed for large businesses and organizations. These phones have features like multiple lines, speakerphone, quick dialing, caller ID, busy/available indication (Busy Lamp Field or BLF for short), call transfer, call parking (placing a call on hold at an extension and then picking it up by dialing it from another) and voicemail. Depending on the hotel and its rooms, large-business phones may be used instead of hotel phones if those additional features are desired.")
                    Text("Large-business phones and hotel phones are used with a PBX (Private Branch Exchange) phone system, which can be a physical device with line ports, a server with phones and ATAs connected to it via the same local network or via the internet, or a cloud-hosted system with phones and ATAs connected to it via the internet. Physical PBXs and PBX servers that the business/user can manage themselves are called \"on-premise\" PBXs, while cloud-hosted ones are called \"hosted\" PBXs. See \"\(pbxSectionName)\" in the \"\(connectionTypesDialogTitle)\" dialog on the \"\(mainLinePageName)\" page to learn more.")
                    Button("Switch to \"About Connection Types/Devices\"…", systemImage: "arrow.right") {
                        switchToAboutConnectionTypes()
                    }
                    .buttonStyle(.borderless)
                } label: {
                    Text("Large-Business Phone")
                }
            }
            .navigationTitle("About Phone Grades")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Text("Done")
                    }
                }
            }
        }
#if os(macOS)
        .frame(minWidth: 550, maxWidth: 550, minHeight: 350, maxHeight: 350)
#endif
    }

    // MARK: - Switch to "About Connection Types/Devices"

    func switchToAboutConnectionTypes() {
        dismiss()
        dialogManager.showingAboutConnectionTypes = true
        dialogManager.aboutPBXExpanded = true
    }

}

// MARK: - Preview

#Preview {
    AboutPhoneGradesView()
}
