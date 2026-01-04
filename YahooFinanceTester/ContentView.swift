import SwiftUI

struct ContentView: View {
    @State private var searchQuery = ""
    @State private var searchResults: [StockResult] = []
    @State private var selectedStock: StockResult?
    @State private var stockDetails: StockDetails?
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    
                    TextField("Stock symbol or name (e.g., AAPL)", text: $searchQuery)
                        .textInputAutocapitalization(.characters)
                        .onChange(of: searchQuery) { newValue in
                            if !newValue.isEmpty && newValue.count > 1 {
                                searchStocks(newValue)
                            } else {
                                searchResults = []
                            }
                        }
                    
                    if !searchQuery.isEmpty {
                        Button(action: {
                            searchQuery = ""
                            searchResults = []
                            selectedStock = nil
                            stockDetails = nil
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding(10)
                .background(Color(.systemGray6))
                .cornerRadius(8)
                .padding()
                
                Divider()
                
                if isLoading {
                    VStack(spacing: 16) {
                        ProgressView()
                        Text("Fetching data from Yahoo Finance...")
                            .foregroundColor(.gray)
                    }
                    .frame(maxHeight: .infinity)
                    .padding()
                } else if let error = errorMessage {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.red)
                        Text("Error")
                            .font(.headline)
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxHeight: .infinity)
                    .padding()
                } else if let stock = selectedStock, let details = stockDetails {
                    // Show Selected Stock Details
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            // Stock Header
                            VStack(alignment: .leading, spacing: 8) {
                                Text(stock.shortname ?? stock.symbol)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                
                                HStack {
                                    Text(stock.symbol)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                    
                                    if let exchange = stock.exchDisp {
                                        Text(exchange)
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                }
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                            
                            // Price Information
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Price Information")
                                    .font(.headline)
                                
                                DetailRow(
                                    label: "Current Price",
                                    value: details.currentPrice > 0 ?
                                        String(format: "$%.2f", details.currentPrice) :
                                        "Not available"
                                )
                                
                                DetailRow(
                                    label: "52 Week High",
                                    value: details.fiftyTwoWeekHigh > 0 ?
                                        String(format: "$%.2f", details.fiftyTwoWeekHigh) :
                                        "Not available"
                                )
                                
                                DetailRow(
                                    label: "52 Week Low",
                                    value: details.fiftyTwoWeekLow > 0 ?
                                        String(format: "$%.2f", details.fiftyTwoWeekLow) :
                                        "Not available"
                                )
                                
                                DetailRow(
                                    label: "Market Cap",
                                    value: details.marketCap > 0 ?
                                        formatMarketCap(details.marketCap) :
                                        "Not available"
                                )
                                
                                DetailRow(
                                    label: "P/E Ratio",
                                    value: details.peRatio > 0 ?
                                        String(format: "%.2f", details.peRatio) :
                                        "Not available"
                                )
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                            
                            // Volume & Trading Info
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Trading Information")
                                    .font(.headline)
                                
                                DetailRow(
                                    label: "Volume",
                                    value: details.volume > 0 ?
                                        String(format: "%.0f", details.volume) :
                                        "Not available"
                                )
                                
                                DetailRow(
                                    label: "Average Volume",
                                    value: details.averageVolume > 0 ?
                                        String(format: "%.0f", details.averageVolume) :
                                        "Not available"
                                )
                                
                                DetailRow(
                                    label: "Beta",
                                    value: details.beta > 0 ?
                                        String(format: "%.2f", details.beta) :
                                        "Not available"
                                )
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                            
                            // Raw API Response Info
                            VStack(alignment: .leading, spacing: 12) {
                                Text("API Data Status")
                                    .font(.headline)
                                
                                HStack {
                                    Text("Total Fields Fetched")
                                    Spacer()
                                    Text("\(details.fieldsCount)")
                                        .fontWeight(.semibold)
                                }
                                .padding(.vertical, 4)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Available Data:")
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                    ForEach(details.availableFields, id: \.self) { field in
                                        Text("• \(field)")
                                            .font(.caption2)
                                            .foregroundColor(.gray)
                                    }
                                }
                                .padding(.vertical, 8)
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                            
                            Button(action: {
                                selectedStock = nil
                                stockDetails = nil
                                searchResults = []
                            }) {
                                Text("Search Another Stock")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(8)
                            }
                        }
                        .padding()
                    }
                } else if !searchResults.isEmpty {
                    // Show Search Results
                    List(searchResults) { result in
                        Button(action: {
                            selectedStock = result
                            fetchStockDetails(result)
                        }) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(result.shortname ?? result.symbol)
                                    .font(.headline)
                                    .foregroundColor(.black)
                                
                                HStack {
                                    Text(result.symbol)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                    
                                    if let price = result.regularMarketPrice, price > 0 {
                                        Text("• $\(String(format: "%.2f", price))")
                                            .font(.caption)
                                            .foregroundColor(.blue)
                                    }
                                    
                                    if let exchange = result.exchDisp {
                                        Text("• \(exchange)")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                } else if searchQuery.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                        
                        Text("Search for a Stock")
                            .font(.headline)
                        
                        Text("Enter a stock symbol or company name to search")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxHeight: .infinity)
                    .padding()
                } else {
                    VStack(spacing: 16) {
                        Text("No results found")
                            .font(.headline)
                        
                        Text("Try searching with a different symbol or company name")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxHeight: .infinity)
                    .padding()
                }
            }
            .navigationTitle("Yahoo Finance Test")
        }
    }
    
    // MARK: - Search Stocks
    private func searchStocks(_ query: String) {
        isLoading = true
        errorMessage = nil
        
        guard let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://query1.finance.yahoo.com/v1/finance/search?q=\(encodedQuery)&count=10") else {
            errorMessage = "Invalid search query"
            isLoading = false
            return
        }
        
        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0 (iPhone OS 14_7_1 like Mac OS X) AppleWebKit/605.1.15", forHTTPHeaderField: "User-Agent")
        request.setValue("https://finance.yahoo.com", forHTTPHeaderField: "Referer")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
                
                if let error = error {
                    errorMessage = "Network error: \(error.localizedDescription)"
                    return
                }
                
                guard let data = data else {
                    errorMessage = "No data received"
                    return
                }
                
                do {
                    let decoder = JSONDecoder()
                    let searchResponse = try decoder.decode(SearchResponse.self, from: data)
                    
                    if let quotes = searchResponse.quotes {
                        searchResults = quotes.filter { quote in
                            // Filter for American stocks only
                            let symbol = quote.symbol ?? ""
                            return !symbol.contains(".") && !symbol.contains("JP")
                        }
                        
                        if searchResults.isEmpty {
                            errorMessage = "No American market stocks found"
                        }
                    } else {
                        errorMessage = "No results found"
                    }
                } catch {
                    errorMessage = "Failed to parse response: \(error.localizedDescription)"
                }
            }
        }.resume()
    }
    
    // MARK: - Fetch Stock Details
    private func fetchStockDetails(_ stock: StockResult) {
        isLoading = true
        errorMessage = nil
        
        guard let url = URL(string: "https://query1.finance.yahoo.com/v10/finance/quoteSummary/\(stock.symbol)?modules=price,summaryDetail") else {
            errorMessage = "Invalid request"
            isLoading = false
            return
        }
        
        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0 (iPhone OS 14_7_1 like Mac OS X) AppleWebKit/605.1.15", forHTTPHeaderField: "User-Agent")
        request.setValue("https://finance.yahoo.com", forHTTPHeaderField: "Referer")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
                
                if let error = error {
                    errorMessage = "Network error: \(error.localizedDescription)"
                    return
                }
                
                guard let data = data else {
                    errorMessage = "No data received"
                    return
                }
                
                do {
                    let decoder = JSONDecoder()
                    let response = try decoder.decode(QuoteSummaryResponse.self, from: data)
                    
                    if let result = response.quoteSummary?.result?.first {
                        stockDetails = parseStockDetails(from: result)
                    } else {
                        errorMessage = "Could not parse stock details"
                    }
                } catch {
                    errorMessage = "Failed to parse response: \(error.localizedDescription)"
                }
            }
        }.resume()
    }
    
    private func parseStockDetails(from data: [String: AnyCodable]) -> StockDetails {
        var details = StockDetails()
        
        // Extract from price module
        if let priceData = data["price"]?.value as? [String: Any] {
            details.currentPrice = (priceData["regularMarketPrice"] as? [String: Any])?["raw"] as? Double ?? 0
            details.fiftyTwoWeekHigh = (priceData["fiftyTwoWeekHigh"] as? [String: Any])?["raw"] as? Double ?? 0
            details.fiftyTwoWeekLow = (priceData["fiftyTwoWeekLow"] as? [String: Any])?["raw"] as? Double ?? 0
            details.marketCap = (priceData["marketCap"] as? [String: Any])?["raw"] as? Double ?? 0
            details.volume = (priceData["volume"] as? [String: Any])?["raw"] as? Double ?? 0
        }
        
        // Extract from summaryDetail module
        if let summaryData = data["summaryDetail"]?.value as? [String: Any] {
            details.averageVolume = (summaryData["averageVolume"] as? [String: Any])?["raw"] as? Double ?? 0
            details.beta = (summaryData["beta"] as? [String: Any])?["raw"] as? Double ?? 0
            details.peRatio = (summaryData["trailingPE"] as? [String: Any])?["raw"] as? Double ?? 0
        }
        
        // Count available fields
        details.fieldsCount = data.filter { !$0.value.isEmpty }.count
        details.availableFields = Array(data.keys).sorted()
        
        return details
    }
    
    private func formatMarketCap(_ cap: Double) -> String {
        if cap >= 1_000_000_000_000 {
            return String(format: "$%.2fT", cap / 1_000_000_000_000)
        } else if cap >= 1_000_000_000 {
            return String(format: "$%.2fB", cap / 1_000_000_000)
        } else if cap >= 1_000_000 {
            return String(format: "$%.2fM", cap / 1_000_000)
        }
        return String(format: "$%.0f", cap)
    }
}

