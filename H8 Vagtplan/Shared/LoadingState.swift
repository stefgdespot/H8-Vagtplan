import Foundation

enum LoadingState: Equatable {
    case loading
    case loaded
    case failed(String)
}
