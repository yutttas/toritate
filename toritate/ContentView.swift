//
//  ContentView.swift
//  toritate
//
//  Created by 島田侑汰 on 2026/01/08.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        LoanListView()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Loan.self, inMemory: true)
}
