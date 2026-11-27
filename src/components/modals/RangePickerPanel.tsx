import React, { useState } from 'react';
import { useApp } from '../../context/AppContext';
import { X, Calendar as CalendarIcon } from 'lucide-react';
import { toPersianDigits, getCurrentYearMonth, jalaliMonthLength, getCurrentDay } from '../../utils/jalali';

interface RangePickerPanelProps {
  onApply?: (from: string, to: string) => void;
}

export const RangePickerPanel: React.FC<RangePickerPanelProps> = ({ onApply }) => {
  const { closeModal, state, activeMonth } = useApp();
  const [quickRange, setQuickRange] = useState<'this_month' | '3_months' | 'this_year'>('this_month');

  const isJalali = state.meta.settings.calendar === 'jalali';
  const curDay = getCurrentDay(isJalali);

  const [fromDate, setFromDate] = useState(() => {
    return isJalali
      ? `۱ آبان ${toPersianDigits(activeMonth.y)}`
      : `1 Oct ${activeMonth.y}`;
  });

  const [toDate, setToDate] = useState(() => {
    return isJalali
      ? `${toPersianDigits(curDay)} آبان ${toPersianDigits(activeMonth.y)}`
      : `${curDay} Oct ${activeMonth.y}`;
  });

  const handleQuickSelect = (range: 'this_month' | '3_months' | 'this_year') => {
    setQuickRange(range);
    const ym = getCurrentYearMonth(isJalali);
    if (range === 'this_month') {
      setFromDate(`۱ آبان ${toPersianDigits(ym.y)}`);
      setToDate(`${toPersianDigits(curDay)} آبان ${toPersianDigits(ym.y)}`);
    } else if (range === '3_months') {
      setFromDate(`۱ مرداد ${toPersianDigits(ym.y)}`);
      setToDate(`${toPersianDigits(curDay)} آبان ${toPersianDigits(ym.y)}`);
    } else {
      setFromDate(`۱ فروردین ${toPersianDigits(ym.y)}`);
      setToDate(`${toPersianDigits(jalaliMonthLength(ym.y, 12))} اسفند ${toPersianDigits(ym.y)}`);
    }
  };

  const handleApply = (e: React.FormEvent) => {
    e.preventDefault();
    if (onApply) {
      onApply(fromDate, toDate);
    }
    closeModal();
  };

  return (
    <div className="panel-form-card">
      {/* Header */}
      <div className="panel-header">
        <div className="panel-title">انتخاب بازه</div>
        <button onClick={closeModal} className="panel-close-btn" title="بستن">
          <X size={18} />
        </button>
      </div>

      <div style={{ fontSize: '12px', color: 'var(--ink-2)', lineHeight: 1.6 }}>
        گزارش برای روزهای بین این دو تاریخ ساخته می‌شود: تا ۳۱ روز روزانه، تا ۶ ماه هفتگی و بعد از آن ماهانه.
      </div>

      {/* Quick Filter Chips */}
      <div className="chip-row">
        {[
          { id: 'this_month', label: 'این ماه' },
          { id: '3_months', label: '۳ ماه اخیر' },
          { id: 'this_year', label: 'امسال' },
        ].map(item => (
          <button
            key={item.id}
            type="button"
            onClick={() => handleQuickSelect(item.id as any)}
            className={`chip ${quickRange === item.id ? 'active' : ''}`}
          >
            {item.label}
          </button>
        ))}
      </div>

      <form onSubmit={handleApply} style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
        {/* From Date */}
        <div>
          <label style={{ display: 'block', fontSize: '13px', color: 'var(--ink-2)', marginBottom: '8px' }}>
            از تاریخ
          </label>
          <div style={{ position: 'relative' }}>
            <input
              type="text"
              value={fromDate}
              onChange={e => setFromDate(e.target.value)}
              style={{ paddingLeft: '40px' }}
            />
            <CalendarIcon
              size={18}
              color="var(--ink-3)"
              style={{ position: 'absolute', left: '12px', top: '50%', transform: 'translateY(-50%)', pointerEvents: 'none' }}
            />
          </div>
        </div>

        {/* To Date */}
        <div>
          <label style={{ display: 'block', fontSize: '13px', color: 'var(--ink-2)', marginBottom: '8px' }}>
            تا تاریخ
          </label>
          <div style={{ position: 'relative' }}>
            <input
              type="text"
              value={toDate}
              onChange={e => setToDate(e.target.value)}
              style={{ paddingLeft: '40px' }}
            />
            <CalendarIcon
              size={18}
              color="var(--ink-3)"
              style={{ position: 'absolute', left: '12px', top: '50%', transform: 'translateY(-50%)', pointerEvents: 'none' }}
            />
          </div>
        </div>

        {/* Apply Button */}
        <button
          type="submit"
          className="btn-primary"
          style={{ marginTop: '12px' }}
        >
          اعمال
        </button>
      </form>
    </div>
  );
};
