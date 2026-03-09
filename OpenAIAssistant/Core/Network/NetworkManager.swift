//
//  NetworkManager.swift
//  OpenAIAssistant
//
//  Created by Braintech on 09/03/26.
//

import Foundation


enum APIError: LocalizedError {
    case invalidURL
    case noAPIKey
    case decodingFailed
    case serverError(Int)
    case rateLimited
    case networkError(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:       return "Invalid URL"
        case .noAPIKey:         return "No API key configured"
        case .decodingFailed:   return "Failed to decode response"
        case .serverError(let code): return "Server error: \(code)"
        case .rateLimited:      return "Rate limited — wait a moment"
        case .networkError(let e): return e.localizedDescription
        }
    }
}

final class NetworkManager {
    static let shared = NetworkManager()
    private init() {}
    
    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        return URLSession(configuration: config)
    }()
    
    func request<T: Decodable>(
        url: URL,
        method: String = "POST",
        headers: [String: String],
        body: Encodable
    ) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.allHTTPHeaderFields = headers
        request.httpBody = try JSONEncoder().encode(body)
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.networkError(URLError(.badServerResponse))
            }
            
            switch httpResponse.statusCode {
            case 200...299: break
            case 429: throw APIError.rateLimited
            default: throw APIError.serverError(httpResponse.statusCode)
            }
            
            return try JSONDecoder().decode(T.self, from: data)
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }
}
