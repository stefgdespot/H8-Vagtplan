import Testing
import Foundation
@testable import H8_Vagtplan

@MainActor
struct AvailableShiftsViewModelTests {
    /// Unit test for at ledige vagter hentes når det lykkes.
    @Test("fetchAvailableShifts succeeds")
    func fetchAvailableShiftsSucceeds() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockEmployeeUser

        let shiftStore = ShiftStore()
        let vm = AvailableShiftsViewModel(shiftStore: shiftStore, userStore: userStore, shiftService: MockShiftService())

        await vm.fetchAvailableShifts()

        #expect(shiftStore.availableShifts.count == 3)
        #expect(vm.hasLoaded)
    }
    
    /// Unit test for at vagterne ikke hentes når det fejler.
    @Test("fetchAvailableShifts fails")
    func fetchAvailableShiftsFails() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockEmployeeUser

        let shiftStore = ShiftStore()
        let vm = AvailableShiftsViewModel(shiftStore: shiftStore, userStore: userStore, shiftService: MockShiftService(error: FirestoreError.unknown))

        await vm.fetchAvailableShifts()

        #expect(shiftStore.availableShifts.isEmpty)
        #expect(!vm.hasLoaded)
    }
    
    /// Unit test for at ledige vagter ikke hentes når brugeren ikke er logget ind.
    @Test("fetchAvailableShifts fails when user is not logged in")
    func fetchAvailableShiftsFailsWhenUserIsNotLoggedIn() async {
        let shiftStore = ShiftStore()
        let vm = AvailableShiftsViewModel(shiftStore: shiftStore, userStore: UserStore(userService: MockUserService()), shiftService: MockShiftService())

        await vm.fetchAvailableShifts()

        #expect(shiftStore.availableShifts.isEmpty)
        #expect(!vm.hasLoaded)
    }
    
    /// Unit test for at ledige vagter ikke hentes når brugeren ikke har en virksomhed.
    @Test("fetchAvailableShifts fails when user does not have company")
    func fetchAvailableShiftsFailsWhenUserDoesNotHaveCompany() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = User(id: "employeeId", name: "John Doe", email: "johndoe@mail.com", createdAt: .now, companyId: nil, role: .employee)

        let shiftStore = ShiftStore()
        let vm = AvailableShiftsViewModel(shiftStore: shiftStore, userStore: userStore, shiftService: MockShiftService())

        await vm.fetchAvailableShifts()

        #expect(shiftStore.availableShifts.isEmpty)
        #expect(!vm.hasLoaded)
    }
    
    /// Unit test for at ledige vagter ikke hentes igen.
    @Test("fetchAvailableShifts does not fetch again")
    func fetchAvailableShiftsDoesNotFetchAgain() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockEmployeeUser

        let service = MockShiftService()
        let vm = AvailableShiftsViewModel(shiftStore: ShiftStore(), userStore: userStore, shiftService: service)

        await vm.fetchAvailableShifts()
        await vm.fetchAvailableShifts()

        #expect(service.fetchCount == 1)
    }
    
    /// Unit test for at refresh henter ledige vagter igen.
    @Test("refresh fetches available shifts again")
    func refreshFetchesAvailableShiftsAgain() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockEmployeeUser

        let service = MockShiftService()
        let vm = AvailableShiftsViewModel(shiftStore: ShiftStore(), userStore: userStore, shiftService: service)

        await vm.fetchAvailableShifts()
        await vm.refresh()

        #expect(service.fetchCount == 2)
    }
}
