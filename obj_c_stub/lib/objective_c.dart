/// Stub implementation of package:objective_c for Android builds.
///
/// The real objective_c package provides FFI bindings for Objective-C
/// interop on Apple platforms. On Android it is not needed, but Flutter
/// still attempts to compile its native asset hooks, which fails on
/// Windows when the Flutter SDK path contains spaces.
///
/// This stub provides an empty API so that packages which reference
/// objective_c (e.g. shared_preferences_foundation on iOS/macOS) can
/// compile without native asset hooks.
library objective_c;

/// No-op placeholder. On Android there is no Objective-C runtime.
class ObjC {}
