import Foundation
import FirebaseFirestore

struct Shift: Identifiable, Codable, Hashable {
    @DocumentID var id: String?
    var startsAt: Date
    var endsAt: Date
    var employeeId: String?
    var status: ShiftStatus
    let calledOffBy: String?
    
    static let mockShift = Shift(
        id: "shiftId",
        startsAt: Calendar.current.date(bySettingHour: 8, minute: 45, second: 0, of: .now) ?? .now,
        endsAt: Calendar.current.date(bySettingHour: 14, minute: 0, second: 0, of: .now) ?? .now,
        employeeId: "employeeId",
        status: .assigned,
        calledOffBy: nil
    )
    
    static let mockShifts: [Shift] = [
        .init(id: "shiftId1", startsAt: mockShift.startsAt, endsAt: mockShift.endsAt, employeeId: "employeeId", status: .assigned, calledOffBy: nil),
        .init(id: "shiftId2", startsAt: mockShift.startsAt, endsAt: mockShift.endsAt, employeeId: "employeeId", status: .available, calledOffBy: nil),
        .init(id: "shiftId3", startsAt: mockShift.startsAt, endsAt: mockShift.endsAt, employeeId: "employeeId", status: .available, calledOffBy: "employeeId"),
        .init(id: "shiftId4", startsAt: mockShift.startsAt, endsAt: mockShift.endsAt, employeeId: "employeeId", status: .assigned, calledOffBy: nil),
        .init(id: "shiftId5", startsAt: mockShift.startsAt, endsAt: mockShift.endsAt, employeeId: "employeeId", status: .available, calledOffBy: nil)
    ]
}
