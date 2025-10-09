//
//  MCManager.swift
//  ers
//
//  Created by Nikola Cao on 9/29/25.
//

import Foundation
import MultipeerConnectivity
import os

// manages all connected devices (peers) and allows sending/receiving messages
@Observable class MCManager: NSObject {
    let serviceType = "ers-game"
    let myPeerId = MCPeerID(displayName: UUID().uuidString)
    
    var serviceAdvertiser: MCNearbyServiceAdvertiser?
    let serviceBrowser: MCNearbyServiceBrowser
    let session: MCSession
    let log = Logger()
    
    var hostCode: String?
    var joinCode: String?
    var inGame: Bool
    
    var connectedPeers: [MCPeerID] = []

    override init() {
        session = MCSession(peer: myPeerId, securityIdentity: nil, encryptionPreference: .none)
        serviceBrowser = MCNearbyServiceBrowser(peer: myPeerId, serviceType: serviceType)
        inGame = false

        super.init()

        session.delegate = self
        serviceBrowser.delegate = self
    }

    deinit {
        shutdownSession()
    }
}






