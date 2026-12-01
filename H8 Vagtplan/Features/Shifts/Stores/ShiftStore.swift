import Foundation

@MainActor
@Observable
final class ShiftStore {
    var shifts: [Shift] = []
}
