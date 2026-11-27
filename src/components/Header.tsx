import React from 'react';
import { useApp } from '../context/AppContext';
import { ChevronRight, ChevronLeft, Sun, Moon, Plus } from 'lucide-react';
import {
  JALALI_MONTH_NAMES_FA,
  JALALI_MONTH_NAMES_EN,
  GREGORIAN_MONTH_NAMES_FA,
  GREGORIAN_MONTH_NAMES_EN,
  toPersianDigits,
} from '../utils/jalali';
import { t } from '../i18n';

export const Header: React.FC = () => {
  const {
    state,
    activeMonth,
    prevMonth,
    nextMonth,
    jumpToCurrentMonth,
    updateSettings,
    openModal,
  } = useApp();

  const isFa = state.meta.settings.lang === 'fa';
  const isJalali = state.meta.settings.calendar === 'jalali';
  const monthName = isJalali
    ? (isFa ? JALALI_MONTH_NAMES_FA[activeMonth.m - 1] : JALALI_MONTH_NAMES_EN[activeMonth.m - 1])
    : (isFa ? GREGORIAN_MONTH_NAMES_FA[activeMonth.m - 1] : GREGORIAN_MONTH_NAMES_EN[activeMonth.m - 1]);

  const yearDisplay = (isJalali && isFa)
    ? toPersianDigits(activeMonth.y)
    : activeMonth.y;

  const toggleTheme = () => {
    const next = state.meta.settings.theme === 'dark' ? 'light' : 'dark';
    updateSettings({ theme: next });
  };

  return (
    <header className="header">
      <div className="month-navigator">
        <button onClick={nextMonth} className="nav-btn" title={t('dashboard.nextMonth')}>
          <ChevronRight size={18} />
        </button>
        <button onClick={jumpToCurrentMonth} className="month-title" title={t('dashboard.thisMonth')}>
          {monthName} {yearDisplay}
        </button>
        <button onClick={prevMonth} className="nav-btn" title={t('dashboard.prevMonth')}>
          <ChevronLeft size={18} />
        </button>
      </div>

      <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
        <button
          onClick={toggleTheme}
          className="nav-btn"
          title={t('common.toggleTheme')}
        >
          {state.meta.settings.theme === 'dark' ? <Sun size={19} /> : <Moon size={19} />}
        </button>

        <button
          id="btn-new-tx"
          data-action="new-tx"
          onClick={() => openModal('new_tx')}
          className="btn-primary"
          style={{
            padding: '8px 16px',
            fontSize: '14px',
            borderRadius: '999px',
            gap: '6px',
          }}
        >
          <Plus size={18} />
          <span>{t('nav.newTransaction')}</span>
        </button>
      </div>
    </header>
  );
};
