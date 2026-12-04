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

        let shiftStore = ShiftStore()
        let vm = MyShiftsViewModel(shiftStore: shiftStore, userStore: userStore, shiftService: MockShiftService())

        await vm.fetchEmployeeShifts()

        #expect(shiftStore.myShifts.count == 5)
        #expect(vm.hasLoaded)
    }
    
    /// Unit test for at vagterne ikke hentes når det fejler.
    @Test("fetchEmployeeShifts fails")
    func fetchEmployeeShiftsFails() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockEmployeeUser

        let shiftStore = ShiftStore()
        let vm = MyShiftsViewModel(shiftStore: shiftStore, userStore: userStore, shiftService: MockShiftService(error: FirestoreError.unknown))

        await vm.fetchEmployeeShifts()

        #expect(shiftStore.myShifts.isEmpty)
        #expect(!vm.hasLoaded)
    }
    
    /// Unit test for at vagterne ikke hentes når brugeren ikke er logget ind.
    @Test("fetchEmployeeShifts fails when user is not logged in")
    func fetchEmployeeShiftsFailsWhenUserIsNotLoggedIn() async {
        let shiftStore = ShiftStore()
        let vm = MyShiftsViewModel(shiftStore: shiftStore, userStore: UserStore(userService: MockUserService()), shiftService: MockShiftService())

        await vm.fetchEmployeeShifts()

        #expect(shiftStore.myShifts.isEmpty)
        #expect(!vm.hasLoaded)
    }
    
    /// Unit test for at vagterne ikke hentes når brugeren ikke har en virksomhed.
    @Test("fetchEmployeeShifts fails when user does not have company")
    func fetchEmployeeShiftsFailsWhenUserDoesNotHaveCompany() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = User(id: "employeeId", name: "John Doe", email: "johndoe@mail.com", createdAt: .now, companyId: nil, role: .employee)

        let shiftStore = ShiftStore()
        let vm = MyShiftsViewModel(shiftStore: shiftStore, userStore: userStore, shiftService: MockShiftService())

        await vm.fetchEmployeeShifts()

        #expect(shiftStore.myShifts.isEmpty)
        #expect(!vm.hasLoaded)
    }
    
    /// Unit test for at vagterne ikke hentes igen.
    @Test("fetchEmployeeShifts does not fetch again")
    func fetchEmployeeShiftsDoesNotFetchAgain() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockEmployeeUser

        let service = MockShiftService()
        let vm = MyShiftsViewModel(shiftStore: ShiftStore(), userStore: userStore, shiftService: service)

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
        let vm = MyShiftsViewModel(shiftStore: ShiftStore(), userStore: userStore, shiftService: service)

        await vm.fetchEmployeeShifts()
        await vm.refresh()

        #expect(service.fetchCount == 2)
    }
    
    /// Unit test for at vagten fjernes fra listen når afbuddet lykkes.
    @Test("callOffShift succeeds and removes the shift")
    func callOffShiftSucceedsAndRemovesTheShift() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockEmployeeUser

        let shiftStore = ShiftStore()
        let vm = MyShiftsViewModel(shiftStore: shiftStore, userStore: userStore, shiftService: MockShiftService())

        await vm.fetchEmployeeShifts()
        await vm.callOffShift(shift: .mockShift)

        #expect(vm.alert == nil)
        #expect(shiftStore.myShifts.count == 4)
    }

    /// Unit test for at vagten bliver i listen når afbuddet fejler.
    @Test("callOffShift fails and keeps the shift")
    func callOffShiftFailsAndKeepsTheShift() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockEmployeeUser

        let error = FirestoreError.unknown
        let service = MockShiftService()
        let shiftStore = ShiftStore()
        let vm = MyShiftsViewModel(shiftStore: shiftStore, userStore: userStore, shiftService: service)

        await vm.fetchEmployeeShifts()
        service.error = error
        await vm.callOffShift(shift: .mockShift)

        #expect(vm.alert == .error(error.localizedDescription))
        #expect(shiftStore.myShifts.count == 5)
    }
}
