import Foundation
import FirebaseFirestore

struct Shift: Identifiable, Codable, Hashable {
    @DocumentID var id: String?
    var startsAt: Date
    var endsAt: Date
    var employeeId: String?
    var status: ShiftStatus
    var calledOffBy: String?
    
    static let mockShift = Shift(
        id: "shiftId",
        startsAt: Calendar.current.date(bySettingHour: 8, minute: 45, second: 0, of: .now.addingTimeInterval(60 * 60 * 24)) ?? .now,
        endsAt: Calendar.current.date(bySettingHour: 14, minute: 0, second: 0, of: .now.addingTimeInterval(60 * 60 * 24)) ?? .now,
        employeeId: "employeeId",
        status: .assigned
    )

    static let mockAvailableShift = Shift(
        id: "shiftId2",
        startsAt: mockShift.startsAt,
        endsAt: mockShift.endsAt,
        employeeId: "employeeId",
        status: .available
    )
    
    static let mockShifts: [Shift] = [
        mockShift,
        mockAvailableShift,
        .init(id: "shiftId3", startsAt: mockShift.startsAt, endsAt: mockShift.endsAt, employeeId: "employeeId", status: .available, calledOffBy: "employeeId"),
        .init(id: "shiftId4", startsAt: mockShift.startsAt, endsAt: mockShift.endsAt, employeeId: "employeeId", status: .assigned),
        .init(id: "shiftId5", startsAt: mockShift.startsAt, endsAt: mockShift.endsAt, employeeId: "employeeId", status: .available)
    ]
}
