import Foundation

@MainActor
@Observable
final class AvailableShiftsViewModel {
    enum AlertType: Identifiable, Hashable {
        case error(String)
        case confirmTakeShift(Shift)
        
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
    
    func fetchAvailableShifts() async {
        guard !hasLoaded else { return }
        
        guard let companyId = userStore.currentUser?.companyId else {
            loadingState = .failed("Du er ikke tilmeldt en virksomhed.")
            return
        }
        
        do {
            shiftStore.availableShifts = try await shiftService.fetchAvailableShifts(companyId: companyId)
            loadingState = .loaded
            hasLoaded = true
        } catch {
            loadingState = .failed(error.localizedDescription)
        }
    }
    
    func refresh() async {
        hasLoaded = false
        await fetchAvailableShifts()
    }
    
    func takeShift(shift: Shift) async {
        guard let userId = userStore.currentUser?.id else {
            alert = .error("Du er ikke logget ind. Log ind og prøv igen.")
            return
        }
        
        guard let companyId = userStore.currentUser?.companyId else {
            alert = .error("Du er ikke tilmeldt en virksomhed.")
            return
        }
        
        isLoadingShiftId = shift.id
        
        defer { isLoadingShiftId = nil }
        
        do {
            let takenShift = try await shiftService.takeShift(companyId: companyId, shift: shift, userId: userId)
            shiftStore.availableShifts.removeAll { $0.id == shift.id }
            
            if takenShift.endsAt > .now {
                shiftStore.myShifts.append(takenShift)
            }
        } catch {
            alert = .error(error.localizedDescription)
        }
    }
}
