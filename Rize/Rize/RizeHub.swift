//
//  RizeHub.swift
//  Rize
//
//  Created by Camila Zuniga on 16/08/26.
//

import SwiftUI


enum CaptureStore {

    static let directory: URL = {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("RizeHub", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }()

    static func save(_ image: UIImage, date: Date, sport: String) {
        let name = "capture_\(Int(date.timeIntervalSince1970))_\(sport).jpg"
        try? image.jpegData(compressionQuality: 0.85)?
            .write(to: directory.appendingPathComponent(name))
    }

    static func delete(id: String) {
        try? FileManager.default.removeItem(at: directory.appendingPathComponent(id))
    }

    static func load() -> [CaptureItem] {
        guard let files = try? FileManager.default.contentsOfDirectory(atPath: directory.path) else { return [] }
        return files.filter { $0.hasSuffix(".jpg") }.compactMap { name -> CaptureItem? in
            let url = directory.appendingPathComponent(name)
            guard let data = try? Data(contentsOf: url),
                  let image = UIImage(data: data) else { return nil }
            let base = name.replacingOccurrences(of: "capture_", with: "")
                            .replacingOccurrences(of: ".jpg", with: "")
            let parts = base.split(separator: "_", maxSplits: 1)
            let ts = Double(parts[0]) ?? 0
            let sport = parts.count > 1 ? String(parts[1]) : "🤍 Wellness"
            return CaptureItem(id: name, image: image,
                               date: Date(timeIntervalSince1970: ts), sport: sport)
        }
        .sorted { $0.date > $1.date }
    }
}

struct CaptureItem: Identifiable {
    let id: String
    let image: UIImage
    let date: Date
    let sport: String
}

struct HubCard: Identifiable {
    let item: CaptureItem
    var isFlipped = false
    var id: String { item.id }
}


struct RizeHubView: View {
    @State private var cards: [HubCard] = []
    @State private var currentIndex = 0
    @State private var enlarged: CaptureItem?

    private let dailyGoal = 4

    private var todayCount: Int {
        cards.filter { Calendar.current.isDateInToday($0.item.date) }.count
    }

    private var progress: CGFloat {
        min(CGFloat(todayCount) / CGFloat(dailyGoal), 1)
    }

    private let navy = Color(red: 0.16, green: 0.22, blue: 0.40)
    private let lightBlue = Color(red: 0.45, green: 0.72, blue: 0.95)

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                header
                mainPanel
            }
        }
        .background(Color(red: 0.96, green: 0.96, blue: 0.98).ignoresSafeArea())
        .ignoresSafeArea(edges: .top)
        .fullScreenCover(item: $enlarged) { item in EnlargedView(item: item) }
        .onAppear {
            cards = CaptureStore.load().map { HubCard(item: $0) }
            currentIndex = min(currentIndex, max(cards.count - 1, 0))
        }
        .navigationBarHidden(true)
    }

    private var header: some View {
        ZStack(alignment: .top) {
            LinearGradient(colors: [Color(red: 0.45, green: 0.83, blue: 0.95),
                                    Color(red: 0.33, green: 0.74, blue: 0.93)],
                           startPoint: .top, endPoint: .bottom)

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 14) {
                    bubble("Hi! I'am Ceece")
                        .padding(.top, 70)
                    bubble("How your feeling today?")
                        .padding(.leading, -14)
                }
                .padding(.leading, 24)

                Spacer()

                Image("Ceece")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200)
                    .offset(y: 25)
                    .padding(.trailing, 16)
            }
        }
        .frame(height: 300)
    }

    private func bubble(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.bold())
            .foregroundColor(navy)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(.white)
                    .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
            )
    }

    private var mainPanel: some View {
        VStack(spacing: 24) {
            progressCard

            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 6) {
                    Text("Activities")
                        .font(.title2.bold())
                        .foregroundColor(navy)
                    Image(systemName: "arrow.right")
                        .font(.title3.bold())
                        .foregroundColor(navy)
                }
                Text("Today's Activities")
                    .font(.title3.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(lightBlue))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)

            controlsRow
            deck
        }
        .padding(.top, 30)
        .padding(.bottom, 40)
        .background(
            RoundedRectangle(cornerRadius: 34)
                .fill(Color.white)
                .ignoresSafeArea(edges: .bottom)
        )
        .offset(y: -32)
    }

    private var progressCard: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle().fill(.white).frame(width: 54, height: 54)
                Image(systemName: "figure.yoga")
                    .font(.system(size: 24))
                    .foregroundStyle(.blue)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Today's Progress")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                Text("Current's Plan")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.85))
            }

            Spacer()

            ZStack {
                Circle().stroke(.white.opacity(0.35), lineWidth: 6)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(.white, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Circle()
                    .fill(LinearGradient(colors: [.orange, Color(red: 0.95, green: 0.60, blue: 0.20)],
                                         startPoint: .top, endPoint: .bottom))
                    .padding(7)
                    .shadow(color: .black.opacity(0.15), radius: 4, y: 2)
                Text("\(min(todayCount, dailyGoal))/\(dailyGoal)")
                    .font(.title.bold())
                    .foregroundColor(.white)
            }
            .frame(width: 96, height: 96)
        }
        .padding(22)
        .background(RoundedRectangle(cornerRadius: 30).fill(lightBlue))
        .padding(.horizontal, 24)
    }


    private var controlsRow: some View {
        HStack {
            Button(action: flipAll) {
                ZStack {
                    Circle().fill(.blue).frame(width: 52, height: 52)
                        .shadow(color: .blue.opacity(0.4), radius: 5)
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .foregroundColor(.white).font(.title3.bold())
                }
            }
            .padding(.leading, 24)

            Spacer()

            Text("\(cards.isEmpty ? 0 : currentIndex + 1) de \(cards.count)")
                .font(.headline.bold())
                .foregroundColor(.purple)
                .padding(.horizontal, 18)
                .padding(.vertical, 6)
                .background(Capsule().fill(Color.purple.opacity(0.12)))

            Spacer()

            Button(action: deleteCurrent) {
                ZStack {
                    Circle().fill(.red).frame(width: 52, height: 52)
                        .shadow(color: .red.opacity(0.4), radius: 5)
                    Image(systemName: "trash")
                        .foregroundColor(.white).font(.title3.bold())
                }
            }
            .padding(.trailing, 24)
        }
    }

    private var deck: some View {
        GeometryReader { geometry in
            ZStack {
                if cards.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "heart.text.square")
                            .font(.system(size: 44))
                            .foregroundStyle(.secondary)
                        Text("No moments yet.\nCapture your wellness moments!")
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                        if abs(index - currentIndex) <= 2 {
                            CardView(card: $cards[index],
                                     onExpand: { enlarged = card.item })
                                .frame(width: 300, height: 450)
                                .offset(x: getOffset(for: index))
                                .scaleEffect(getScale(for: index))
                                .rotationEffect(Angle(degrees: getRotation(for: index)))
                                .zIndex(Double(cards.count - abs(index - currentIndex)))
                        }
                    }
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .gesture(
                DragGesture().onEnded { value in
                    let threshold: CGFloat = 50
                    if value.translation.width < -threshold && currentIndex < cards.count - 1 {
                        withAnimation(.spring()) { currentIndex += 1 }
                    } else if value.translation.width > threshold && currentIndex > 0 {
                        withAnimation(.spring()) { currentIndex -= 1 }
                    }
                }
            )
        }
        .frame(height: 520)
    }

    private func flipAll() {
        withAnimation(.easeInOut(duration: 0.6)) {
            let allFlipped = cards.allSatisfy { $0.isFlipped }
            for i in cards.indices { cards[i].isFlipped = !allFlipped }
        }
    }

    private func deleteCurrent() {
        guard cards.indices.contains(currentIndex) else { return }
        deleteCard(at: currentIndex)
    }

    private func deleteCard(at index: Int) {
        guard cards.indices.contains(index) else { return }
        CaptureStore.delete(id: cards[index].id)
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            cards.remove(at: index)
            currentIndex = min(max(index - 1, 0), max(cards.count - 1, 0))
        }
    }

    private func getOffset(for index: Int) -> CGFloat {
        let xOffset: CGFloat = 150
        let spread: CGFloat = 40
        let position = CGFloat(index - currentIndex)
        if position == 0 { return 0 }
        else if position > 0 { return xOffset + (position * spread) }
        else { return -xOffset + (position * spread) }
    }

    private func getScale(for index: Int) -> CGFloat {
        max(0.75, 1.0 - (CGFloat(abs(index - currentIndex)) * 0.1))
    }

    private func getRotation(for index: Int) -> Double {
        Double(index - currentIndex) * 8
    }
}

