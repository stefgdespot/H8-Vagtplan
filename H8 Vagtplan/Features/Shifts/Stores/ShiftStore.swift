import Foundation

@MainActor
@Observable
final class ShiftStore {
    var dutyScheduleShifts: [Shift] = []
    var myShifts: [Shift] = []
    var availableShifts: [Shift] = []
}
