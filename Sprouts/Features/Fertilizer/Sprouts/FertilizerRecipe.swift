//
//  FertilizerRecipe.swift
//  Sprouts
//
//  Created by user@17 on 23/10/26.
//

import Foundation

// MARK: - Fertilizer Recipe Model

struct FertilizerRecipe: Identifiable {
    let id: String
    let title: String
    let detail: String
    let symbol: String
    let ingredientIDs: Set<String>
}
