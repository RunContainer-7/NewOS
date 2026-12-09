import SwiftUI

/// The Stocks app: delayed real quotes for a short watch list.
struct StocksAppView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var store = StocksStore()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                if store.isLoading && store.quotes.isEmpty {
                    Spacer()
                    ProgressView().tint(.white)
                    Spacer()
                } else if let error = store.error, store.quotes.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "chart.line.downtrend.xyaxis")
                            .font(.system(size: 34))
                            .foregroundColor(.white.opacity(0.6))
                        Text(error)
                            .font(.system(size: 15))
                            .foregroundColor(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                        Button("Try Again") { store.load() }
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 9)
                            .background(Capsule().fill(Color.white.opacity(0.16)))
                    }
                    .padding(.horizontal, 30)
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 0) {
                            ForEach(store.quotes) { quote in
                                row(quote)
                                Divider()
                                    .background(Color.white.opacity(0.10))
                                    .padding(.leading, 16)
                            }

                            Text("Quotes from Stooq. Delayed.")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.35))
                                .padding(.top, 16)
                        }
                        .padding(.top, 8)
                        .padding(.bottom, 40)
                    }
                }
            }
        }
        .environment(\.colorScheme, .dark)
        .onAppear { store.load() }
    }

    private var header: some View {
        HStack {
            Text("Stocks")
                .font(.system(size: 34, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Button {
                store.load()
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(Color.white.opacity(0.14)))
            }
            .buttonStyle(IconButtonStyle())

            Button {
                os.goHome()
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.85))
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(Color.white.opacity(0.14)))
            }
            .buttonStyle(IconButtonStyle())
        }
        .padding(.horizontal, 20)
        .padding(.top, 62)
        .padding(.bottom, 8)
    }

    private func row(_ quote: StockQuote) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(quote.symbol)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                Text(quote.name)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.45))
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(String(format: "$%.2f", quote.price))
                    .font(.system(size: 17, weight: .semibold))
                    .monospacedDigit()
                    .foregroundColor(.white)
                Text(String(format: "%+.2f (%+.2f%%)", quote.change, quote.changePercent))
                    .font(.system(size: 12, weight: .medium))
                    .monospacedDigit()
                    .foregroundColor(quote.change >= 0
                                     ? Color(red: 0.30, green: 0.85, blue: 0.52)
                                     : Color(red: 0.98, green: 0.30, blue: 0.32))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}
