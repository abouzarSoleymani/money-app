export interface CurrencyInfo {
  code: string;
  nameFa: string;
  nameEn?: string;
  symbol: string;
}

export const CURRENCIES: CurrencyInfo[] = [
  { code: 'IRT', nameFa: 'تومان', nameEn: 'Toman', symbol: 'تومان' },
  { code: 'IRR', nameFa: 'ریال', nameEn: 'Rial', symbol: 'ریال' },
  { code: 'CHF', nameFa: 'فرانک سوئیس', nameEn: 'Swiss Franc', symbol: 'CHF' },
  { code: 'EUR', nameFa: 'یورو', nameEn: 'Euro', symbol: '€' },
  { code: 'USD', nameFa: 'دلار آمریکا', nameEn: 'US Dollar', symbol: '$' },
  { code: 'GBP', nameFa: 'پوند بریتانیا', nameEn: 'British Pound', symbol: '£' },
  { code: 'AED', nameFa: 'درهم امارات', nameEn: 'UAE Dirham', symbol: 'AED' },
  { code: 'TRY', nameFa: 'لیر ترکیه', nameEn: 'Turkish Lira', symbol: '₺' },
  { code: 'CAD', nameFa: 'دلار کانادا', nameEn: 'Canadian Dollar', symbol: 'C$' },
  { code: 'AUD', nameFa: 'دلار استرالیا', nameEn: 'Australian Dollar', symbol: 'A$' },
  { code: 'CNY', nameFa: 'یوان چین', nameEn: 'Chinese Yuan', symbol: '¥' },
  { code: 'KWD', nameFa: 'دینار کویت', nameEn: 'Kuwaiti Dinar', symbol: 'KWD' },
  { code: 'IQD', nameFa: 'دینار عراق', nameEn: 'Iraqi Dinar', symbol: 'IQD' },
  { code: 'AFN', nameFa: 'افغانی افغانستان', nameEn: 'Afghan Afghani', symbol: '؋' },
  { code: 'RUB', nameFa: 'روبل روسیه', nameEn: 'Russian Ruble', symbol: '₽' },
  { code: 'JPY', nameFa: 'ین ژاپن', nameEn: 'Japanese Yen', symbol: '¥' },
  { code: 'INR', nameFa: 'روپیه هند', nameEn: 'Indian Rupee', symbol: '₹' },
];

export function getCurrencyInfo(code: string): CurrencyInfo {
  const found = CURRENCIES.find(c => c.code === code);
  if (found) return found;
  return { code, nameFa: code, nameEn: code, symbol: code };
}
