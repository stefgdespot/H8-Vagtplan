import Foundation

@MainActor
@Observable
final class DutyScheduleViewModel {
    private let shiftStore: ShiftStore
    private let userStore: UserStore
    private let shiftService: ShiftServiceProtocol
    
    private(set) var loadingState: LoadingState = .loading
    private(set) var hasLoaded = false
    
    init(shiftStore: ShiftStore, userStore: UserStore, shiftService: ShiftServiceProtocol = ShiftService()) {
        self.shiftStore = shiftStore
        self.userStore = userStore
        self.shiftService = shiftService
    }
    
    func fetchShifts() async {
        guard !hasLoaded else { return }
        
        guard let companyId = userStore.currentUser?.companyId else {
            loadingState = .failed("Du er ikke tilmeldt en virksomhed.")
            return
        }
        
        do {
            shiftStore.dutyScheduleShifts = try await shiftService.fetchShifts(companyId: companyId)
            loadingState = .loaded
            hasLoaded = true
        } catch {
            loadingState = .failed(error.localizedDescription)
        }
    }
    
    func refresh() async {
        hasLoaded = false
        await fetchShifts()
    }
}