// MARK: - Data Models
struct StockResult: Identifiable, Codable {
    let symbol: String
    let shortname: String?
    let longname: String?
    let exchDisp: String?
    let typeDisp: String?
    let regularMarketPrice: Double?
    
    var id: String { symbol }
}

struct SearchResponse: Codable {
    let quotes: [StockResult]?
    let news: [String]?
    let nav: [String]?
    let lists: [String]?
    let researchReports: [String]?
    let screenerFieldResults: [String]?
}

struct StockDetails {
    var currentPrice: Double = 0
    var fiftyTwoWeekHigh: Double = 0
    var fiftyTwoWeekLow: Double = 0
    var marketCap: Double = 0
    var peRatio: Double = 0
    var volume: Double = 0
    var averageVolume: Double = 0
    var beta: Double = 0
    var fieldsCount: Int = 0
    var availableFields: [String] = []
}

struct QuoteSummaryResponse: Codable {
    let quoteSummary: QuoteSummaryResult?
}

struct QuoteSummaryResult: Codable {
    let result: [[String: AnyCodable]]?
    let error: [String: AnyCodable]?
}

// MARK: - AnyCodable for flexible JSON parsing
struct AnyCodable: Codable {
    let value: Any
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        if let intVal = try? container.decode(Int.self) {
            value = intVal
        } else if let doubleVal = try? container.decode(Double.self) {
            value = doubleVal
        } else if let stringVal = try? container.decode(String.self) {
            value = stringVal
        } else if let boolVal = try? container.decode(Bool.self) {
            value = boolVal
        } else if let arrayVal = try? container.decode([AnyCodable].self) {
            value = arrayVal
        } else if let dictVal = try? container.decode([String: AnyCodable].self) {
            value = dictVal
        } else {
            value = NSNull()
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        
        if let intVal = value as? Int {
            try container.encode(intVal)
        } else if let doubleVal = value as? Double {
            try container.encode(doubleVal)
        } else if let stringVal = value as? String {
            try container.encode(stringVal)
        } else if let boolVal = value as? Bool {
            try container.encode(boolVal)
        } else if let arrayVal = value as? [AnyCodable] {
            try container.encode(arrayVal)
        } else if let dictVal = value as? [String: AnyCodable] {
            try container.encode(dictVal)
        } else {
            try container.encodeNil()
        }
    }
    
    var isEmpty: Bool {
        return value is NSNull
    }
}

#Preview {
    ContentView()
}
