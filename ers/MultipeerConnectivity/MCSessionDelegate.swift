//
//  MCSessionDelegate.swift
//  ers
//
//  Created by Nikola Cao on 10/9/25.
//

import Foundation
import MultipeerConnectivity
import os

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
        log.info("Did receive data from peer: \(peerID)")
        
        if let message = String(data: data, encoding: .utf8), let messageType = MessageType(rawValue: message) {
            
            switch messageType {
                
            case .hostLeft:
                log.info("Host left — disconnecting.")
                    DispatchQueue.main.async {
                        Task {
                            
                            await self.leave()
                        }
                    }
            }
        }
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
