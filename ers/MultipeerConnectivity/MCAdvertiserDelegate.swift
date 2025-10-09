//
//  MCAdvertiser.swift
//  ers
//
//  Created by Nikola Cao on 10/9/25.
//

import Foundation
import MultipeerConnectivity
import os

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
