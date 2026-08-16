//
//  CeeceModel.swift
//  Rize
//
//  Created by Camila Zuniga on 16/08/26.
//

import Foundation

struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let sender: String
    let options: [String]?
    let timestamp: Date = Date()
}

struct Opportunity: Identifiable {
    let id = UUID()
    let title: String
    let academicLevel: String
    let category: String
    let minAge: Int
    let maxAge: Int
    let deadline: String
    let price: String
    let description: String
}

struct CSVParser {
    static func parse(filename: String) -> [Opportunity] {
        var opportunities: [Opportunity] = []

        guard let url = Bundle.main.url(forResource: filename, withExtension: "csv") else {
            print("The file was not found \(filename).csv")
            return []
        }
        do {
            let contents = try String(contentsOf: url, encoding: .utf8)
            let rows = contents.components(separatedBy: "\n")
            print("Total rows in CSV: \(rows.count)")

            for (index, row) in rows.enumerated() {
                if index == 0 || row.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    continue
                }
                let columns = row.components(separatedBy: ";")
                if columns.count >= 8 {
                    let title = columns[0].trimmingCharacters(in: .whitespacesAndNewlines)
                    let academicLevel = columns[1].trimmingCharacters(in: .whitespacesAndNewlines)
                    let category = columns[2].trimmingCharacters(in: .whitespacesAndNewlines)
                    let minAge = Int(columns[3].trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0
                    let maxAge = Int(columns[4].trimmingCharacters(in: .whitespacesAndNewlines)) ?? 99
                    let deadline = columns[5].trimmingCharacters(in: .whitespacesAndNewlines)
                    let price = columns[6].trimmingCharacters(in: .whitespacesAndNewlines)
                    let description = columns[7].trimmingCharacters(in: .whitespacesAndNewlines)

                    if !title.isEmpty && !academicLevel.isEmpty && !category.isEmpty {
                        let opportunity = Opportunity(
                            title: title,
                            academicLevel: academicLevel,
                            category: category,
                            minAge: minAge,
                            maxAge: maxAge,
                            deadline: deadline,
                            price: price,
                            description: description
                        )
                        opportunities.append(opportunity)
                        print("Loaded: \(title) | \(academicLevel) | \(category) | \(minAge)-\(maxAge)")
                    }
                }
            }
            print("Loaded a total of: \(opportunities.count) opportunities from CSV")
        } catch {
            print("Error reading the CSV: \(error)")
        }
        return opportunities
    }
}
