import Foundation

@MainActor
@Observable
final class MyShiftsViewModel {
    enum AlertType: Identifiable, Hashable {
        case error(String)
        case confirmCallOff(String?)
        
        var id: Self { self }
    }
    
    private let userStore: UserStore
    private let shiftService: ShiftServiceProtocol
    
    private(set) var shifts: [Shift] = []
    private(set) var loadingState: LoadingState = .loading
    private(set) var hasLoaded = false
    var alert: AlertType?
    private(set) var isLoading = false
    
    init(userStore: UserStore, shiftService: ShiftServiceProtocol = ShiftService()) {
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
        
        isLoading = true
        
        defer { isLoading = false }
        
        do {
            shifts = try await shiftService.fetchEmployeeShifts(companyId: companyId, userId: userId)
            loadingState = .loaded
            hasLoaded = true
        } catch {
            loadingState = .failed(error.localizedDescription)
        }
    }
    
    func callOffShift(shiftId: String?) async {
        guard let companyId = userStore.currentUser?.companyId else {
            alert = .error("Du er ikke tilmeldt en virksomhed.")
            return
        }
        
        guard let shiftId else {
            alert = .error("Vagten findes ikke.")
            return
        }
        
        do {
            try await shiftService.callOffShift(companyId: companyId, shiftId: shiftId)
            shifts.removeAll(where: { $0.id == shiftId })
        } catch {
            alert = .error(error.localizedDescription)
        }
    }
    
    func refresh() async {
        hasLoaded = false
        await fetchEmployeeShifts()
    }
}
