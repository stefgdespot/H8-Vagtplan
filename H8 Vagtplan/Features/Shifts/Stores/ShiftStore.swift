import Foundation

@MainActor
@Observable
final class ShiftStore {
    var dutyScheduleShifts: [Shift] = []
}
