//
//  SignalImage.swift
//  Divelingo
//
//  Created by Aimee Jin on 12/2/26.
//

import SwiftUI

struct SignalImage: View {
    let signal: Signal
    var cornerRadius: CGFloat = 8

    var body: some View {
        Image(signal.imageName)
            .resizable()
            .scaledToFit()
            .padding(4)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                Color.accentColor.opacity(0.08),
                in: RoundedRectangle(cornerRadius: cornerRadius)
            )
    }
}
