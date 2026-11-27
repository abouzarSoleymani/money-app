import fa from './fa.json';
import en from './en.json';

export type SupportedLocale = 'fa' | 'en' | 'de';

const translations: Record<string, any> = {
  fa,
  en,
  de: en // Fallback to English for German when incomplete
};

let currentLocale: SupportedLocale = 'fa';

export function setAppLocale(locale: SupportedLocale): void {
  currentLocale = locale;
  syncHtmlDirection(locale);
}

export function getAppLocale(): SupportedLocale {
  return currentLocale;
}

export function syncHtmlDirection(locale: SupportedLocale): void {
  const isRtl = locale === 'fa';
  document.documentElement.lang = locale;
  document.documentElement.dir = isRtl ? 'rtl' : 'ltr';
}

export function t(
  keyPath: string,
  paramsOrLocale?: Record<string, string | number> | SupportedLocale,
  maybeLocale?: SupportedLocale
): string {
  let params: Record<string, string | number> | undefined;
  let activeLang: SupportedLocale = currentLocale;

  if (typeof paramsOrLocale === 'string') {
    activeLang = paramsOrLocale as SupportedLocale;
  } else if (paramsOrLocale && typeof paramsOrLocale === 'object') {
    params = paramsOrLocale;
    if (maybeLocale) {
      activeLang = maybeLocale;
    }
  }

  const dict = translations[activeLang] || translations.fa;
  const fallbackDict = translations.en;

  const parts = keyPath.split('.');
  
  let val: any = dict;
  for (const part of parts) {
    if (val && typeof val === 'object' && part in val) {
      val = val[part];
    } else {
      val = undefined;
      break;
    }
  }

  let resultStr = typeof val === 'string' ? val : '';

  if (!resultStr) {
    // Fallback to English
    let fallbackVal: any = fallbackDict;
    for (const part of parts) {
      if (fallbackVal && typeof fallbackVal === 'object' && part in fallbackVal) {
        fallbackVal = fallbackVal[part];
      } else {
        fallbackVal = undefined;
        break;
      }
    }
    resultStr = typeof fallbackVal === 'string' ? fallbackVal : keyPath;
  }

  if (params && typeof resultStr === 'string') {
    for (const [k, v] of Object.entries(params)) {
      resultStr = resultStr.replace(new RegExp(`\\{${k}\\}`, 'g'), String(v));
    }
  }

  return resultStr;
}

