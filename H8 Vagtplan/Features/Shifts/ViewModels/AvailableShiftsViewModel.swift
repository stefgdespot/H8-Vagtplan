import Foundation

@MainActor
@Observable
final class AvailableShiftsViewModel {
    private let userStore: UserStore
    private let shiftService: ShiftServiceProtocol
    
    var shifts: [Shift] = []
    private(set) var loadingState: LoadingState = .loading
    private(set) var hasLoaded = false
    
    init(userStore: UserStore, shiftService: ShiftServiceProtocol = ShiftService()) {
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
            shifts = try await shiftService.fetchAvailableShifts(companyId: companyId)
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
}
