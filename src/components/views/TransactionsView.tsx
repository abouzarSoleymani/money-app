import React, { useState, useMemo } from 'react';
import { useApp } from '../../context/AppContext';
import { formatCurrency } from '../../utils/financial';
import {
  toPersianDigits,
  JALALI_MONTH_NAMES_FA,
  JALALI_MONTH_NAMES_EN,
  GREGORIAN_MONTH_NAMES_FA,
  GREGORIAN_MONTH_NAMES_EN,
  getMonthCalendarGrid,
  isoToJalali,
  dateToParts,
  todayISO,
} from '../../utils/jalali';
import { t } from '../../i18n';
import {
  Search,
  ChevronRight,
  ChevronLeft,
  ChevronDown,
  Trash2,
  Calendar as CalendarIcon,
  List as ListIcon,
} from 'lucide-react';

export const TransactionsView: React.FC = () => {
  const {
    currentMonthTransactions,
    state,
    deleteTransaction,
    openModal,
    activeMonth,
    prevMonth,
    nextMonth,
  } = useApp();

  const [search, setSearch] = useState('');
  const [filterType, setFilterType] = useState<string>('all');
  const [filterAcc, setFilterAcc] = useState<string>('all');
  const [filterCat, setFilterCat] = useState<string>('all');
  const [viewMode, setViewMode] = useState<'calendar' | 'list'>('calendar');
  const [selectedDay, setSelectedDay] = useState<number | null>(null);

  const isFa = state.meta.settings.lang === 'fa';
  const isJalali = state.meta.settings.calendar === 'jalali';
  const curCurrency = state.meta.settings.currency;

  const monthName = isJalali
    ? (isFa ? JALALI_MONTH_NAMES_FA[activeMonth.m - 1] : JALALI_MONTH_NAMES_EN[activeMonth.m - 1])
    : (isFa ? GREGORIAN_MONTH_NAMES_FA[activeMonth.m - 1] : GREGORIAN_MONTH_NAMES_EN[activeMonth.m - 1]);

  const yearDisplay = (isJalali && isFa)
    ? toPersianDigits(activeMonth.y)
    : activeMonth.y;

  // Calendar calculations (BR-002)
  const calendarData = useMemo(() => {
    return getMonthCalendarGrid(activeMonth.y, activeMonth.m, isJalali);
  }, [activeMonth.y, activeMonth.m, isJalali]);

  const todayParts = useMemo(() => {
    const iso = todayISO();
    return isJalali ? isoToJalali(iso) : dateToParts(iso);
  }, [isJalali]);

  const isCurrentActiveMonth = activeMonth.y === todayParts.y && activeMonth.m === todayParts.m;

  // Weekday abbreviations:
  // If Jalali: week starts on Saturday (0=ش / Sa, 6=ج / Fr)
  // If Gregorian: week starts on Sunday (0=ی / Su, 6=ش / Sa)
  const weekdays = useMemo(() => {
    if (isJalali) {
      return isFa
        ? ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج']
        : ['Sa', 'Su', 'Mo', 'Tu', 'We', 'Th', 'Fr'];
    } else {
      return isFa
        ? ['ی', 'د', 'س', 'چ', 'پ', 'ج', 'ش']
        : ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];
    }
  }, [isJalali, isFa]);

  // Map of days to transactions count
  const txByDay = useMemo(() => {
    const map: Record<number, number> = {};
    currentMonthTransactions.forEach(item => {
      const parts = item.date.split('-');
      if (parts.length === 3) {
        const j = isJalali ? isoToJalali(item.date) : { y: Number(parts[0]), m: Number(parts[1]), d: Number(parts[2]) };
        if (j.y === activeMonth.y && j.m === activeMonth.m) {
          map[j.d] = (map[j.d] || 0) + 1;
        }
      }
    });
    return map;
  }, [currentMonthTransactions, activeMonth.y, activeMonth.m, isJalali]);

  // Filter transactions (5-filter control bar AC-004)
  const filteredTransactions = useMemo(() => {
    return currentMonthTransactions.filter(item => {
      if (filterType !== 'all' && item.type !== filterType) return false;
      if (filterAcc !== 'all' && item.accId !== filterAcc) return false;
      if (filterCat !== 'all' && item.catId !== filterCat) return false;

      if (selectedDay !== null && viewMode === 'calendar') {
        const j = isJalali ? isoToJalali(item.date) : { d: Number(item.date.split('-')[2]) };
        if (j.d !== selectedDay) return false;
      }

      if (search.trim()) {
        const q = search.toLowerCase();
        const noteMatch = (item.note || '').toLowerCase().includes(q);
        const cat = state.meta.categories.find(c => c.id === item.catId);
        const catName = isFa ? (cat?.fa || cat?.name || '') : (cat?.name || cat?.fa || '');
        const catMatch = catName.toLowerCase().includes(q);
        return noteMatch || catMatch;
      }

      return true;
    });
  }, [currentMonthTransactions, filterType, filterAcc, filterCat, selectedDay, viewMode, search, state.meta.categories, isFa, isJalali]);

  // Calendar cells construction
  const calendarCells = useMemo(() => {
    const cells = [];
    // Blank cells before day 1
    for (let i = 0; i < calendarData.firstWeekdayIndex; i++) {
      cells.push({ day: null, key: `empty-${i}` });
    }
    // Days 1 to month length
    for (let d = 1; d <= calendarData.len; d++) {
      cells.push({ day: d, key: `day-${d}` });
    }
    return cells;
  }, [calendarData]);

  const typePills = [
    { id: 'all', label: t('journal.filterAll') },
    { id: 'expense', label: t('transaction.expense') },
    { id: 'income', label: t('transaction.income') },
    { id: 'transfer', label: t('transaction.transfer') },
    { id: 'debt', label: t('transaction.debt') },
  ];

  return (
    <div id="transactions-view" style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
      {/* 1. Header */}
      <h1 style={{ fontSize: '22px', fontWeight: 800, color: 'var(--ink)' }}>
        {t('journal.title')}
      </h1>

      {/* 2. Month Navigator */}
      <div
        style={{
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          background: 'var(--surface-2)',
          borderRadius: '12px',
          padding: '10px 16px',
        }}
      >
        <button onClick={prevMonth} title={t('dashboard.prevMonth')} style={{ color: 'var(--ink-2)', padding: '4px' }}>
          <ChevronRight size={18} />
        </button>

        <span style={{ fontSize: '15px', fontWeight: 700, color: 'var(--ink)' }}>
          {monthName} {yearDisplay}
        </span>

        <button onClick={nextMonth} title={t('dashboard.nextMonth')} style={{ color: 'var(--ink-2)', padding: '4px' }}>
          <ChevronLeft size={18} />
        </button>
      </div>

      {/* 3. Search Bar */}
      <div style={{ position: 'relative' }}>
        <input
          id="input-search-tx"
          type="text"
          value={search}
          onChange={e => setSearch(e.target.value)}
          placeholder={t('journal.searchPlaceholder')}
          aria-label={t('journal.searchPlaceholder')}
          style={{ paddingInlineEnd: '40px', background: 'var(--surface)' }}
        />
        <Search
          size={18}
          color="var(--ink-3)"
          style={{
            position: 'absolute',
            insetInlineEnd: '14px',
            top: '50%',
            transform: 'translateY(-50%)',
            pointerEvents: 'none',
          }}
        />
      </div>

      {/* 4. Filter Chips Row (AC-004) */}
      <div id="filter-type-row" className="chip-row">
        {typePills.map(p => (
          <button
            key={p.id}
            type="button"
            data-type-filter={p.id}
            onClick={() => setFilterType(p.id)}
            className={`chip ${filterType === p.id ? 'active' : ''}`}
          >
            {p.label}
          </button>
        ))}
      </div>

      {/* 5. View Mode Switcher: Calendar | List */}
      <div className="segmented-control" style={{ background: 'var(--surface)' }}>
        <button
          id="btn-view-calendar"
          type="button"
          onClick={() => setViewMode('calendar')}
          className={`segmented-btn ${viewMode === 'calendar' ? 'active' : ''}`}
          style={{ display: 'flex', alignItems: 'center', gap: '6px' }}
        >
          <CalendarIcon size={16} />
          <span>{t('journal.viewCalendar')}</span>
        </button>
        <button
          id="btn-view-list"
          type="button"
          onClick={() => setViewMode('list')}
          className={`segmented-btn ${viewMode === 'list' ? 'active' : ''}`}
          style={{ display: 'flex', alignItems: 'center', gap: '6px' }}
        >
          <ListIcon size={16} />
          <span>{t('journal.viewList')}</span>
        </button>
      </div>

      {/* 6. Secondary Dropdown Filters */}
      <div style={{ display: 'flex', gap: '10px' }}>
        <div style={{ position: 'relative', flex: 1 }}>
          <select
            id="select-filter-acc"
            aria-label={t('journal.allAccounts')}
            value={filterAcc}
            onChange={e => setFilterAcc(e.target.value)}
            style={{
              padding: '10px 14px',
              fontSize: '13px',
              borderRadius: 'var(--radius-pill)',
              background: 'var(--surface)',
              appearance: 'none',
              cursor: 'pointer',
              width: '100%',
            }}
          >
            <option value="all">{t('journal.allAccounts')}</option>
            {state.meta.accounts.map(a => (
              <option key={a.id} value={a.id}>{a.name}</option>
            ))}
          </select>
          <ChevronDown
            size={14}
            color="var(--ink-3)"
            style={{
              position: 'absolute',
              insetInlineEnd: '12px',
              top: '50%',
              transform: 'translateY(-50%)',
              pointerEvents: 'none',
            }}
          />
        </div>

        <div style={{ position: 'relative', flex: 1 }}>
          <select
            id="select-filter-cat"
            aria-label={t('journal.allCategories')}
            value={filterCat}
            onChange={e => setFilterCat(e.target.value)}
            style={{
              padding: '10px 14px',
              fontSize: '13px',
              borderRadius: 'var(--radius-pill)',
              background: 'var(--surface)',
              appearance: 'none',
              cursor: 'pointer',
              width: '100%',
            }}
          >
            <option value="all">{t('journal.allCategories')}</option>
            {state.meta.categories.filter(c => !c.parent).map(c => (
              <option key={c.id} value={c.id}>
                {isFa ? (c.fa || c.name) : (c.name || c.fa)}
              </option>
            ))}
          </select>
          <ChevronDown
            size={14}
            color="var(--ink-3)"
            style={{
              position: 'absolute',
              insetInlineEnd: '12px',
              top: '50%',
              transform: 'translateY(-50%)',
              pointerEvents: 'none',
            }}
          />
        </div>
      </div>

      {/* 7. View Content: Monthly Calendar Grid (AC-005) */}
      {viewMode === 'calendar' && (
        <div
          id="calendar-grid-card"
          style={{
            background: 'var(--surface)',
            border: '1px solid var(--line)',
            borderRadius: 'var(--radius)',
            padding: '16px 12px',
            display: 'flex',
            flexDirection: 'column',
            gap: '10px',
          }}
        >
          {/* Weekday headers */}
          <div
            style={{
              display: 'grid',
              gridTemplateColumns: 'repeat(7, 1fr)',
              textAlign: 'center',
              fontSize: '12px',
              color: 'var(--ink-3)',
              fontWeight: 700,
            }}
          >
            {weekdays.map((w, idx) => (
              <div key={idx} style={{ padding: '4px 0' }}>{w}</div>
            ))}
          </div>

          {/* Days Grid */}
          <div
            id="calendar-grid"
            style={{
              display: 'grid',
              gridTemplateColumns: 'repeat(7, 1fr)',
              gap: '6px',
            }}
          >
            {calendarCells.map(cell => {
              if (cell.day === null) {
                return <div key={cell.key} style={{ minHeight: '48px' }} />;
              }

              const isToday = isCurrentActiveMonth && cell.day === todayParts.d;
              const isSelected = selectedDay === cell.day;
              const hasTx = (txByDay[cell.day] || 0) > 0;

              return (
                <div
                  key={cell.key}
                  data-day={cell.day}
                  className={`calendar-day-cell ${isSelected ? 'selected' : ''}`}
                  onClick={() => setSelectedDay(selectedDay === cell.day ? null : cell.day)}
                  style={{
                    minHeight: '48px',
                    borderRadius: '10px',
                    background: isSelected
                      ? 'var(--surface-3)'
                      : isToday
                        ? 'rgba(52, 183, 143, 0.12)'
                        : 'var(--surface-2)',
                    border: isSelected
                      ? '1.5px solid var(--accent)'
                      : isToday
                        ? '1px solid rgba(52, 183, 143, 0.4)'
                        : '1px solid transparent',
                    display: 'flex',
                    flexDirection: 'column',
                    alignItems: 'center',
                    justifyContent: 'center',
                    cursor: 'pointer',
                    position: 'relative',
                    transition: 'all 0.15s ease',
                  }}
                >
                  <span
                    style={{
                      fontSize: '14px',
                      fontWeight: isToday || isSelected ? 700 : 500,
                      color: isToday ? 'var(--accent)' : 'var(--ink)',
                    }}
                  >
                    {isFa ? toPersianDigits(cell.day) : cell.day}
                  </span>

                  {hasTx && (
                    <span
                      style={{
                        width: '4px',
                        height: '4px',
                        borderRadius: '50%',
                        background: 'var(--accent)',
                        marginTop: '2px',
                      }}
                    />
                  )}
                </div>
              );
            })}
          </div>
        </div>
      )}

      {/* 8. Transactions List Section (AC-004 & AC-006) */}
      <div>
        {selectedDay && viewMode === 'calendar' && (
          <div
            id="day-filter-header"
            style={{
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              marginBottom: '10px',
              padding: '4px 8px',
            }}
          >
            <span style={{ fontSize: '13px', fontWeight: 600, color: 'var(--accent)' }}>
              {t('journal.dayTransactions', {
                day: isFa ? toPersianDigits(selectedDay) : selectedDay,
                month: monthName,
              })}
            </span>
            <button
              id="btn-show-all-days"
              type="button"
              onClick={() => setSelectedDay(null)}
              style={{ fontSize: '12px', color: 'var(--ink-3)' }}
            >
              {t('journal.showAllDays')}
            </button>
          </div>
        )}

        {filteredTransactions.length > 0 ? (
          <div id="transactions-ledger" style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
            {filteredTransactions.map(item => {
              const cat = state.meta.categories.find(c => c.id === item.catId);
              const acc = state.meta.accounts.find(a => a.id === item.accId);
              const isInc = item.type === 'income';

              return (
                <div
                  key={item.id}
                  data-tx-id={item.id}
                  onClick={() => openModal('edit_tx', item)}
                  className="card card-clickable ledger-item"
                  style={{
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'space-between',
                    padding: '12px 14px',
                  }}
                >
                  <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                    <div
                      style={{
                        width: '36px',
                        height: '36px',
                        borderRadius: '10px',
                        background: isInc ? 'rgba(52, 183, 143, 0.15)' : 'rgba(229, 83, 83, 0.15)',
                        color: isInc ? 'var(--income)' : 'var(--expense)',
                        display: 'flex',
                        alignItems: 'center',
                        justifyContent: 'center',
                        fontWeight: 700,
                        fontSize: '14px',
                      }}
                    >
                      {isInc ? '+' : '-'}
                    </div>

                    <div>
                      <div style={{ fontSize: '14px', fontWeight: 600, color: 'var(--ink)' }}>
                        {item.note || (isFa ? (cat?.fa || cat?.name) : (cat?.name || cat?.fa)) || t('journal.transaction')}
                      </div>
                      <div style={{ fontSize: '12px', color: 'var(--ink-3)', marginTop: '2px' }}>
                        {(isFa ? (cat?.fa || cat?.name) : (cat?.name || cat?.fa)) || t('journal.uncategorized')} • {acc?.name || t('journal.account')}
                      </div>
                    </div>
                  </div>

                  <div style={{ textAlign: 'left', display: 'flex', alignItems: 'center', gap: '10px' }}>
                    <div
                      className="num"
                      style={{
                        fontSize: '15px',
                        fontWeight: 700,
                        color: isInc ? 'var(--income)' : 'var(--expense)',
                      }}
                    >
                      {isInc ? '+' : '-'} {formatCurrency(Math.round(item.amount), curCurrency)}
                    </div>

                    <button
                      type="button"
                      className="btn-delete-tx"
                      onClick={e => {
                        e.stopPropagation();
                        deleteTransaction(item.id);
                      }}
                      style={{ color: 'var(--ink-3)', padding: '6px' }}
                      title={t('common.delete')}
                      aria-label={t('common.delete')}
                    >
                      <Trash2 size={16} />
                    </button>
                  </div>
                </div>
              );
            })}
          </div>
        ) : (
          <div
            id="ledger-empty-state"
            className="card"
            style={{
              textAlign: 'center',
              padding: '36px 20px',
              color: 'var(--ink-3)',
              fontSize: '13px',
            }}
          >
            {t('journal.noTransactionsFound')}
          </div>
        )}
      </div>
    </div>
  );
};
