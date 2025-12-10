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
            
            
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.white)
                .frame(width: 45, height: 45)
                .background(Color(hex: color))
                .clipShape(Circle())
            
            Text(name)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.black)
            
            Spacer()
        
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
                .font(.system(size: 14))
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        .padding(.horizontal)
    }
}
