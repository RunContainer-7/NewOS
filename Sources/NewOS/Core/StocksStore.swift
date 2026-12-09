import Foundation
import Combine

struct StockQuote: Identifiable {
    var id: String { symbol }
    let symbol: String
    let name: String
    let price: Double
    let open: Double

    var change: Double { price - open }
    var changePercent: Double { open == 0 ? 0 : (price - open) / open * 100 }
}

/// Reads delayed quotes from Stooq's public CSV endpoint.
final class StocksStore: ObservableObject {
    @Published var quotes: [StockQuote] = []
    @Published var isLoading = false
    @Published var error: String?

    private let symbols: [(String, String)] = [
        ("AAPL", "Apple"),
        ("MSFT", "Microsoft"),
        ("GOOGL", "Alphabet"),
        ("AMZN", "Amazon"),
        ("TSLA", "Tesla"),
        ("NVDA", "NVIDIA")
    ]

    func load() {
        isLoading = true
        error = nil
        let list = symbols.map { $0.0.lowercased() + ".us" }.joined(separator: ",")
        guard let url = URL(string: "https://stooq.com/q/l/?s=\(list)&f=sd2t2ohlcv&h&e=csv") else { return }
        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false
                if let error = error {
                    self.error = error.localizedDescription
                    return
                }
                guard let data = data, let text = String(data: data, encoding: .utf8) else {
                    self.error = "No stock data."
                    return
                }
                let quotes = Self.parse(text, names: self.symbols)
                if quotes.isEmpty {
                    self.error = "No stock data."
                } else {
                    self.quotes = quotes
                }
            }
        }.resume()
    }

    private static func parse(_ text: String, names: [(String, String)]) -> [StockQuote] {
        var result: [StockQuote] = []
        let lines = text.split(separator: "\n")
        for line in lines.dropFirst() {
            let parts = line.split(separator: ",").map(String.init)
            guard parts.count >= 7 else { continue }
            let symbol = parts[0].replacingOccurrences(of: ".US", with: "")
            guard let open = Double(parts[3]), let close = Double(parts[6]) else { continue }
            let name = names.first { $0.0.caseInsensitiveCompare(symbol) == .orderedSame }?.1 ?? symbol
            result.append(StockQuote(symbol: symbol, name: name, price: close, open: open))
        }
        return result
    }
}
