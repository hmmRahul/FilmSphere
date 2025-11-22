//
//  ConfirmationView.swift.swift
//  FilmSphere
//
//  Created by Rahul Yadav on 22/11/25.
//

import SwiftUI

/// A custom confirmation dialog view with title, message, and action buttons.
struct ConfirmationView: View {
    /// The title text for the confirmation dialog.
    let title: String
    /// The message text for the confirmation dialog.
    let message: String
    /// The text for the confirm button.
    let confirmText: String
    /// The text for the cancel button.
    let cancelText: String
    /// Closure to execute when confirm is tapped.
    let onConfirm: () -> Void
    /// Closure to execute when cancel is tapped.
    let onCancel: () -> Void
    
    /// The body of the confirmation view.
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .edgesIgnoringSafeArea(.all)
                .onTapGesture {
                    onCancel()
                }
            
            VStack(spacing: 20) {
                Text(title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                Text(message)
                    .font(.body)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                HStack(spacing: 20) {
                    Button(action: onCancel) {
                        Text(cancelText)
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.gray.opacity(0.3))
                            .cornerRadius(10)
                    }
                    
                    Button(action: onConfirm) {
                        Text(confirmText)
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red)
                            .cornerRadius(10)
                    }
                }
                .padding(.horizontal)
            }
            .padding()
            .background(Color(.systemBackground).opacity(0.9))
            .cornerRadius(20)
            .shadow(radius: 10)
            .padding(.horizontal, 40)
        }
    }
}
