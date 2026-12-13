// Use sustained frame intervals, ignoring pauses, loading and resize events.
// A longer recovery window prevents the image from pulsing in a busy street.
export function qualityBudget() {
  const steps = [0.5, 0.58, 0.66, 0.74, 0.82, 0.91, 1];
  let level = steps.length - 1,
    seconds = 0,
    count = 0,
    late = 0,
    stable = 0;
  function clear() {
    seconds = count = late = stable = 0;
  }
  return {
    get scale() {
      return steps[level];
    },
    clear,
    sample(dt) {
      if (dt <= 0) return false;
      seconds += Math.min(dt, 0.065);
      count++;
      if (dt > 0.021) late++;
      if (seconds < (level === steps.length - 1 ? 0.62 : 1.05)) return false;
      const mean = seconds / count,
        fraction = late / count;
      seconds = count = late = 0;
      const previous = level;
      if (mean > 0.0205 || fraction > 0.34) {
        stable = 0;
        // Preserve fine lines at 720p unless throughput falls below 40 FPS.
        const floor = mean < 0.025 ? 0.66 : 0.5;
        const budget = Math.max(floor, steps[level] * Math.sqrt(0.0168 / Math.max(0.02, mean)));
        while (level > 0 && steps[level] > budget + 0.025) level--;
      } else if (mean < 0.0175 && fraction < 0.035) {
        if (++stable >= 14 && level < steps.length - 1) {
          level++;
          stable = 0;
        }
      } else stable = 0;
      return previous !== level;
    },
  };
}
