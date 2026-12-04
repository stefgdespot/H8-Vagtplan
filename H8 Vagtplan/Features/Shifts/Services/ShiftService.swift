import Foundation
import FirebaseFirestore

/// Står for at oprette vagter, redigere vagter, slette vagter, hente vagter (Vagtplan (chef), medarbejderens vagter, ledige vagter), tage vagt og melde afbud for virksomheden med Firebase Firestore.
nonisolated final class ShiftService: ShiftServiceProtocol {
    
    /// Henter vagter fra en virksomhed.
    func fetchShifts(companyId: String) async throws -> [Shift] {
        do {
            let snapshot = try await Firestore.firestore()
                .collection("companies")
                .document(companyId)
                .collection("shifts")
                .whereField("endsAt", isGreaterThan: Date.now)
                .getDocuments()
            
            // Prøver at lave Firestore data om til Shift modellen, hvis det fejler, så fejler hele kaldet.
            return try snapshot.documents.map { document in
                try document.data(as: Shift.self)
            }
        } catch {
            throw FirestoreError(error: error)
        }
    }
    
    func fetchEmployeeShifts(companyId: String, userId: String) async throws -> [Shift] {
        do {
            let snapshot = try await Firestore.firestore()
                .collection("companies")
                .document(companyId)
                .collection("shifts")
                .whereField("employeeId", isEqualTo: userId)
                .whereField("status", isEqualTo: ShiftStatus.assigned.rawValue)
                .whereField("endsAt", isGreaterThan: Date.now)
                .getDocuments()
            
            return try snapshot.documents.map { document in
                try document.data(as: Shift.self)
            }
        } catch {
            throw FirestoreError(error: error)
        }
    }
    
    func fetchAvailableShifts(companyId: String) async throws -> [Shift] {
        do {
            let snapshot = try await Firestore.firestore()
                .collection("companies")
                .document(companyId)
                .collection("shifts")
                .whereField("status", isEqualTo: ShiftStatus.available.rawValue)
                .whereField("endsAt", isGreaterThan: Date.now)
                .getDocuments()
            
            return try snapshot.documents.map { document in
                try document.data(as: Shift.self)
            }
        } catch {
            throw FirestoreError(error: error)
        }
    }

    /// Gemmer vagten som et dokument i virksomhedens shifts subcollection.
    func createShift(companyId: String, shift: Shift) async throws {
        do {
            let data = try Firestore.Encoder().encode(shift)
            
            try await Firestore.firestore().collection("companies").document(companyId).collection("shifts").addDocument(data: data)
        } catch {
            throw FirestoreError(error: error)
        }
    }
    
    /// Redigere en vagt.
    func editShift(companyId: String, shift: Shift) async throws {
        guard let shiftId = shift.id else {
            throw ShiftError.shiftNotFound
        }
        
        do {
            var data = try Firestore.Encoder().encode(shift)
            
            // nil kommer ikke med når vagten encodes, så feltet slettes.
            if shift.calledOffBy == nil {
                // Sætter på den encodede data at calledOffBy skal fjernes når vi updater data.
                data["calledOffBy"] = FieldValue.delete()
            }
            
            if shift.employeeId == nil {
                data["employeeId"] = FieldValue.delete()
            }
            
            try await Firestore.firestore().collection("companies").document(companyId).collection("shifts").document(shiftId).updateData(data)
        } catch {
            throw FirestoreError(error: error)
        }
    }
    
    /// Sletter vagt fra databasen.
    func deleteShift(companyId: String, shift: Shift) async throws {
        guard let shiftId = shift.id else {
            throw FirestoreError.unknown
        }
        
        do {
            try await Firestore.firestore().collection("companies").document(companyId).collection("shifts").document(shiftId).delete()
        } catch {
            throw FirestoreError(error: error)
        }
    }
    
    /// Melde afbud på sin vagt så den bliver ledig igen.
    func callOffShift(companyId: String, shift: Shift) async throws -> Shift {
        guard let shiftId = shift.id else {
            throw ShiftError.shiftNotFound
        }
        
        guard let employeeId = shift.employeeId else {
            throw ShiftError.employeeNotFound
        }
        
        do {
            try await Firestore.firestore().collection("companies").document(companyId).collection("shifts").document(shiftId).updateData([
                "status": ShiftStatus.available.rawValue,
                "employeeId": FieldValue.delete(),
                "calledOffBy": employeeId
            ])
        } catch {
            throw FirestoreError(error: error)
        }
        
        var calledOffShift = shift
        calledOffShift.status = .available
        calledOffShift.employeeId = nil
        calledOffShift.calledOffBy = employeeId
        return calledOffShift
    }
    
    /// Tage en vagt
    func takeShift(companyId: String, shift: Shift, userId: String) async throws -> Shift {
        guard let shiftId = shift.id else {
            throw ShiftError.shiftNotFound
        }
        
        do {
            try await Firestore.firestore().collection("companies").document(companyId).collection("shifts").document(shiftId).updateData([
                "status": ShiftStatus.assigned.rawValue,
                "employeeId": userId
            ])
        } catch {
            throw FirestoreError(error: error)
        }
        
        var takenShift = shift
        takenShift.status = .assigned
        takenShift.employeeId = userId
        return takenShift
    }
}
