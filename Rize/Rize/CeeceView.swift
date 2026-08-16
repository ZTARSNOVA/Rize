//
//  CeeceView.swift
//  Rize
//
//  Created by Camila Zuniga on 16/08/26.
//

import SwiftUI

struct CeeceView: View {
    @StateObject private var viewModel = CeeceChat()
    @State private var userInput: String = ""
    @State private var keyboardHeight: CGFloat = 0

    var body: some View {
        ZStack {
            Image("CeeceChat")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea(.container, edges: .all)
                .offset(x: 0, y: 0)

            GeometryReader { geometry in
                VStack {
                    Spacer()

                    VStack(spacing: 0) {
                        HStack {
                            Text("Ceece Assistant")
                                .font(.headline)
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "sparkles")
                                .foregroundColor(.blue)
                        }
                        .padding(.horizontal)
                        .padding(.top, 15)
                        .padding(.bottom, 5)

                        Divider()
                        ChatMessagesArea(viewModel: viewModel)
                        Divider()
                        InputArea(viewModel: viewModel, userInput: $userInput)
                    }
                    .background(.ultraThinMaterial)
                    .opacity(0.85)
                    .cornerRadius(25)
                    .shadow(color: Color.black.opacity(0.15), radius: 15, x: 0, y: 10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 25)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )
                    .padding(.horizontal, 20)
                    .padding(.bottom, 110)
                    .frame(maxHeight: geometry.size.height * 0.50)
                    .offset(y: -keyboardHeight)
                    .animation(.easeInOut(duration: 0.3), value: keyboardHeight)
                }
            }
        }
        .navigationTitle("")
        .navigationBarHidden(true)
        .onAppear {
            NotificationCenter.default.addObserver(
                forName: UIResponder.keyboardWillShowNotification,
                object: nil,
                queue: .main
            ) { notification in
                let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect
                self.keyboardHeight = (keyboardFrame?.height ?? 0) * 0.5
            }
            NotificationCenter.default.addObserver(
                forName: UIResponder.keyboardWillHideNotification,
                object: nil,
                queue: .main
            ) { _ in
                self.keyboardHeight = 0
            }
        }
        .onDisappear {
            NotificationCenter.default.removeObserver(self)
        }
    }
}

struct ChatMessagesArea: View {
    @ObservedObject var viewModel: CeeceChat

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.messages) { message in
                        MessageBubble(message: message)
                    }
                    if viewModel.isTyping {
                        HStack {
                            Image(systemName: "ellipsis.message")
                                .foregroundColor(.black)
                            Text("Ceece is writing...")
                                .font(.caption)
                                .foregroundColor(.black)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .id("typing")
                    }
                }
                .padding()
            }
            .onChange(of: viewModel.messages.count) { _, _ in
                if let lastId = viewModel.messages.last?.id {
                    withAnimation {
                        proxy.scrollTo(lastId, anchor: .bottom)
                    }
                }
            }
        }
    }
}

struct MessageBubble: View {
    let message: ChatMessage
    var body: some View {
        VStack(alignment: message.sender == "User" ? .trailing : .leading, spacing: 4) {
            Text(message.text)
                .padding()
                .background(message.sender == "User" ? Color.blue.opacity(0.8) : Color.white.opacity(0.6))
                .foregroundColor(message.sender == "User" ? .white : .primary)
                .cornerRadius(16)
                .frame(maxWidth: .infinity, alignment: message.sender == "User" ? .trailing : .leading)
        }
        .id(message.id)
    }
}

struct InputArea: View {
    @ObservedObject var viewModel: CeeceChat
    @Binding var userInput: String
    @FocusState private var isFocused: Bool

    var body: some View {
        PaddingView {
            if let lastCeeceMessage = viewModel.messages.last(where: { $0.sender == "Ceece" }),
               let options = lastCeeceMessage.options,
               viewModel.currentStep != .finished {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(options, id: \.self) { option in
                            Button(action: {
                                viewModel.selectOption(option)
                            }) {
                                Text(option)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)
                                    .background(Color.blue.opacity(0.8))
                                    .cornerRadius(20)
                        }
                        }
                    }
                    .padding(.horizontal, 4)
                }
                .padding(.vertical, 10)

            } else if viewModel.currentStep == .askName || viewModel.currentStep == .askAge {
                HStack {
                    TextField("Write your answer here...", text: $userInput)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .focused($isFocused)
                        .submitLabel(.send)
                        .onSubmit {
                            if !userInput.isEmpty {
                                viewModel.sendUserText(userInput)
                                userInput = ""
                                isFocused = false
                            }
                        }
                    Button(action: {
                        if !userInput.isEmpty {
                            viewModel.sendUserText(userInput)
                            userInput = ""
                            isFocused = false
                        }
                    }) {
                        Image(systemName: "paperplane.fill")
                            .foregroundColor(.blue)
                    }
                    .disabled(userInput.isEmpty)
                }
                .padding(.vertical, 10)
            } else if viewModel.currentStep == .finished {
                Button(action: {
                    viewModel.resetChat()
                    userInput = ""
                    isFocused = false
                }) {
                    HStack {
                        Image(systemName: "arrow.counterclockwise")
                        Text("Start again")
                    }
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
            }
        }
        .background(Color.clear)
    }
}

struct PaddingView<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    var body: some View {
        content
            .padding(.horizontal)
            .padding(.bottom)
            .padding(.top, 8)
    }
}
