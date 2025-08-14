//
//  ProgressComponentView.swift
//  CookBook
//
//  Created by Joy Swaroop on 12/08/25.
//

import Foundation
import SwiftUI

struct ProgressComponentView: View {
    var body: some View {
        ZStack{
            Color.black.opacity(0.4)
            ProgressView()
                .tint(.white)
            
        }
        .ignoresSafeArea()
    }
}

#Preview {
    ProgressComponentView()
}
