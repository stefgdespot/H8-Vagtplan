import Foundation

@MainActor
@Observable
final class MyShiftsViewModel {
    enum AlertType: Identifiable, Hashable {
        case error(String)
        case confirmCallOff(Shift)
        
        var id: Self { self }
    }
    
    private let shiftStore: ShiftStore
    private let userStore: UserStore
    private let shiftService: ShiftServiceProtocol
    
    private(set) var loadingState: LoadingState = .loading
    private(set) var hasLoaded = false
    var alert: AlertType?
    private(set) var isLoadingShiftId: String?
    
    init(shiftStore: ShiftStore, userStore: UserStore, shiftService: ShiftServiceProtocol = ShiftService()) {
        self.shiftStore = shiftStore
        self.userStore = userStore
        self.shiftService = shiftService
    }
    
    func fetchEmployeeShifts() async {
        guard !hasLoaded else { return }
        
        guard let userId = userStore.currentUser?.id else {
            loadingState = .failed("Du er ikke logget ind. Log ind og prøv igen.")
            return
        }
        
        guard let companyId = userStore.currentUser?.companyId else {
            loadingState = .failed("Du er ikke tilmeldt en virksomhed.")
            return
        }
        
        do {
            shiftStore.myShifts = try await shiftService.fetchEmployeeShifts(companyId: companyId, userId: userId)
            loadingState = .loaded
            hasLoaded = true
        } catch {
            loadingState = .failed(error.localizedDescription)
        }
    }
    
    func callOffShift(shift: Shift) async {
        guard let companyId = userStore.currentUser?.companyId else {
            alert = .error("Du er ikke tilmeldt en virksomhed.")
            return
        }
        
        isLoadingShiftId = shift.id
        
        defer { isLoadingShiftId = nil }
        
        do {
            let calledOffShift = try await shiftService.callOffShift(companyId: companyId, shift: shift)
            shiftStore.myShifts.removeAll { $0.id == shift.id }
            
            if calledOffShift.endsAt > .now {
                shiftStore.availableShifts.append(calledOffShift)
            }
        } catch {
            alert = .error(error.localizedDescription)
        }
    }
    
    func refresh() async {
        hasLoaded = false
        await fetchEmployeeShifts()
    }
}
