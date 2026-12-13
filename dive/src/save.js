// Only project known fields into the game. Ignore damaged saves and values
// written by other versions. No player names or account IDs are needed.
export function readSave(storage, prefKey, saveKey, districts, species, pref) {
  const settings = JSON.parse(storage.getItem(prefKey)) ?? {};
  const data = JSON.parse(storage.getItem(saveKey)) ?? {};
  for (const k of ['audio', 'bob', 'auto']) {
    if (typeof settings[k] === 'boolean') pref[k] = settings[k];
  }
  if ([0.6, 0.8, 1].includes(settings.scale)) pref.scale = settings.scale;
  const n = settings.sensitivity;
  if (Number.isFinite(n) && n >= 0.25 && n <= 2.5) pref.sensitivity = n;
  const result = { unlocked: 0, records: {}, logs: {}, species: {} };
  if (Number.isInteger(data.unlocked))
    result.unlocked = Math.max(0, Math.min(districts.length - 1, data.unlocked));
  for (const [i, district] of districts.entries()) {
    const record = data.records?.[i];
    if (Number.isInteger(record?.saved) && record.saved >= 0 && record.saved <= district.homes.length)
      result.records[i] = {
        saved: record.saved,
        time: Number.isSafeInteger(record.time) ? record.time : 0,
      };
    if (data.logs?.[i] === true) result.logs[i] = true;
  }
  for (const name of species) if (data.species?.[name] === true) result.species[name] = true;
  return result;
}
