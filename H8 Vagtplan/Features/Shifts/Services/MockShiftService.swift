import Foundation

nonisolated final class MockShiftService: ShiftServiceProtocol {
    var error: Error?
    var shift: Shift?
    var fetchCount = 0
    
    init(error: Error? = nil) {
        self.error = error
    }
    
    func fetchShifts(companyId: String) async throws -> [Shift] {
        fetchCount += 1
        
        if let error {
            throw error
        }
        
        return Shift.mockShifts.filter { $0.endsAt > .now }
    }
    
    func fetchEmployeeShifts(companyId: String, userId: String) async throws -> [Shift] {
        fetchCount += 1
        
        if let error {
            throw error
        }
        
        return Shift.mockShifts.filter { $0.endsAt > .now }
    }
    
    func fetchAvailableShifts(companyId: String) async throws -> [Shift] {
        fetchCount += 1
        
        if let error {
            throw error
        }
        
        // Filtrerer kun på mockShifts som er available.
        return Shift.mockShifts.filter { $0.status == .available }
    }
    
    func createShift(companyId: String, shift: Shift) async throws {
        if let error {
            throw error
        }
        
        self.shift = shift
    }
    
    func editShift(companyId: String, shift: Shift) async throws {
        if let error {
            throw error
        }
        
        self.shift = shift
    }
    
    func deleteShift(companyId: String, shift: Shift) async throws {
        if let error {
            throw error
        }
    }
    
    func callOffShift(companyId: String, shift: Shift) async throws -> Shift {
        if let error {
            throw error
        }
        
        guard let employeeId = shift.employeeId else {
            throw ShiftError.employeeNotFound
        }
        
        var calledOffShift = shift
        calledOffShift.status = .available
        calledOffShift.employeeId = nil
        calledOffShift.calledOffBy = employeeId
        return calledOffShift
    }
    
    func takeShift(companyId: String, shift: Shift, userId: String) async throws -> Shift {
        if let error {
            throw error
        }
        
        var takenShift = shift
        takenShift.status = .assigned
        takenShift.employeeId = userId
        return takenShift
    }
}
