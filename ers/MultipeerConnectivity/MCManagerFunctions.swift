//
//  MCManagerFunctions.swift
//  ers
//
//  Created by Nikola Cao on 10/9/25.
//

import Foundation
import MultipeerConnectivity
import os

extension MCManager {
    
    // user starts hosting a game
    func hostGame() {
        self.hostCode = generateRandomCode()
        log.info("Starting to host a game with code [\(self.hostCode!)] (advertising)...")
        
        let discoveryInfo = ["code": self.hostCode!]
        serviceAdvertiser = MCNearbyServiceAdvertiser(peer: myPeerId, discoveryInfo: discoveryInfo, serviceType: serviceType)
        serviceAdvertiser?.delegate = self
        serviceAdvertiser?.startAdvertisingPeer()
        inGame = true
        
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
    func leave() async {
        log.info("Leaving game, stopping services...")
        if hostCode != nil {
            await sendHostLeftMessage()
        }
        
        await MainActor.run {
            
            shutdownSession()
        }
    }
    
    func shutdownSession() {
        
        serviceAdvertiser?.stopAdvertisingPeer()
        serviceBrowser.stopBrowsingForPeers()
        session.disconnect()
        
        // Clear state
        inGame = false
        hostCode = nil
        joinCode = nil
        serviceAdvertiser = nil
    }
    
    // generate random room code
    private func generateRandomCode() -> String {
        let letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        return String((0..<4).map{ _ in letters.randomElement()! })
    }
    
    //send a message to all connected peers that the host has left
    private func sendHostLeftMessage() async {
        
        let message = MessageType.hostLeft.rawValue.data(using: .utf8)!
        for peer in session.connectedPeers {
            do {
                log.info("Sneding hostLeft message to \(peer)")
                try session.send(message, toPeers: [peer], with: .reliable)
            } catch {
                log.error("Failed to send hostLeft message to \(peer): \(String(describing: error))")
            }
        }
    }
}
