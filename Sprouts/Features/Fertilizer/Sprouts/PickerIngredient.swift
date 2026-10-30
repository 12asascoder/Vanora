//
//  PickerIngredient.swift
//  Sprouts
//
//  Created by user@17 on 23/10/26.
//
import SwiftUI

struct PickerIngredient: Identifiable {
    let id: String
    let name: String
    let symbol: String
    let unit: String
    let tint: Color
    var quantity: Int
    var isSelected: Bool
}
