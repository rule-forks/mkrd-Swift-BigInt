#if os(Windows)
    import Foundation

    func mach_absolute_time() -> UInt64 {
        DispatchTime.now().uptimeNanoseconds
    }

    struct mach_timebase_info_data_t {
        var numer: Int = 1
        var denom: Int = 1
    }

    func mach_timebase_info(_: inout mach_timebase_info_data_t) {}
#endif
