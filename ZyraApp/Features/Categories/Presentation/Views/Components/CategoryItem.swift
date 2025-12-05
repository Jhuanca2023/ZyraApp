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
    
    var body: some View {
        HStack(spacing: 15) {
            
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(.white)
                .frame(width: 45, height: 45)
                .background(Color.black)
                .clipShape(Circle())
            
            Text(name)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.black)
            
            Spacer()
        
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 3)
        .padding(.horizontal)
    }
}
