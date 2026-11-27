import type { RizKharjRootState } from '../types';
import { getInitialState } from '../constants/defaults';

export const LS_KEY = 'dakhlokharj.v1';
export const LS_BAK = 'dakhlokharj.v1.bak';

export function loadStateFromStorage(): RizKharjRootState {
  try {
    const raw = localStorage.getItem(LS_KEY);
    if (raw) {
      const parsed = JSON.parse(raw);
      if (parsed && parsed.meta && parsed.tx) {
        return parsed;
      }
    }
  } catch (err) {
    console.error('Failed to load primary state, attempting backup restore:', err);
  }

  // Fallback to Shadow Backup if main read fails or empty
  try {
    const bak = localStorage.getItem(LS_BAK);
    if (bak) {
      const parsed = JSON.parse(bak);
      if (parsed && parsed.meta && parsed.tx) {
        return parsed;
      }
    }
  } catch (err) {
    console.error('Failed to load backup state:', err);
  }

  // Return fresh seeded state
  const fresh = getInitialState();
  saveStateToStorage(fresh);
  return fresh;
}

export function saveStateToStorage(state: RizKharjRootState): boolean {
  try {
    const json = JSON.stringify(state);
    
    // Safety check: before overwriting, park current value in shadow backup
    const prev = localStorage.getItem(LS_KEY);
    if (prev && prev.length > 50) {
      localStorage.setItem(LS_BAK, prev);
    }

    localStorage.setItem(LS_KEY, json);
    return true;
  } catch (err) {
    console.error('LocalStorage save error:', err);
    return false;
  }
}
