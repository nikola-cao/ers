//
//  HomeView.swift
//  ers
//
//  Created by Patrick Guo on 9/29/25.
//

import SwiftUI

struct HomeView: View {
    @State private var mcManager = MCManager()
    
    var body: some View {
        NavigationStack {
            VStack {
                NavigationLink("Host Game") {
                    WaitingRoomView(isHost: true)
                        
                }
                .buttonStyle(.borderedProminent)
                NavigationLink("Join Game") {
                    RoomCodeInputView()
                }
                .buttonStyle(.bordered)
            }
            .navigationTitle("Home")
        }
        .environment(mcManager)
    }
}

#Preview {
    HomeView()
}
