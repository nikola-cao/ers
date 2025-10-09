//
//  WaitingRoomView.swift
//  ers
//
//  Created by Patrick Guo on 9/29/25.
//

import SwiftUI

struct WaitingRoomView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(MCManager.self) private var mcManager
    
    var isHost: Bool
    var joinCode: String?
    
    @State private var vm = ViewModel()
    @State private var isShowingSheet = false
    @State private var isDoubleEnabled = true
    @State private var isSandwichEnabled = true
    @State private var isMarriageEnabled = true

    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                VStack {
                    Text("Room Code")
                        .font(.subheadline)
                    Text(vm.roomId)
                        .font(.largeTitle)
                }
                VStack {
                    Text("\(mcManager.connectedPeers.count+1)/5 players")
                }
                if isHost {
                    NavigationLink(mcManager.connectedPeers.count+1 < 2 ? "Not Enough Players" : "Start Game") {
                        GameView()
                    }
                    .disabled(mcManager.connectedPeers.count + 1 < 2)
                    .buttonStyle(.borderedProminent)
                }
            }
            .navigationTitle("Waiting Room")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar() {
                if isHost {
                    Button("", systemImage: "gearshape.fill") {
                        isShowingSheet.toggle()
                    }
                    .sheet(isPresented: $isShowingSheet) {
                        settingsSheet
                    }
                }
            }
            .onAppear() {
                if isHost {
                    mcManager.hostGame()
                    vm.roomId = mcManager.getHostCode() ?? "error getting code"
                } else {
                    mcManager.joinGame(roomCode: joinCode ?? "")
                    vm.roomId = joinCode ?? "error getting code"
                }
            }
            .onDisappear() {
                Task {
                    await mcManager.leave()
                }
            }
            .onChange(of: mcManager.inGame, initial: false) {
                if mcManager.inGame == false {
                    dismiss()
                }
            }
        }
    }
    
    
    private var settingsSheet: some View {
        NavigationStack {
            List {
                HStack {
                    Text("Double")
                    Spacer()
                    Toggle("", isOn: $isDoubleEnabled)
                }
                HStack {
                    Text("Sandwich")
                    Spacer()
                    Toggle("", isOn: $isSandwichEnabled)
                }
                HStack {
                    Text("Marriage")
                    Spacer()
                    Toggle("", isOn: $isMarriageEnabled)
                }
            }
            .navigationTitle("Game Rules")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

}

#Preview {
    WaitingRoomView(isHost: true)
}
