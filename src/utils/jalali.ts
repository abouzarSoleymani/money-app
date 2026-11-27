import * as jalaali from 'jalaali-js';

export function isLeapJalaliYear(jy: number): boolean {
  return jalaali.isLeapJalaaliYear(jy);
}

export function jalaliMonthLength(jy: number, jm: number): number {
  return jalaali.jalaaliMonthLength(jy, jm);
}

export function toJalaali(gy: number, gm: number, gd: number) {
  return jalaali.toJalaali(gy, gm, gd);
}

export function toGregorian(jy: number, jm: number, jd: number) {
  return jalaali.toGregorian(jy, jm, jd);
}

export const JALALI_MONTH_NAMES_FA = [
  'فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور',
  'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند'
];

export const JALALI_MONTH_NAMES_EN = [
  'Farvardin', 'Ordibehesht', 'Khordad', 'Tir', 'Mordad', 'Shahrivar',
  'Mehr', 'Aban', 'Azar', 'Dey', 'Bahman', 'Esfand'
];

export const GREGORIAN_MONTH_NAMES_FA = [
  'ژانویه', 'فوریه', 'مارس', 'آوریل', 'مه', 'ژوئن',
  'ژوئیه', 'اوت', 'سپتامبر', 'اکتبر', 'نوامبر', 'دسامبر'
];

export const GREGORIAN_MONTH_NAMES_EN = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December'
];

export const PERSIAN_WEEKDAYS = [
  'یکشنبه', 'دوشنبه', 'سه‌شنبه', 'چهارشنبه', 'پنج‌شنبه', 'جمعه', 'شنبه'
];

export const ENGLISH_WEEKDAYS = [
  'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'
];

export function pad2(n: number): string {
  return n < 10 ? '0' + n : String(n);
}

export function toLatinDigits(str: string): string {
  return str.replace(/[۰-۹]/g, d => String('۰۱۲۳۴۵۶۷۸۹'.indexOf(d)))
            .replace(/[٠-٩]/g, d => String('٠١٢٣٤٥٦٧٨٩'.indexOf(d)));
}

export function toPersianDigits(n: number | string): string {
  const str = String(n);
  return str.replace(/[0-9]/g, d => '۰۱۲۳۴۵۶۷۸۹'[parseInt(d, 10)]);
}

export function todayISO(): string {
  const d = new Date();
  return `${d.getFullYear()}-${pad2(d.getMonth() + 1)}-${pad2(d.getDate())}`;
}

export function dateToParts(iso: string) {
  const [y, m, d] = iso.split('-').map(Number);
  return { y, m, d };
}

export function isoToJalali(iso: string) {
  const { y, m, d } = dateToParts(iso);
  const j = toJalaali(y, m, d);
  return { y: j.jy, m: j.jm, d: j.jd };
}

export function jalaliToISO(jy: number, jm: number, jd: number): string {
  const g = toGregorian(jy, jm, jd);
  return `${g.gy}-${pad2(g.gm)}-${pad2(g.gd)}`;
}

export function formatDisplayDate(iso: string, isJalali: boolean = true, isFa: boolean = true): string {
  if (isJalali) {
    const j = isoToJalali(iso);
    const mName = isFa ? JALALI_MONTH_NAMES_FA[j.m - 1] : JALALI_MONTH_NAMES_EN[j.m - 1];
    return isFa
      ? `${toPersianDigits(j.d)} ${mName} ${toPersianDigits(j.y)}`
      : `${j.d} ${mName} ${j.y}`;
  } else {
    const { y, m, d } = dateToParts(iso);
    const mName = isFa ? GREGORIAN_MONTH_NAMES_FA[m - 1] : GREGORIAN_MONTH_NAMES_EN[m - 1];
    return `${d} ${mName} ${y}`;
  }
}

export function formatHeaderDate(isJalali: boolean = true, isFa: boolean = true): string {
  const now = new Date();
  const weekday = isFa ? PERSIAN_WEEKDAYS[now.getDay()] : ENGLISH_WEEKDAYS[now.getDay()];
  if (isJalali) {
    const j = toJalaali(now.getFullYear(), now.getMonth() + 1, now.getDate());
    const mName = isFa ? JALALI_MONTH_NAMES_FA[j.jm - 1] : JALALI_MONTH_NAMES_EN[j.jm - 1];
    return isFa
      ? `${weekday} ${toPersianDigits(j.jd)} ${mName}`
      : `${weekday}, ${j.jd} ${mName}`;
  } else {
    const mName = isFa ? GREGORIAN_MONTH_NAMES_FA[now.getMonth()] : GREGORIAN_MONTH_NAMES_EN[now.getMonth()];
    return isFa
      ? `${weekday} ${now.getDate()} ${mName}`
      : `${weekday}, ${mName} ${now.getDate()}`;
  }
}

