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
    private let serviceType = "ers-game"
    private let myPeerId = MCPeerID(displayName: UIDevice.current.name)
    
    private var serviceAdvertiser: MCNearbyServiceAdvertiser?
    private let serviceBrowser: MCNearbyServiceBrowser
    private let session: MCSession
    private let log = Logger()
    
    private var hostCode: String?
    private var joinCode: String?
    
    var connectedPeers: [MCPeerID] = []

    override init() {
        session = MCSession(peer: myPeerId, securityIdentity: nil, encryptionPreference: .none)
        serviceBrowser = MCNearbyServiceBrowser(peer: myPeerId, serviceType: serviceType)

        super.init()

        session.delegate = self
        serviceBrowser.delegate = self
    }

    deinit {
        leave()
    }
    
    // user starts hosting a game
    func hostGame() {
        self.hostCode = generateRandomCode()
        log.info("Starting to host a game with code [\(self.hostCode!)] (advertising)...")
        
        let discoveryInfo = ["code": self.hostCode!]
        serviceAdvertiser = MCNearbyServiceAdvertiser(peer: myPeerId, discoveryInfo: discoveryInfo, serviceType: serviceType)
        serviceAdvertiser?.delegate = self
        serviceAdvertiser?.startAdvertisingPeer()
        
    }
    
    func getHostCode() -> String? {
        return self.hostCode
    }
    
    // user wants to join a game
    func joinGame(roomCode: String) {
        log.info("Searching for a game to join with roomcode [\(roomCode)] (browsing)")
        self.joinCode = roomCode.uppercased()
        serviceBrowser.startBrowsingForPeers()
    }
    
    // user leaves the MC session
    func leave() {
        log.info("Leaving game, stopping services...")
        serviceAdvertiser?.stopAdvertisingPeer()
        serviceBrowser.stopBrowsingForPeers()
        session.disconnect()
        
        // Clear state
        hostCode = nil
        joinCode = nil
        serviceAdvertiser = nil
    }
    
    // generate random room code
    private func generateRandomCode() -> String {
        let letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        return String((0..<4).map{ _ in letters.randomElement()! })
    }
}

// methods for each device that advertises its availability to other devices
extension MCManager: MCNearbyServiceAdvertiserDelegate {
    // Called when advertisement fails.
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didNotStartAdvertisingPeer error: Error) {
        log.error("ServiceAdvertiser didNotStartAdvertisingPeer: \(String(describing: error))")
    }

    // Called when an invitation to join a session is received from a nearby peer.
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        log.info("didReceiveInvitationFromPeer \(peerID)")
        invitationHandler(true, session)
    }
}

// methods for the device that browses/searches for other available devices
extension MCManager: MCNearbyServiceBrowserDelegate {
    // Called when a browser failed to start browsing for peers.
    func browser(_ browser: MCNearbyServiceBrowser, didNotStartBrowsingForPeers error: Error) {
        log.error("ServiceBrowser didNotStartBrowsingForPeers: \(String(describing: error))")
    }

    // Called when a nearby peer is found.
    func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String: String]?) {
        log.info("ServiceBrowser found peer: \(peerID)")
        
        guard let joinCode = self.joinCode, let discoveryInfo = info, let hostCode = discoveryInfo["code"] else {
            log.info("Peer \(peerID.displayName) has no code. Ignoring.")
            return
        }
        
        if hostCode == joinCode {
            log.info("Found matching host with code \(joinCode). Inviting peer.")
            browser.invitePeer(peerID, to: session, withContext: nil, timeout: 10)
            
            browser.stopBrowsingForPeers()
            self.joinCode = nil
        } else {
            log.info("Peer \(peerID.displayName) has non-matching code [\(hostCode)]. Ignoring.")
        }
        
    }

    // Called when a nearby peer is lost.
    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        log.info("ServiceBrowser lost peer: \(peerID)")
    }
}

// methods for the overall session
extension MCManager: MCSessionDelegate {
    // Called when the state of a nearby peer changes.
    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        log.info("peer \(peerID) didChangeState: \(state.rawValue)")
        DispatchQueue.main.async {
            self.connectedPeers = session.connectedPeers
        }
    }

    // Indicates that an NSData object has been received from a nearby peer.
    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        log.info("didReceive bytes \(data.count) bytes")
    }

    // Called when a nearby peer opens a byte stream connection to the local peer.
    public func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {
        log.error("Receiving streams is not supported")
    }

    // Indicates that the local peer began receiving a resource from a nearby peer.
    public func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {
        log.error("Receiving resources is not supported")
    }

    // Indicates that the local peer finished receiving a resource from a nearby peer.
    public func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {
        log.error("Receiving resources is not supported")
    }
}