struct CardView: View {
    @Binding var card: HubCard
    let onExpand: () -> Void

    var body: some View {
        ZStack {
            if !card.isFlipped {
                FrontCardView()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.6)) { card.isFlipped.toggle() }
                    }
            } else {
                BackCardView(item: card.item, onExpand: onExpand)
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.6)) { card.isFlipped.toggle() }
                    }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: Color.purple.opacity(0.3), radius: 15, x: 0, y: 5)
        .perspectiveCorrection()
    }
}

struct FrontCardView: View {
    var body: some View {
        ZStack {
            if UIImage(named: "Card") != nil {
                Image("Card").resizable().scaledToFill()
            } else {
                LinearGradient(gradient: Gradient(colors: [.purple, .blue]),
                               startPoint: .topLeading, endPoint: .bottomTrailing)
            }
            VStack {
                Spacer()
                Text("Tap to flip")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.black.opacity(0.5))
                    .cornerRadius(10)
            }
            .padding()
        }
        .contentShape(Rectangle())
    }
}

struct BackCardView: View {
    let item: CaptureItem
    let onExpand: () -> Void

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20).fill(Color.white)

            VStack(spacing: 10) {
                Image(uiImage: item.image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 260, height: 300)
                    .clipShape(RoundedRectangle(cornerRadius: 15))
                    .overlay(alignment: .bottomTrailing) {
                        Button(action: onExpand) {
                            Image(systemName: "info.circle.fill")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 34, height: 34)
                                .background(.black.opacity(0.6), in: Circle())
                        }
                        .padding(8)
                    }

                Text(item.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.headline)
                    .foregroundColor(.purple)

                Text(item.sport)
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color.green.opacity(0.85)))
            }
            .padding(12)
        }
        .contentShape(Rectangle())
    }
}


struct EnlargedView: View {
    let item: CaptureItem
    @Environment(\.dismiss) private var dismiss
    @State private var scale: CGFloat = 1

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            Image(uiImage: item.image)
                .resizable()
                .scaledToFit()
                .scaleEffect(scale)
                .gesture(
                    MagnifyGesture()
                        .onChanged { value in scale = max(1, value.magnification) }
                        .onEnded { _ in withAnimation { scale = 1 } }
                )

            VStack {
                HStack {
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 30))
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    .padding()
                }
                Spacer()
                Text("\(item.sport)  •  \(item.date.formatted(date: .abbreviated, time: .shortened))")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.bottom, 20)
            }
        }
    }
}

extension View {
    func perspectiveCorrection() -> some View {
        self.rotation3DEffect(Angle(degrees: 0), axis: (x: 0, y: 1, z: 0), perspective: 0.5)
    }
}