export function getMonthRange(year: number, month: number, isJalali: boolean = true) {
  if (isJalali) {
    const len = jalaliMonthLength(year, month);
    return {
      from: jalaliToISO(year, month, 1),
      to: jalaliToISO(year, month, len)
    };
  } else {
    const len = new Date(year, month, 0).getDate();
    return {
      from: `${year}-${pad2(month)}-01`,
      to: `${year}-${pad2(month)}-${pad2(len)}`
    };
  }
}

export function getCurrentYearMonth(isJalali: boolean = true) {
  const now = new Date();
  if (isJalali) {
    const j = toJalaali(now.getFullYear(), now.getMonth() + 1, now.getDate());
    return { y: j.jy, m: j.jm };
  } else {
    return { y: now.getFullYear(), m: now.getMonth() + 1 };
  }
}

export function addMonths(year: number, month: number, delta: number) {
  const total = year * 12 + (month - 1) + delta;
  return {
    y: Math.floor(total / 12),
    m: (total % 12) + 1
  };
}

export function getCurrentDay(isJalali: boolean = true): number {
  const now = new Date();
  if (isJalali) {
    const j = toJalaali(now.getFullYear(), now.getMonth() + 1, now.getDate());
    return j.jd;
  } else {
    return now.getDate();
  }
}

export interface MonthCalendarGrid {
  len: number;
  firstWeekdayIndex: number; // 0 for شنبه (ش) to 6 for جمعه (ج)
}

export function getJalaliMonthCalendar(jy: number, jm: number): MonthCalendarGrid {
  const len = jalaliMonthLength(jy, jm);
  const g = toGregorian(jy, jm, 1);
  const d = new Date(g.gy, g.gm - 1, g.gd);
  const gDay = d.getDay();
  // Map Gregorian day of week (0=Sun..6=Sat) to Persian (0=Sat..6=Fri)
  const firstWeekdayIndex = (gDay + 1) % 7;
  return { len, firstWeekdayIndex };
}

export function getMonthCalendarGrid(year: number, month: number, isJalali: boolean = true): MonthCalendarGrid {
  if (isJalali) {
    return getJalaliMonthCalendar(year, month);
  } else {
    const len = new Date(year, month, 0).getDate();
    const d = new Date(year, month - 1, 1);
    const firstWeekdayIndex = d.getDay(); // 0=Sun..6=Sat
    return { len, firstWeekdayIndex };
  }
}

export interface JalaliMonthInfo {
  days_count: number;
  month_name: string;
  season: 'SPRING' | 'SUMMER' | 'AUTUMN' | 'WINTER';
}

export function getJalaliMonthInfo(jy: number, jm: number): JalaliMonthInfo {
  if (jm < 1 || jm > 12) {
    throw new Error('Month must be between 1 and 12');
  }
  const days_count = jalaliMonthLength(jy, jm);
  const month_name = JALALI_MONTH_NAMES_FA[jm - 1];
  let season: 'SPRING' | 'SUMMER' | 'AUTUMN' | 'WINTER';
  if (jm >= 1 && jm <= 3) season = 'SPRING';
  else if (jm >= 4 && jm <= 6) season = 'SUMMER';
  else if (jm >= 7 && jm <= 9) season = 'AUTUMN';
  else season = 'WINTER';

  return { days_count, month_name, season };
}

/**
 * Adds deltaDays to an ISO date (YYYY-MM-DD) in UTC so local DST never shifts calendar days.
 */
export function addDaysISO(iso: string, deltaDays: number): string {
  const { y, m, d } = dateToParts(iso);
  const dt = new Date(Date.UTC(y, m - 1, d + deltaDays));
  return `${dt.getUTCFullYear()}-${pad2(dt.getUTCMonth() + 1)}-${pad2(dt.getUTCDate())}`;
}

/**
 * Inclusive calendar day count between two ISO dates (YYYY-MM-DD).
 */
export function diffDaysISO(fromIso: string, toIso: string): number {
  const f = dateToParts(fromIso);
  const t = dateToParts(toIso);
  const ms = Date.UTC(t.y, t.m - 1, t.d) - Date.UTC(f.y, f.m - 1, f.d);
  return Math.round(ms / 86400000) + 1;
}

/**
 * Short display date (e.g. "۲ آذر" or "23 Nov") routed through active calendar adapter.
 */
export function formatShortDate(iso: string, isJalali: boolean = true, isFa: boolean = true): string {
  if (isJalali) {
    const j = isoToJalali(iso);
    const mName = isFa ? JALALI_MONTH_NAMES_FA[j.m - 1] : JALALI_MONTH_NAMES_EN[j.m - 1];
    return isFa ? `${toPersianDigits(j.d)} ${mName}` : `${j.d} ${mName}`;
  }
  const { m, d } = dateToParts(iso);
  const mName = isFa ? GREGORIAN_MONTH_NAMES_FA[m - 1] : GREGORIAN_MONTH_NAMES_EN[m - 1];
  return isFa ? `${toPersianDigits(d)} ${mName}` : `${d} ${mName}`;
}
