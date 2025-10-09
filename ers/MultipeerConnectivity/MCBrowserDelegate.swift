//
//  MCBrowserDelegate.swift
//  ers
//
//  Created by Nikola Cao on 10/9/25.
//

import Foundation
import MultipeerConnectivity
import os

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
            inGame = true
            
            browser.stopBrowsingForPeers()
        } else {
            log.info("Peer \(peerID.displayName) has non-matching code [\(hostCode)]. Ignoring.")
        }
        
    }

    // Called when a nearby peer is lost.
    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        log.info("ServiceBrowser lost peer: \(peerID)")
    }
}
