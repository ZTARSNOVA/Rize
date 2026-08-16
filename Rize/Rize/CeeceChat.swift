//
//  CeeceChat.swift
//  Rize
//
//  Created by Camila Zuniga on 16/08/26.
//

import Foundation
import Combine

class CeeceChat: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var userName: String = ""
    @Published var userAge: String = ""
    @Published var userInterest: String = ""
    @Published var userLevel: String = ""

    enum ConversationStep {
        case askName
        case askAge
        case askAgeConfirm
        case askLevel
        case askInterest
        case showRecommendations
        case showAlternatives
        case finished
    }
    @Published var currentStep: ConversationStep = .askName
    @Published var isTyping: Bool = false

 
    let interestOptions = ["Sports"]
    let levelOptions = ["Elementary", "High School", "College", "Career"]
    var opportunities: [Opportunity] = []

    init() {
        self.opportunities = CSVParser.parse(filename: "opportunities")
        addCeeceMessage(text: "Hello! I am Ceece. Before starting, I would love to get to know you. What is your name?", options: nil)
    }

    func resetChat() {
        messages.removeAll()
        userName = ""
        userAge = ""
        userInterest = ""
        userLevel = ""
        currentStep = .askName
        isTyping = false
        addCeeceMessage(text: "Hello! I am Ceece. Before starting, I would love to get to know you. What is your name?", options: nil)
        print("Chat restarted")
    }

    func ceeceResponds(text: String, options: [String]? = nil) {
        isTyping = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.isTyping = false
            self.addCeeceMessage(text: text, options: options)
        }
    }

    private func addCeeceMessage(text: String, options: [String]?) {
        let message = ChatMessage(text: text, sender: "Ceece", options: options)
        DispatchQueue.main.async {
            self.messages.append(message)
        }
    }

    private func validateAge(_ ageText: String) -> (isValid: Bool, message: String?, shouldConfirm: Bool) {
        let onlyNumbers = ageText.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()

        if onlyNumbers.isEmpty || onlyNumbers != ageText.trimmingCharacters(in: .whitespaces) {
            return (false, "Oops! You must enter your age using only numbers. And how old are you?", false)
        }
        guard let age = Int(onlyNumbers) else {
            return (false, "", false)
        }
        if ageText.count >= 3 || age >= 100 {
            return (true, nil, true)
        }
        return (true, nil, false)
    }

    func sendUserText(_ text: String) {
        let userMessage = ChatMessage(text: text, sender: "User", options: nil)
        messages.append(userMessage)

        switch currentStep {
        case .askName:
            userName = text
            currentStep = .askAge
            ceeceResponds(text: "¡A pleasure \(text)! ¿And how old are you?", options: nil)
        case .askAge:
            let validation = validateAge(text)
            if !validation.isValid {
                userAge = ""
                ceeceResponds(text: validation.message ?? "Oops! You must enter your age. And how old are you?", options: nil)
                currentStep = .askAge
            } else if validation.shouldConfirm {
                userAge = text
                currentStep = .askAgeConfirm
                ceeceResponds(text: "¿Are you sure that is your age? (\(text) years)", options: ["Yes, it is correct", "Correct"])
            } else {
                userAge = text
                currentStep = .askLevel
                ceeceResponds(text: "¡Great! I would like to know more about your educational background:", options: levelOptions)
            }
        case .askAgeConfirm:
            if text == "Yes, it is correct" {
                currentStep = .askLevel
                ceeceResponds(text: "Understood! I would like to know more about your educational background:", options: levelOptions)
            } else {
                userAge = ""
                currentStep = .askAge
                ceeceResponds(text: "¡Ok! And how old are you?", options: nil)
            }
        default:
            break
        }
    }

    func selectOption(_ option: String) {
        let userMessage = ChatMessage(text: option, sender: "User", options: nil)
        messages.append(userMessage)

        switch currentStep {
        case .askLevel:
            userLevel = option
            currentStep = .askInterest
            ceeceResponds(text: "Great! What skill are you interested in exploring today?", options: interestOptions)
        case .askInterest:
            userInterest = option
            currentStep = .showRecommendations
            showRecommendations()
        case .askAgeConfirm:
            if option == "Yes, it is correct" {
                currentStep = .askLevel
                ceeceResponds(text: "¡Understood! I would like to know more about your educational background:", options: levelOptions)
            } else if option == "Correct" {
                userAge = ""
                currentStep = .askAge
                ceeceResponds(text: "Ok! And how old are you?", options: nil)
            }
        case .showAlternatives:
            if option == "Other options" {
                showLevelAlternatives()
            }
        default:
            break
        }
    }

    private func showRecommendations() {
        let userAgeInt = Int(userAge) ?? 0
        let filteredOpportunities = opportunities.filter { opp in
            let levelMatch = opp.academicLevel.lowercased() == userLevel.lowercased()
            let categoryMatch = opp.category.lowercased() == userInterest.lowercased()
            let ageMatch = userAgeInt >= opp.minAge && userAgeInt <= opp.maxAge
            return levelMatch && categoryMatch && ageMatch
        }
        print(" Applied filters:")
        print("   - Level: \(userLevel)")
        print("   - Interest: \(userInterest)")
        print("   - Age: \(userAgeInt)")
        print("   - Opportunities found: \(filteredOpportunities.count)")

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            if filteredOpportunities.isEmpty {
                self.addCeeceMessage(text: "I didn't find exact opportunities for your combination. Try another category or level.", options: nil)
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    self.addCeeceMessage(text: "Do you want me to show you all the available options for \(self.userLevel)?", options: ["Other options"])
                    self.currentStep = .showAlternatives
                }
            } else {
                self.addCeeceMessage(text: "According to your profile (\(self.userLevel), \(self.userAge) years) and interest in \(self.userInterest), I found these opportunities for you:", options: nil)

                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    for opp in filteredOpportunities {
                        let oppText = "🌟 \(opp.title)\n📅 Deadline: \(opp.deadline)\n\n\(opp.description)"
                        self.addCeeceMessage(text: oppText, options: nil)
                    }

                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        self.addCeeceMessage(text: "Much success developing new skills!", options: nil)
                        self.currentStep = .finished
                    }
                }
            }
        }
    }

    private func showLevelAlternatives() {
        let userAgeInt = Int(userAge) ?? 0
        let levelAlternatives = opportunities.filter { opp in
            let levelMatch = opp.academicLevel.lowercased() == userLevel.lowercased()
            let ageMatch = userAgeInt >= opp.minAge && userAgeInt <= opp.maxAge
            return levelMatch && ageMatch
        }
        self.addCeeceMessage(text: "¡Sure! Here you have all the available options for \(userLevel):", options: nil)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            if levelAlternatives.isEmpty {
                self.addCeeceMessage(text: "There are no options available for your age at this level.", options: nil)
            } else {
                for opp in levelAlternatives {
                    let oppText = "🌟 \(opp.title)\n🏷️ Category: \(opp.category)\n📅 Deadline: \(opp.deadline)\n\n\(opp.description)"
                    self.addCeeceMessage(text: oppText, options: nil)
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.addCeeceMessage(text: "Much success developing new skills!", options: nil)
                self.currentStep = .finished
            }
        }
    }
}
