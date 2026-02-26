import Foundation

#if canImport(Apollo)
import Apollo
#endif

final class ApolloClientProvider {
    static let shared = ApolloClientProvider()

    #if canImport(Apollo)
    let client: ApolloClient
    #else
    let client: Void
    #endif

    private init() {
        #if canImport(Apollo)
        let store = ApolloStore()
        let cache = InMemoryNormalizedCache()
        let url = URL(string: "https://example.com/graphql")!
        let transport = RequestChainNetworkTransport(
            interceptorProvider: DefaultInterceptorProvider(store: store),
            endpointURL: url
        )
        self.client = ApolloClient(networkTransport: transport, store: store)
        #else
        self.client = ()
        #endif
    }
}
