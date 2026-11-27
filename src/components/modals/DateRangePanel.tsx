import React, { useState } from 'react';
import { useApp } from '../../context/AppContext';
import { X, Calendar, AlertCircle } from 'lucide-react';
import { t } from '../../i18n';
import {
  todayISO,
  formatDisplayDate,
  getCurrentYearMonth,
  getMonthRange,
  addMonths,
  jalaliToISO,
  pad2,
} from '../../utils/jalali';

interface DateRangePanelProps {
  onApply?: (from: string, to: string) => void;
}

export const DateRangePanel: React.FC<DateRangePanelProps> = ({ onApply }) => {
  const { closeModal, state, activeMonth, reportCustomRange, setReportCustomRange } = useApp();
  const isFa = state.meta.settings.lang === 'fa';
  const isJalali = state.meta.settings.calendar === 'jalali';

  const defaultMonthRange = getMonthRange(activeMonth.y, activeMonth.m, isJalali);
  const [activeChip, setActiveChip] = useState<'month' | '3months' | 'year' | null>('month');
  const [fromDate, setFromDate] = useState<string>(reportCustomRange?.from || defaultMonthRange.from);
  const [toDate, setToDate] = useState<string>(reportCustomRange?.to || todayISO());
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const handleChipClick = (chip: 'month' | '3months' | 'year') => {
    setActiveChip(chip);
    setErrorMsg(null);
    const curYM = getCurrentYearMonth(isJalali);
    const td = todayISO();

    if (chip === 'month') {
      setFromDate(getMonthRange(curYM.y, curYM.m, isJalali).from);
      setToDate(td);
    } else if (chip === '3months') {
      const m3 = addMonths(curYM.y, curYM.m, -2);
      setFromDate(getMonthRange(m3.y, m3.m, isJalali).from);
      setToDate(td);
    } else {
      const yearStart = isJalali ? jalaliToISO(curYM.y, 1, 1) : `${curYM.y}-${pad2(1)}-01`;
      setFromDate(yearStart);
      setToDate(td);
    }
  };

  const handleApply = (e: React.FormEvent) => {
    e.preventDefault();
    if (!fromDate || !toDate || fromDate > toDate) {
      setErrorMsg(t('reports.errorInvalidRange'));
      return;
    }
    setErrorMsg(null);
    setReportCustomRange({ from: fromDate, to: toDate });
    if (onApply) {
      onApply(fromDate, toDate);
    }
    closeModal();
  };

  return (
    <div id="date-range-panel" className="panel-form-card">
      {/* Header */}
      <div className="panel-header">
        <div className="panel-title">{t('reports.rangeTitle')}</div>
        <button
          type="button"
          onClick={closeModal}
          className="panel-close-btn"
          title={t('common.close')}
          aria-label={t('common.close')}
        >
          <X size={18} />
        </button>
      </div>

      {/* Description */}
      <div style={{ fontSize: '13px', color: 'var(--ink-2)', lineHeight: 1.6 }}>
        {t('reports.rangeHint')}
      </div>

      {/* Quick Selection Chips */}
      <div className="chip-row" style={{ marginTop: '4px' }}>
        <button
          type="button"
          data-preset="month"
          onClick={() => handleChipClick('month')}
          className={`chip ${activeChip === 'month' ? 'active' : ''}`}
        >
          {t('reports.presetThisMonth')}
        </button>
        <button
          type="button"
          data-preset="3months"
          onClick={() => handleChipClick('3months')}
          className={`chip ${activeChip === '3months' ? 'active' : ''}`}
        >
          {t('reports.preset3Months')}
        </button>
        <button
          type="button"
          data-preset="year"
          onClick={() => handleChipClick('year')}
          className={`chip ${activeChip === 'year' ? 'active' : ''}`}
        >
          {t('reports.presetThisYear')}
        </button>
      </div>

      <form onSubmit={handleApply} style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
        {errorMsg && (
          <div
            id="range-error-alert"
            role="alert"
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: '8px',
              padding: '10px 12px',
              borderRadius: '10px',
              background: 'var(--expense-soft)',
              color: 'var(--expense-ink)',
              fontSize: '13px',
              fontWeight: 600,
            }}
          >
            <AlertCircle size={16} />
            <span>{errorMsg}</span>
          </div>
        )}

        {/* From Date Input */}
        <div>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '6px' }}>
            <label htmlFor="range-from" style={{ fontSize: '13px', color: 'var(--ink-2)' }}>
              {t('reports.fromDate')}
            </label>
            <span style={{ fontSize: '12px', fontWeight: 600, color: 'var(--accent)' }}>
              {fromDate ? formatDisplayDate(fromDate, isJalali, isFa) : '—'}
            </span>
          </div>
          <div style={{ position: 'relative', display: 'flex', alignItems: 'center' }}>
            <input
              id="range-from"
              type="date"
              dir="ltr"
              value={fromDate}
              onChange={e => {
                setActiveChip(null);
                setErrorMsg(null);
                setFromDate(e.target.value);
              }}
              style={{ paddingInlineEnd: '38px' }}
            />
            <Calendar
              size={16}
              color="var(--ink-3)"
              style={{ position: 'absolute', insetInlineEnd: '12px', pointerEvents: 'none' }}
            />
          </div>
        </div>

        {/* To Date Input */}
        <div>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '6px' }}>
            <label htmlFor="range-to" style={{ fontSize: '13px', color: 'var(--ink-2)' }}>
              {t('reports.toDate')}
            </label>
            <span style={{ fontSize: '12px', fontWeight: 600, color: 'var(--accent)' }}>
              {toDate ? formatDisplayDate(toDate, isJalali, isFa) : '—'}
            </span>
          </div>
          <div style={{ position: 'relative', display: 'flex', alignItems: 'center' }}>
            <input
              id="range-to"
              type="date"
              dir="ltr"
              value={toDate}
              onChange={e => {
                setActiveChip(null);
                setErrorMsg(null);
                setToDate(e.target.value);
              }}
              style={{ paddingInlineEnd: '38px' }}
            />
            <Calendar
              size={16}
              color="var(--ink-3)"
              style={{ position: 'absolute', insetInlineEnd: '12px', pointerEvents: 'none' }}
            />
          </div>
        </div>

        {/* Apply Button */}
        <button
          id="btn-apply-range"
          type="submit"
          className="btn-primary"
          style={{ marginTop: '8px' }}
        >
          {t('reports.apply')}
        </button>
      </form>
    </div>
  );
};
