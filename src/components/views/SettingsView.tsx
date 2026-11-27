import React, { useState } from 'react';
import { useApp } from '../../context/AppContext';
import { toPersianDigits } from '../../utils/jalali';
import { t } from '../../i18n';
import {
  Settings,
  Wallet,
  LayoutGrid,
  Repeat,
  Lock,
  HardDrive,
  Info,
  ChevronLeft,
  ChevronRight,
  Languages,
  ArrowLeftRight,
  Moon,
  Palette,
  Calendar,
  Coins,
  BookOpen,
  Download,
} from 'lucide-react';
import type { AccentColor } from '../../types';
import { usePwaInstall } from '../../hooks/usePwaInstall';

export const SettingsView: React.FC = () => {
  const { state, updateSettings, openModal } = useApp();
  const { canInstall, isInstalled, installApp } = usePwaInstall();
  const [subView, setSubView] = useState<'main' | 'general'>('main');

  const curCurrency = state.meta.settings.currency || 'IRT';
  const curLang = state.meta.settings.lang || 'fa';
  const curCalendar = state.meta.settings.calendar || 'jalali';
  const curTheme = state.meta.settings.theme || 'light';
  const curAccent = state.meta.settings.accent || 'green';
  const isFa = curLang === 'fa';

  const accentColors: { id: AccentColor; hex: string }[] = [
    { id: 'green', hex: '#34b78f' },
    { id: 'blue', hex: '#3b82f6' },
    { id: 'purple', hex: '#8b5cf6' },
    { id: 'orange', hex: '#f97316' },
    { id: 'rose', hex: '#ef4444' },
  ];

  // SUBVIEW: GENERAL SETTINGS
  if (subView === 'general') {
    return (
      <div id="settings-general-view" style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
        {/* Navigation Header */}
        <div style={{
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          padding: '4px 0',
        }}>
          <button
            id="btn-back-settings"
            type="button"
            onClick={() => setSubView('main')}
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: '4px',
              color: 'var(--accent)',
              fontSize: '14px',
              fontWeight: 600,
              background: 'none',
              border: 'none',
              cursor: 'pointer',
            }}
          >
            {isFa ? <ChevronRight size={18} /> : <ChevronLeft size={18} />}
            <span>{t('settings.title')}</span>
          </button>

          <span style={{ fontSize: '17px', fontWeight: 700, color: 'var(--ink)' }}>
            {t('settings.general')}
          </span>

          <div style={{ width: '40px' }} />
        </div>

        {/* Main General Settings Card */}
        <div className="card" style={{ padding: '4px 16px', display: 'flex', flexDirection: 'column' }}>
          {/* 1. Language */}
          <div style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            padding: '14px 0',
            borderBottom: '1px solid var(--surface-2)',
          }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
              <div style={{
                width: '32px',
                height: '32px',
                borderRadius: '8px',
                background: '#2563eb',
                color: '#ffffff',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}>
                <Languages size={18} />
              </div>
              <span style={{ fontSize: '14px', fontWeight: 600 }}>{t('settings.language')}</span>
            </div>

            <div className="segmented-control" style={{ background: 'var(--surface-2)', padding: '2px' }}>
              <button
                type="button"
                onClick={() => updateSettings({ lang: 'fa' })}
                className={`segmented-btn ${curLang === 'fa' ? 'active' : ''}`}
                style={{ padding: '4px 10px', fontSize: '12px' }}
              >
                {t('onboarding.farsi')}
              </button>
              <button
                type="button"
                onClick={() => updateSettings({ lang: 'de' })}
                className={`segmented-btn ${curLang === 'de' ? 'active' : ''}`}
                style={{ padding: '4px 10px', fontSize: '12px' }}
              >
                {t('onboarding.german')}
              </button>
              <button
                type="button"
                onClick={() => updateSettings({ lang: 'en' })}
                className={`segmented-btn ${curLang === 'en' ? 'active' : ''}`}
                style={{ padding: '4px 10px', fontSize: '12px' }}
              >
                {t('onboarding.english')}
              </button>
            </div>
          </div>

          {/* 2. Page Layout */}
          <div style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            padding: '14px 0',
            borderBottom: '1px solid var(--surface-2)',
          }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
              <div style={{
                width: '32px',
                height: '32px',
                borderRadius: '8px',
                background: '#06b6d4',
                color: '#ffffff',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}>
                <ArrowLeftRight size={18} />
              </div>
              <span style={{ fontSize: '14px', fontWeight: 600 }}>{t('settings.pageLayout')}</span>
            </div>

            <div className="segmented-control" style={{ background: 'var(--surface-2)', padding: '2px' }}>
              <button
                type="button"
                onClick={() => updateSettings({ lang: 'fa' })}
                className={`segmented-btn ${isFa ? 'active' : ''}`}
                style={{ padding: '4px 12px', fontSize: '12px' }}
              >
                {t('settings.layoutRtl')}
              </button>
              <button
                type="button"
                onClick={() => updateSettings({ lang: 'en' })}
                className={`segmented-btn ${!isFa ? 'active' : ''}`}
                style={{ padding: '4px 12px', fontSize: '12px' }}
              >
                {t('settings.layoutFixed')}
              </button>
            </div>
          </div>

          {/* 3. Theme */}
          <div style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            padding: '14px 0',
            borderBottom: '1px solid var(--surface-2)',
          }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
              <div style={{
                width: '32px',
                height: '32px',
                borderRadius: '8px',
                background: '#8b5cf6',
                color: '#ffffff',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}>
                <Moon size={18} />
              </div>
              <span style={{ fontSize: '14px', fontWeight: 600 }}>{t('settings.theme')}</span>
            </div>

            <div className="segmented-control" style={{ background: 'var(--surface-2)', padding: '2px' }}>
              <button
                type="button"
                onClick={() => updateSettings({ theme: 'dark' })}
                className={`segmented-btn ${curTheme === 'dark' ? 'active' : ''}`}
                style={{ padding: '4px 12px', fontSize: '12px' }}
              >
                {t('settings.themeDark')}
              </button>
              <button
                type="button"
                onClick={() => updateSettings({ theme: 'light' })}
                className={`segmented-btn ${curTheme === 'light' ? 'active' : ''}`}
                style={{ padding: '4px 12px', fontSize: '12px' }}
              >
                {t('settings.themeLight')}
              </button>
              <button
                type="button"
                onClick={() => updateSettings({ theme: 'system' })}
                className={`segmented-btn ${curTheme === 'system' ? 'active' : ''}`}
                style={{ padding: '4px 12px', fontSize: '12px' }}
              >
                {t('settings.themeAuto')}
              </button>
            </div>
          </div>

          {/* 4. Accent Color */}
          <div style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            padding: '14px 0',
            borderBottom: '1px solid var(--surface-2)',
          }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
              <div style={{
                width: '32px',
                height: '32px',
                borderRadius: '8px',
                background: '#a855f7',
                color: '#ffffff',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}>
                <Palette size={18} />
              </div>
              <span style={{ fontSize: '14px', fontWeight: 600 }}>{t('settings.accentColor')}</span>
            </div>

            <div style={{ display: 'flex', gap: '8px' }}>
              {accentColors.map(c => (
                <button
                  key={c.id}
                  type="button"
                  data-accent-btn={c.id}
                  aria-label={c.id}
                  onClick={() => updateSettings({ accent: c.id })}
                  style={{
                    width: '26px',
                    height: '26px',
                    borderRadius: '50%',
                    background: c.hex,
                    border: curAccent === c.id ? '2.5px solid var(--ink)' : 'none',
                    boxShadow: curAccent === c.id ? '0 0 6px rgba(0,0,0,0.3)' : 'none',
                    cursor: 'pointer',
                  }}
                />
              ))}
            </div>
          </div>

          {/* 5. Calendar */}
          <div style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            padding: '14px 0',
            borderBottom: '1px solid var(--surface-2)',
          }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
              <div style={{
                width: '32px',
                height: '32px',
                borderRadius: '8px',
                background: '#ef4444',
                color: '#ffffff',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}>
                <Calendar size={18} />
              </div>
              <span style={{ fontSize: '14px', fontWeight: 600 }}>{t('settings.calendar')}</span>
            </div>

            <div className="segmented-control" style={{ background: 'var(--surface-2)', padding: '2px' }}>
              <button
                type="button"
                onClick={() => updateSettings({ calendar: 'jalali' })}
                className={`segmented-btn ${curCalendar === 'jalali' ? 'active' : ''}`}
                style={{ padding: '4px 14px', fontSize: '12px' }}
              >
                {t('settings.calJalali')}
              </button>
              <button
                type="button"
                onClick={() => updateSettings({ calendar: 'gregorian' })}
                className={`segmented-btn ${curCalendar === 'gregorian' ? 'active' : ''}`}
                style={{ padding: '4px 14px', fontSize: '12px' }}
              >
                {t('settings.calGregorian')}
              </button>
            </div>
          </div>

          {/* 6. Base Currency */}
          <div
            id="row-base-currency"
            onClick={() => openModal('currency_picker')}
            className="card-clickable"
            style={{
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              padding: '14px 0',
              cursor: 'pointer',
            }}
          >
            <div style={{ display: 'flex', alignItems: 'flex-start', gap: '12px' }}>
              <div style={{
                width: '32px',
                height: '32px',
                borderRadius: '8px',
                background: '#10b981',
                color: '#ffffff',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                marginTop: '2px',
                flexShrink: 0,
              }}>
                <Coins size={18} />
              </div>
              <div>
                <span style={{ fontSize: '14px', fontWeight: 600 }}>{t('settings.mainCurrency')}</span>
                <div style={{ fontSize: '11px', color: 'var(--ink-3)', marginTop: '2px', lineHeight: 1.4 }}>
                  {t('settings.mainCurrencyDesc')}
                </div>
              </div>
            </div>

            <div style={{ display: 'flex', alignItems: 'center', gap: '6px', color: 'var(--ink-2)', fontSize: '14px', fontWeight: 600, flexShrink: 0 }}>
              <span id="badge-current-currency">{curCurrency}</span>
              <ChevronLeft size={16} className="rtl-mirror" />
            </div>
          </div>
        </div>

        {/* Second Card: Ledger / Books */}
        <div className="card" style={{ padding: '14px 16px' }}>
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
              <div style={{
                width: '32px',
                height: '32px',
                borderRadius: '8px',
                background: '#b45309',
                color: '#ffffff',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}>
                <BookOpen size={18} />
              </div>
              <div>
                <span style={{ fontSize: '14px', fontWeight: 600 }}>{t('settings.books')}</span>
                <div style={{ fontSize: '11px', color: 'var(--ink-3)', marginTop: '2px' }}>
                  {t('settings.booksDesc')}
                </div>
              </div>
            </div>

            <ChevronLeft size={16} color="var(--ink-3)" className="rtl-mirror" />
          </div>
        </div>
      </div>
    );
  }

  // MAIN SETTINGS VIEW (3 Grouped Cards matching Reference RTE-004)
  const accountsCount = state.meta.accounts.length;
  const categoriesCount = state.meta.categories.length;
  const recurringCount = state.meta.recurring.length;

  return (
    <div id="settings-view" style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
      {/* Header */}
      <h1 style={{ fontSize: '22px', fontWeight: 800, color: 'var(--ink)' }}>
        {t('settings.title')}
      </h1>

      {/* Group 1 Card: General, Accounts, Categories */}
      <div className="card" style={{ padding: '4px 16px', display: 'flex', flexDirection: 'column' }}>
        {/* Row 1: General (ELM-011) */}
        <div
          id="row-settings-general"
          data-action="spush"
          data-target="general"
          onClick={() => setSubView('general')}
          className="card-clickable"
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            padding: '14px 0',
            borderBottom: '1px solid var(--surface-2)',
            cursor: 'pointer',
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <div style={{
              width: '32px',
              height: '32px',
              borderRadius: '8px',
              background: '#475569',
              color: '#ffffff',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
            }}>
              <Settings size={18} />
            </div>
            <span style={{ fontSize: '14px', fontWeight: 600 }}>{t('settings.general')}</span>
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '6px', color: 'var(--ink-2)', fontSize: '14px' }}>
            <span>{curCurrency}</span>
            <ChevronLeft size={16} className="rtl-mirror" />
          </div>
        </div>

        {/* Row 2: Accounts & Budget (ELM-011) */}
        <div
          id="row-settings-accounts"
          data-action="spush"
          data-target="accounts"
          onClick={() => openModal('accounts')}
          className="card-clickable"
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            padding: '14px 0',
            borderBottom: '1px solid var(--surface-2)',
            cursor: 'pointer',
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <div style={{
              width: '32px',
              height: '32px',
              borderRadius: '8px',
              background: '#10b981',
              color: '#ffffff',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
            }}>
              <Wallet size={18} />
            </div>
            <span style={{ fontSize: '14px', fontWeight: 600 }}>{t('settings.accounts')}</span>
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '6px', color: 'var(--ink-2)', fontSize: '14px' }}>
            <span id="badge-accounts-count">
              {t('settings.accountsBadge', { count: isFa ? toPersianDigits(accountsCount) : accountsCount })}
            </span>
            <ChevronLeft size={16} className="rtl-mirror" />
          </div>
        </div>

        {/* Row 3: Categories & Goals (ELM-012) */}
        <div
          id="row-settings-categories"
          data-action="spush"
          data-target="categories"
          onClick={() => openModal('categories')}
          className="card-clickable"
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            padding: '14px 0',
            cursor: 'pointer',
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <div style={{
              width: '32px',
              height: '32px',
              borderRadius: '8px',
              background: '#f97316',
              color: '#ffffff',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
            }}>
              <LayoutGrid size={18} />
            </div>
            <span style={{ fontSize: '14px', fontWeight: 600 }}>{t('settings.categories')}</span>
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '6px', color: 'var(--ink-2)', fontSize: '14px' }}>
            <span id="badge-categories-count">
              {t('settings.categoriesBadge', { count: isFa ? toPersianDigits(categoriesCount) : categoriesCount })}
            </span>
            <ChevronLeft size={16} className="rtl-mirror" />
          </div>
        </div>
      </div>

      {/* Group 2 Card: Recurring, Security, Data */}
      <div className="card" style={{ padding: '4px 16px', display: 'flex', flexDirection: 'column' }}>
        {/* Row 1: Recurring & Reminders */}
        <div
          id="row-settings-recurring"
          data-action="spush"
          data-target="recurring"
          onClick={() => openModal('bills')}
          className="card-clickable"
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            padding: '14px 0',
            borderBottom: '1px solid var(--surface-2)',
            cursor: 'pointer',
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <div style={{
              width: '32px',
              height: '32px',
              borderRadius: '8px',
              background: '#3b82f6',
              color: '#ffffff',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
            }}>
              <Repeat size={18} />
            </div>
            <span style={{ fontSize: '14px', fontWeight: 600 }}>{t('settings.recurring')}</span>
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '6px', color: 'var(--ink-2)', fontSize: '14px' }}>
            <span id="badge-recurring-count">
              {t('settings.recurringBadge', { count: isFa ? toPersianDigits(recurringCount) : recurringCount })}
            </span>
            <ChevronLeft size={16} className="rtl-mirror" />
          </div>
        </div>

        {/* Row 2: Security */}
        <div
          id="row-settings-security"
          data-action="spush"
          data-target="security"
          onClick={() => {
            const nextPin = window.prompt(t('settings.promptPin'), state.meta.settings.pin || '');
            if (nextPin !== null) {
              updateSettings({ pin: nextPin.trim() });
            }
          }}
          className="card-clickable"
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            padding: '14px 0',
            borderBottom: '1px solid var(--surface-2)',
            cursor: 'pointer',
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <div style={{
              width: '32px',
              height: '32px',
              borderRadius: '8px',
              background: '#ef4444',
              color: '#ffffff',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
            }}>
              <Lock size={18} />
            </div>
            <span style={{ fontSize: '14px', fontWeight: 600 }}>{t('settings.security')}</span>
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '6px', color: 'var(--ink-2)', fontSize: '14px' }}>
            <span id="badge-pin-status">
              {state.meta.settings.pin ? t('settings.pinEnabled') : t('settings.pinDisabled')}
            </span>
            <ChevronLeft size={16} className="rtl-mirror" />
          </div>
        </div>

        {/* Row 3: Data & Backup (ELM-015) */}
        <div
          id="row-settings-backup"
          data-action="spush"
          data-target="backup"
          onClick={() => openModal('backup')}
          className="card-clickable"
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            padding: '14px 0',
            cursor: 'pointer',
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <div style={{
              width: '32px',
              height: '32px',
              borderRadius: '8px',
              background: '#8b5cf6',
              color: '#ffffff',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
            }}>
              <HardDrive size={18} />
            </div>
            <span style={{ fontSize: '14px', fontWeight: 600 }}>{t('settings.backup')}</span>
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '6px', color: 'var(--ink-2)', fontSize: '14px' }}>
            <span>{t('settings.backupNever')}</span>
            <ChevronLeft size={16} className="rtl-mirror" />
          </div>
        </div>
      </div>

      {/* Group 3 Card: PWA & About */}
      <div className="card" style={{ padding: '4px 16px', display: 'flex', flexDirection: 'column' }}>
        {/* Row: PWA Offline Install */}
        <div
          id="row-settings-pwa"
          className="card-clickable"
          onClick={() => {
            if (canInstall) {
              installApp();
            }
          }}
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            padding: '14px 0',
            borderBottom: '1px solid var(--surface-2)',
            cursor: canInstall ? 'pointer' : 'default',
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <div style={{
              width: '32px',
              height: '32px',
              borderRadius: '8px',
              background: '#10b981',
              color: '#ffffff',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
            }}>
              <Download size={18} />
            </div>
            <div>
              <div style={{ fontSize: '14px', fontWeight: 600 }}>{t('settings.installPwa')}</div>
              <div style={{ fontSize: '11.5px', color: 'var(--ink-3)', marginTop: '2px' }}>
                {t('settings.installPwaDesc')}
              </div>
            </div>
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            {isInstalled ? (
              <span id="badge-pwa-installed" className="badge badge-income" style={{ fontSize: '11px', padding: '3px 8px' }}>
                {t('settings.installedBadge')}
              </span>
            ) : canInstall ? (
              <button
                id="btn-install-pwa"
                type="button"
                className="btn-primary"
                style={{ padding: '4px 12px', fontSize: '12px' }}
                onClick={e => {
                  e.stopPropagation();
                  installApp();
                }}
              >
                {t('settings.installButton')}
              </button>
            ) : (
              <span id="badge-pwa-ready" style={{ fontSize: '12px', color: 'var(--ink-2)' }}>
                {t('settings.installPwaReady')}
              </span>
            )}
          </div>
        </div>

        {/* Row: About */}
        <div
          id="row-settings-about"
          className="card-clickable"
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            padding: '14px 0',
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <div style={{
              width: '32px',
              height: '32px',
              borderRadius: '8px',
              background: '#334155',
              color: '#ffffff',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
            }}>
              <Info size={18} />
            </div>
            <span style={{ fontSize: '14px', fontWeight: 600 }}>{t('settings.about')}</span>
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '6px', color: 'var(--ink-2)', fontSize: '13px' }}>
            <span>{t('settings.version')}</span>
            <ChevronLeft size={16} className="rtl-mirror" />
          </div>
        </div>
      </div>

      {/* Bottom Branding Footer */}
      <div style={{ textAlign: 'center', marginTop: '24px' }}>
        <div style={{ fontSize: '16px', fontWeight: 800, color: 'var(--accent)' }}>
          RizKharj
        </div>
        <div style={{ fontSize: '12px', color: 'var(--ink-3)', marginTop: '4px' }}>
          {t('settings.version')}
        </div>
      </div>
    </div>
  );
};
