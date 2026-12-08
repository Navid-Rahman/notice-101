import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Deterministic debug switches for testing Error, Empty, and Rollback states.
class DebugControls {
  DebugControls({
    this.failNextLoad = false,
    this.failNextSave = false,
    this.returnEmptyList = false,
  });

  bool failNextLoad;
  bool failNextSave;
  bool returnEmptyList;

  bool consumeFailNextLoad() {
    if (!failNextLoad) return false;
    failNextLoad = false;
    return true;
  }

  bool consumeFailNextSave() {
    if (!failNextSave) return false;
    failNextSave = false;
    return true;
  }
}

final debugControlsProvider = Provider<DebugControls>((ref) => DebugControls());
