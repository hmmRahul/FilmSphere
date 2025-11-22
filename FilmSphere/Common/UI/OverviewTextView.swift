//
//  OverviewTextView.swift
//  FilmSphere
//
//  Created by Rahul Yadav on 22/11/25.
//
import SwiftUI

/// A view that displays text with expandable "Read More" / "Read Less" functionality.
struct OverviewTextView: View {
    let text: String
    @Binding var isExpanded: Bool
    @State private var isTruncated: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(text)
                .font(.body)
                .foregroundColor(.white)
                .lineSpacing(4)
                .lineLimit(isExpanded ? nil : 5)
                .background(
                    GeometryReader { geometry in
                        Color.clear
                            .onAppear {
                                let size = CGSize(width: geometry.size.width, height: .infinity)
                                let attributes: [NSAttributedString.Key: Any] = [
                                    .font: UIFont.preferredFont(forTextStyle: .body)
                                ]
                                let attributedText = NSAttributedString(string: text, attributes: attributes)
                                let textHeight = attributedText.boundingRect(
                                    with: size,
                                    options: .usesLineFragmentOrigin,
                                    context: nil
                                ).height
                                
                                let lineHeight = UIFont.preferredFont(forTextStyle: .body).lineHeight
                                let numberOfLines = Int(ceil(textHeight / lineHeight))
                                isTruncated = numberOfLines > 6
                            }
                    }
                )
            
            if isTruncated {
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isExpanded.toggle()
                    }
                }) {
                    Text(isExpanded ? "Read Less" : "Read More")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.red)
                }
            }
        }
    }
}
