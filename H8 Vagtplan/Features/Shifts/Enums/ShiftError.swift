import Foundation

enum ShiftError: LocalizedError {
    case shiftNotFound
    case employeeNotFound

    var errorDescription: String? {
        switch self {
        case .shiftNotFound:
            return "Vagten findes ikke."
        case .employeeNotFound:
            return "Vagten har ingen medarbejder."
        }
    }
}
