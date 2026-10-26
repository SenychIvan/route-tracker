abstract class TrackingState {
  const TrackingState();

  String get name;

  bool get isTracking;

  bool get isPaused;

  bool get canRecordPosition;

  TrackingState start();

  TrackingState pause();

  TrackingState resume();

  TrackingState finish();
}

// =========================================================
// IDLE
// =========================================================

class IdleTrackingState extends TrackingState {
  const IdleTrackingState();

  @override
  String get name => 'idle';

  @override
  bool get isTracking => false;

  @override
  bool get isPaused => false;

  @override
  bool get canRecordPosition => false;

  @override
  TrackingState start() {
    return const RecordingTrackingState();
  }

  @override
  TrackingState pause() {
    return this;
  }

  @override
  TrackingState resume() {
    return this;
  }

  @override
  TrackingState finish() {
    return this;
  }
}

// =========================================================
// RECORDING
// =========================================================

class RecordingTrackingState extends TrackingState {
  const RecordingTrackingState();

  @override
  String get name => 'recording';

  @override
  bool get isTracking => true;

  @override
  bool get isPaused => false;

  @override
  bool get canRecordPosition => true;

  @override
  TrackingState start() {
    return this;
  }

  @override
  TrackingState pause() {
    return const PausedTrackingState();
  }

  @override
  TrackingState resume() {
    return this;
  }

  @override
  TrackingState finish() {
    return const IdleTrackingState();
  }
}

// =========================================================
// PAUSED
// =========================================================

class PausedTrackingState extends TrackingState {
  const PausedTrackingState();

  @override
  String get name => 'paused';

  @override
  bool get isTracking => true;

  @override
  bool get isPaused => true;

  @override
  bool get canRecordPosition => false;

  @override
  TrackingState start() {
    return this;
  }

  @override
  TrackingState pause() {
    return this;
  }

  @override
  TrackingState resume() {
    return const RecordingTrackingState();
  }

  @override
  TrackingState finish() {
    return const IdleTrackingState();
  }
}
