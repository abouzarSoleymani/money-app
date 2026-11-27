import React, { useState, useEffect } from 'react';
import { useApp } from '../context/AppContext';
import { ChevronLeft } from 'lucide-react';
import { getCurrencyInfo } from '../constants/currencies';
import { CurrencyDrawer } from './modals/CurrencyDrawer';
import { t, syncHtmlDirection } from '../i18n';

export const Onboarding: React.FC = () => {
  const { completeOnboarding } = useApp();

  const [lang, setLang] = useState<'fa' | 'en' | 'de'>('fa');
  const [calendar, setCalendar] = useState<'jalali' | 'gregorian'>('jalali');
  const [currency, setCurrency] = useState('IRT');
  const [showCurrencyDrawer, setShowCurrencyDrawer] = useState(false);

  // Sync HTML direction and language on mount and change
  useEffect(() => {
    syncHtmlDirection(lang);
  }, [lang]);

  const handleLanguageChange = (selectedLang: 'fa' | 'en' | 'de') => {
    setLang(selectedLang);
    syncHtmlDirection(selectedLang);
    // Regional contract binding (BR-004)
    if (selectedLang === 'fa') {
      setCurrency('IRT');
      setCalendar('jalali');
    } else if (selectedLang === 'en') {
      setCurrency('USD');
      setCalendar('gregorian');
    } else if (selectedLang === 'de') {
      setCurrency('EUR');
      setCalendar('gregorian');
    }
  };

  const curInfo = getCurrencyInfo(currency);

  const handleStart = () => {
    completeOnboarding({
      lang,
      calendar,
      currency
    }, true);
  };

  const isRtl = lang === 'fa';

  return (
    <div
      id="onboard"
      style={{
        position: 'fixed',
        inset: 0,
        zIndex: 9998,
        background: 'var(--bg)',
        color: 'var(--ink)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        padding: '24px',
        direction: isRtl ? 'rtl' : 'ltr'
      }}
    >
      <div style={{
        maxWidth: '460px',
        width: '100%',
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        gap: '24px'
      }}>
        {/* Brand Logo */}
        <div style={{
          fontSize: '24px',
          fontWeight: 800,
          color: 'var(--accent)',
          letterSpacing: 'normal'
        }}>
          {t('common.appName', lang)}
        </div>

        {/* Title & Subtitle */}
        <div style={{ textAlign: 'center' }}>
          <h1 style={{ fontSize: '26px', fontWeight: 800, color: 'var(--ink)' }}>
            {t('onboarding.welcome', lang)}
          </h1>
          <p style={{ fontSize: '13px', color: 'var(--ink-2)', marginTop: '8px', lineHeight: 1.6 }}>
            {t('onboarding.subtitle', lang)}
          </p>
        </div>

        {/* 3 Core Selection Fields */}
        <div style={{ width: '100%', display: 'flex', flexDirection: 'column', gap: '20px' }}>
          {/* 1. Language Segmented Control */}
          <div>
            <div style={{ fontSize: '13px', color: 'var(--ink-2)', marginBottom: '8px' }}>
              {t('onboarding.language', lang)}
            </div>
            <div className="segmented-control" style={{ background: 'var(--surface-2)' }}>
              <button
                type="button"
                onClick={() => handleLanguageChange('fa')}
                className={`segmented-btn ${lang === 'fa' ? 'active' : ''}`}
              >
                {t('onboarding.farsi', lang)}
              </button>
              <button
                type="button"
                onClick={() => handleLanguageChange('de')}
                className={`segmented-btn ${lang === 'de' ? 'active' : ''}`}
              >
                {t('onboarding.german', lang)}
              </button>
              <button
                type="button"
                onClick={() => handleLanguageChange('en')}
                className={`segmented-btn ${lang === 'en' ? 'active' : ''}`}
              >
                {t('onboarding.english', lang)}
              </button>
            </div>
          </div>

          {/* 2. Main Currency Row */}
          <div>
            <div style={{ fontSize: '13px', color: 'var(--ink-2)', marginBottom: '8px' }}>
              {t('onboarding.mainCurrency', lang)}
            </div>
            <div
              onClick={() => setShowCurrencyDrawer(true)}
              style={{
                background: 'var(--surface-2)',
                border: '1px solid var(--line)',
                borderRadius: 'var(--radius-s)',
                padding: '14px 18px',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                cursor: 'pointer'
              }}
            >
              <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                <span style={{ fontSize: '15px', fontWeight: 600, color: 'var(--ink)' }}>
                  {isRtl ? curInfo.nameFa : (curInfo.nameEn || curInfo.nameFa)}
                </span>
                <ChevronLeft size={18} color="var(--ink-3)" style={{ transform: isRtl ? 'none' : 'scaleX(-1)' }} />
              </div>

              <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <span style={{ fontSize: '14px', fontWeight: 700, color: 'var(--accent)' }}>
                  {curInfo.code}
                </span>
                <span style={{ fontSize: '14px', color: 'var(--ink-2)' }}>
                  {curInfo.symbol}
                </span>
              </div>
            </div>
          </div>

          {/* 3. Calendar Segmented Control */}
          <div>
            <div style={{ fontSize: '13px', color: 'var(--ink-2)', marginBottom: '8px' }}>
              {t('onboarding.calendar', lang)}
            </div>
            <div className="segmented-control" style={{ background: 'var(--surface-2)' }}>
              <button
                type="button"
                onClick={() => setCalendar('jalali')}
                className={`segmented-btn ${calendar === 'jalali' ? 'active' : ''}`}
              >
                {t('onboarding.jalali', lang)}
              </button>
              <button
                type="button"
                onClick={() => setCalendar('gregorian')}
                className={`segmented-btn ${calendar === 'gregorian' ? 'active' : ''}`}
              >
                {t('onboarding.gregorian', lang)}
              </button>
            </div>
          </div>
        </div>

        {/* Start Button (ELM-016) */}
        <button
          id="ob-start"
          onClick={handleStart}
          className="btn-primary"
          style={{ width: '100%', padding: '14px', fontSize: '16px', marginTop: '12px' }}
        >
          {t('onboarding.start', lang)}
        </button>

        {/* Offline Disclaimer Footer */}
        <div style={{ fontSize: '12px', color: 'var(--ink-2)', textAlign: 'center' }}>
          {t('common.offlineDisclaimer', lang)}
        </div>
      </div>

      {/* Currency Drawer Slide-in */}
      {showCurrencyDrawer && (
        <div style={{
          position: 'fixed',
          top: 0,
          left: 0,
          bottom: 0,
          width: '380px',
          maxWidth: '100vw',
          background: 'var(--surface)',
          borderRight: '1px solid var(--line)',
          zIndex: 9999,
          boxShadow: 'var(--shadow-lg)',
          animation: 'fadeIn 0.2s ease-out'
        }}>
          <CurrencyDrawer
            selectedCurrency={currency}
            onSelect={code => {
              setCurrency(code);
              setShowCurrencyDrawer(false);
            }}
            onClose={() => setShowCurrencyDrawer(false)}
          />
        </div>
      )}
    </div>
  );
};
