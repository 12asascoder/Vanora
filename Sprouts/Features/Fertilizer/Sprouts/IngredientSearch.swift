//
//  IngredientSearch.swift
//  Sprouts
//
//  Created by user@17 on 23/10/26.
//
import Foundation

enum IngredientSearch {
    static func normalizedWords(_ text: String) -> [String] {
        let cleanedText = text
            .lowercased()
            .replacingOccurrences(
                of: #"[^a-z0-9\s]"#,
                with: " ",
                options: .regularExpression
            )

        return cleanedText
            .split(whereSeparator: { $0.isWhitespace })
            .map { normalizeWord(String($0)) }
    }

    private static func normalizeWord(_ word: String) -> String {
        if word.hasSuffix("ies"), word.count > 4 {
            return String(word.dropLast(3)) + "y"
        }

        if word.hasSuffix("ves") {
            let base = String(word.dropLast(3))
            let wordPrefix = String(word.prefix(3))

            if ["lea", "lo", "kni", "wi"].contains(wordPrefix) {
                return base + "f"
            }
        }

        if word.hasSuffix("es"), word.count > 4 {
            let base = String(word.dropLast(2))

            if base.hasSuffix("sh") ||
                base.hasSuffix("ch") ||
                base.hasSuffix("ss") ||
                base.hasSuffix("x") {
                return base
            }
        }

        if word.hasSuffix("s"),
           !word.hasSuffix("ss"),
           word.count > 3 {
            return String(word.dropLast())
        }

        return word
    }

    static func wordsMatch(_ query: String, _ candidate: String) -> Bool {
        if query == candidate {
            return true
        }

        if query.count >= 4,
           candidate.hasPrefix(query) || query.hasPrefix(candidate) {
            return true
        }

        if query.count >= 5,
           abs(query.count - candidate.count) <= 1 {
            return editDistance(query, candidate) <= 1
        }

        return false
    }

    private static func editDistance(_ first: String, _ second: String) -> Int {
        let firstCharacters = Array(first)
        let secondCharacters = Array(second)

        var previousRow = Array(0...secondCharacters.count)

        for firstIndex in 1...firstCharacters.count {
            var currentRow = [firstIndex] + Array(
                repeating: 0,
                count: secondCharacters.count
            )

            for secondIndex in 1...secondCharacters.count {
                let substitutionCost =
                    firstCharacters[firstIndex - 1] == secondCharacters[secondIndex - 1]
                    ? 0
                    : 1

                currentRow[secondIndex] = min(
                    previousRow[secondIndex] + 1,
                    currentRow[secondIndex - 1] + 1,
                    previousRow[secondIndex - 1] + substitutionCost
                )
            }

            previousRow = currentRow
        }

        return previousRow[secondCharacters.count]
    }
}
