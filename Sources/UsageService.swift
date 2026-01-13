import Foundation

struct UsageResponse: Codable {
    let daily: [DailyUsage]?
    let totals: UsageTotals
}

struct DailyUsage: Codable {
    let date: String
    let totalCost: Double
    let modelBreakdowns: [ModelBreakdown]?
}

struct UsageTotals: Codable {
    let totalCost: Double
}

struct ModelBreakdown: Codable {
    let modelName: String
    let cost: Double
}

struct Usage {
    let totalCost: Double
    let modelBreakdowns: [ModelBreakdown]
}

class UsageService {
    private let ccusagePath: String

    init() {
        // Try common paths for ccusage
        let possiblePaths = [
            "/opt/homebrew/bin/ccusage",
            "/usr/local/bin/ccusage",
            "/usr/bin/ccusage"
        ]

        self.ccusagePath = possiblePaths.first { FileManager.default.fileExists(atPath: $0) }
            ?? "/opt/homebrew/bin/ccusage"
    }

    func fetchTodayUsage(completion: @escaping (Result<Usage, Error>) -> Void) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyyMMdd"
        let today = dateFormatter.string(from: Date())

        let process = Process()
        let pipe = Pipe()

        process.executableURL = URL(fileURLWithPath: ccusagePath)
        process.arguments = ["--json", "--since", today]
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice

        do {
            try process.run()

            process.terminationHandler = { _ in
                let data = pipe.fileHandleForReading.readDataToEndOfFile()

                do {
                    let response = try JSONDecoder().decode(UsageResponse.self, from: data)

                    // Get breakdowns from daily data or use empty array
                    let breakdowns = response.daily?.first?.modelBreakdowns ?? []

                    let usage = Usage(
                        totalCost: response.totals.totalCost,
                        modelBreakdowns: breakdowns
                    )

                    completion(.success(usage))
                } catch {
                    // If no data for today, return zero
                    if data.isEmpty {
                        completion(.success(Usage(totalCost: 0, modelBreakdowns: [])))
                    } else {
                        completion(.failure(error))
                    }
                }
            }
        } catch {
            completion(.failure(error))
        }
    }
}
