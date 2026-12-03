const key = 'coffee-review.playback-metrics';

export function readPlaybackMetrics() {
  try {
    const records = JSON.parse(localStorage.getItem(key) || '[]');
    return Array.isArray(records) ? records : [];
  } catch {
    return [];
  }
}

export function measureFirstFrame(device) {
  const time = Date.now();
  const begin = performance.now();
  let recorded = false;
  return () => {
    if (recorded) return;
    recorded = true;
    const metrics = [{ device, time, ms: Math.round(performance.now() - begin) }, ...readPlaybackMetrics()].slice(0, 250);
    try {
      localStorage.setItem(key, JSON.stringify(metrics));
      window.dispatchEvent(new Event('coffee-playback-recorded'));
    } catch {
      // Playback still works when browser storage is disabled or full.
    }
  };
}
