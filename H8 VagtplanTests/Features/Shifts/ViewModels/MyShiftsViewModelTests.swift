import Testing
import Foundation
@testable import H8_Vagtplan

@MainActor
struct MyShiftsViewModelTests {
    /// Unit test for at medarbejderens vagter hentes når det lykkes.
    @Test("fetchEmployeeShifts succeeds")
    func fetchEmployeeShiftsSucceeds() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockEmployeeUser

        let vm = MyShiftsViewModel(userStore: userStore, shiftService: MockShiftService())

        await vm.fetchEmployeeShifts()

        #expect(vm.shifts.count == 5)
        #expect(vm.hasLoaded)
    }
    
    /// Unit test for at vagterne ikke hentes når det fejler.
    @Test("fetchEmployeeShifts fails")
    func fetchEmployeeShiftsFails() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockEmployeeUser

        let vm = MyShiftsViewModel(userStore: userStore, shiftService: MockShiftService(error: FirestoreError.unknown))

        await vm.fetchEmployeeShifts()

        #expect(vm.shifts.isEmpty)
        #expect(!vm.hasLoaded)
    }
    
    /// Unit test for at vagterne ikke hentes når brugeren ikke er logget ind.
    @Test("fetchEmployeeShifts fails when user is not logged in")
    func fetchEmployeeShiftsFailsWhenUserIsNotLoggedIn() async {
        let vm = MyShiftsViewModel(userStore: UserStore(userService: MockUserService()), shiftService: MockShiftService())

        await vm.fetchEmployeeShifts()

        #expect(vm.shifts.isEmpty)
        #expect(!vm.hasLoaded)
    }
    
    /// Unit test for at vagterne ikke hentes når brugeren ikke har en virksomhed.
    @Test("fetchEmployeeShifts fails when user does not have company")
    func fetchEmployeeShiftsFailsWhenUserDoesNotHaveCompany() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = User(id: "employeeId", name: "John Doe", email: "johndoe@mail.com", createdAt: .now, companyId: nil, role: .employee)

        let vm = MyShiftsViewModel(userStore: userStore, shiftService: MockShiftService())

        await vm.fetchEmployeeShifts()

        #expect(vm.shifts.isEmpty)
        #expect(!vm.hasLoaded)
    }
    
    /// Unit test for at vagterne ikke hentes igen.
    @Test("fetchEmployeeShifts does not fetch again")
    func fetchEmployeeShiftsDoesNotFetchAgain() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockEmployeeUser

        let service = MockShiftService()
        let vm = MyShiftsViewModel(userStore: userStore, shiftService: service)

        await vm.fetchEmployeeShifts()
        await vm.fetchEmployeeShifts()

        #expect(service.fetchCount == 1)
    }
    
    /// Unit test for at refresh henter vagterne igen.
    @Test("refresh fetches employee shifts again")
    func refreshFetchesEmployeeShiftsAgain() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockEmployeeUser

        let service = MockShiftService()
        let vm = MyShiftsViewModel(userStore: userStore, shiftService: service)

        await vm.fetchEmployeeShifts()
        await vm.refresh()

        #expect(service.fetchCount == 2)
    }
    
    /// Unit test for at vagten fjernes fra listen når afbuddet lykkes.
    @Test("callOffShift succeeds and removes the shift")
    func callOffShiftSucceedsAndRemovesTheShift() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockEmployeeUser

        let vm = MyShiftsViewModel(userStore: userStore, shiftService: MockShiftService())

        await vm.fetchEmployeeShifts()
        await vm.callOffShift(shiftId: "shiftId1")

        #expect(vm.alert == nil)
        #expect(vm.shifts.count == 4)
    }

    /// Unit test for at vagten bliver i listen når afbuddet fejler.
    @Test("callOffShift fails and keeps the shift")
    func callOffShiftFailsAndKeepsTheShift() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockEmployeeUser

        let error = FirestoreError.unknown
        let service = MockShiftService()
        let vm = MyShiftsViewModel(userStore: userStore, shiftService: service)

        await vm.fetchEmployeeShifts()
        service.error = error
        await vm.callOffShift(shiftId: "shiftId1")

        #expect(vm.alert == .error(error.localizedDescription))
        #expect(vm.shifts.count == 5)
    }
}
