//
//  CategoryItem.swift
//  ZyraApp
//
//  Created by DAMII on 3/12/25.
//

import SwiftUI

struct CategoryItem: View {
    let icon: String
    let name: String
    let color: String
    
    var body: some View {
        HStack(spacing: 15) {
            
            // Emoji Container
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 45, height: 45)
                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                
                Text(icon)
                    .font(.system(size: 24))
            }
            
            Text(name)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.black)
            
            Spacer()
        
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
                .font(.system(size: 14))
        }

        .padding(.vertical, 8)
        .padding(.horizontal)
    }
}
