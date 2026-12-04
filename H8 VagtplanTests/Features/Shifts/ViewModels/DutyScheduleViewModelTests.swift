import Testing
@testable import H8_Vagtplan

@MainActor
struct DutyScheduleViewModelTests {
    /// Unit test for at vagterne hentes når det lykkes.
    @Test("fetchShifts succeeds")
    func fetchShiftsLoadsShifts() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockOwnerUser
        
        let shiftStore = ShiftStore()
        let vm = DutyScheduleViewModel(shiftStore: shiftStore, userStore: userStore, shiftService: MockShiftService())
        
        await vm.fetchShifts()
        
        #expect(shiftStore.dutyScheduleShifts.count == 5)
    }
    
    /// Unit test for at vagterne ikke hentes når det fejler.
    @Test("fetchShifts fails")
    func fetchShiftsFails() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockOwnerUser

        let shiftStore = ShiftStore()
        let vm = DutyScheduleViewModel(shiftStore: shiftStore, userStore: userStore, shiftService: MockShiftService(error: FirestoreError.unknown))

        await vm.fetchShifts()

        #expect(shiftStore.dutyScheduleShifts.isEmpty)
        #expect(!vm.hasLoaded)
    }
    
    /// Unit test for at vagterne ikke hentes og fejler fordi brugeren ikke har en virksomhed.
    @Test("fetchShifts fails when user does not have company")
    func fetchShiftsFailsWhenUserDoesNotHaveCompany() async {
        let shiftStore = ShiftStore()
        let vm = DutyScheduleViewModel(shiftStore: shiftStore, userStore: UserStore(userService: MockUserService()), shiftService: MockShiftService())
        
        await vm.fetchShifts()
        
        #expect(shiftStore.dutyScheduleShifts.isEmpty)
        #expect(!vm.hasLoaded)
    }
    
    /// Unit test for at vagterne ikke hentes igen.
    @Test("fetchShifts does not fetch again")
    func fetchShiftsDoesNotFetchAgain() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockOwnerUser
        
        let service = MockShiftService()
        let vm = DutyScheduleViewModel(shiftStore: ShiftStore(), userStore: userStore, shiftService: service)
        
        await vm.fetchShifts()
        await vm.fetchShifts()
        
        #expect(service.fetchCount == 1)
    }
    
    /// Unit test for at refresh henter vagterne igen.
    @Test("refresh fetches shifts again")
    func refreshFetchesShiftsAgain() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockOwnerUser
        
        let service = MockShiftService()
        let vm = DutyScheduleViewModel(shiftStore: ShiftStore(), userStore: userStore, shiftService: service)
        
        await vm.fetchShifts()
        await vm.refresh()
        
        #expect(service.fetchCount == 2)
    }
}
