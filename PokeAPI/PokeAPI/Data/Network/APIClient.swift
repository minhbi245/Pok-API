import Foundation
import Combine

/// Generic Combine-based HTTP client for PokeAPI
final class APIClient {

    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
    }

    /// Fetch and decode a Decodable type from an API endpoint
    func request<T: Decodable>(endpoint: APIEndpoint) -> AnyPublisher<T, APIError> {
        guard let url = endpoint.url else {
            return Fail(error: APIError.invalidURL).eraseToAnyPublisher()
        }
        return request(url: url)
    }

    /// Fetch and decode from a raw URL (for following paginated links)
    func request<T: Decodable>(url: URL) -> AnyPublisher<T, APIError> {
        session.dataTaskPublisher(for: url)
            .tryMap { data, response in
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw APIError.networkError(URLError(.badServerResponse))
                }
                guard (200...299).contains(httpResponse.statusCode) else {
                    if httpResponse.statusCode == 404 {
                        throw APIError.notFound
                    }
                    throw APIError.serverError(httpResponse.statusCode)
                }
                return data
            }
            .decode(type: T.self, decoder: decoder)
            .mapError { error in
                if let apiError = error as? APIError {
                    return apiError
                }
                if error is DecodingError {
                    return .decodingError(error)
                }
                return .networkError(error)
            }
            .eraseToAnyPublisher()
    }
}
