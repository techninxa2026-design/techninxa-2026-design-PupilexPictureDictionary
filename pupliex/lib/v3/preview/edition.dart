import 'package:flutter/foundation.dart' show kDebugMode, kProfileMode;

/// A single pinned dictionary can be packaged for offline device testing.
/// Never enable the file picker, grading or a production trust path this way.
const offlineIndexHash = String.fromEnvironment('PUPILEX_OFFLINE_INDEX');
const bundledStudy =
    (kDebugMode || kProfileMode) &&
    offlineIndexHash != '' &&
    !bool.fromEnvironment('PUPILEX_DEVICE_TEST') &&
    !bool.fromEnvironment('PUPILEX_COURSE_ONLY') &&
    !bool.fromEnvironment('PUPILEX_REQUIRE_REVIEWED_2D') &&
    String.fromEnvironment('PUPILEX_COURSE_KEY_ID') == '' &&
    String.fromEnvironment('PUPILEX_COURSE_PUBLIC_KEY') == '' &&
    String.fromEnvironment('PUPILEX_CONTENT_KEY_ID') == '' &&
    String.fromEnvironment('PUPILEX_CONTENT_PUBLIC_KEY') == '';

const studyPreviewAllowed = kDebugMode || bundledStudy;
