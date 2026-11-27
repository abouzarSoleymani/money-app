import React, { useState, useMemo } from 'react';
import { useApp } from '../../context/AppContext';
import {
  formatCurrency,
  calculateMonthForecast,
  buildMonthlyReportSeries,
  buildCustomRangeSeries,
  computeCategoryBreakdown,
  computeRecurringForecastContext,
  computeMonthComparison,
  computeNetWorthSeries,
  computeYearReview,
} from '../../utils/financial';
import {
  toPersianDigits,
  jalaliMonthLength,
  getCurrentDay,
  getCurrentYearMonth,
  getMonthRange,
  formatShortDate,
  diffDaysISO,
  todayISO,
  JALALI_MONTH_NAMES_FA,
  JALALI_MONTH_NAMES_EN,
  GREGORIAN_MONTH_NAMES_FA,
  GREGORIAN_MONTH_NAMES_EN,
} from '../../utils/jalali';
import { t } from '../../i18n';
import {
  FileText,
  Calendar,
  Sprout,
  BarChart3,
  Table as TableIcon,
} from 'lucide-react';

function niceAxisMax(v: number): number {
  if (v <= 0) return 4;
  const p = Math.pow(10, Math.floor(Math.log10(v)));
  const f = v / p;
  const n = f <= 1 ? 1 : f <= 2 ? 2 : f <= 2.5 ? 2.5 : f <= 5 ? 5 : 10;
  return n * p;
}

function formatCompactAxis(v: number, isFa: boolean): string {
  const abs = Math.abs(v);
  let out: string;
  if (abs >= 1_000_000) {
    const m = Math.round((v / 1_000_000) * 10) / 10;
    out = `${m}M`;
  } else if (abs >= 1_000) {
    const k = Math.round(v / 1_000);
    out = `${k}K`;
  } else {
    out = String(Math.round(v));
  }
  return isFa ? toPersianDigits(out) : out;
}

export const ReportsView: React.FC = () => {
  const { state, allTransactions, openModal, activeMonth, reportCustomRange } = useApp();

  const [rangeMode, setRangeMode] = useState<'6m' | '12m' | 'custom'>('6m');
  const [chartMode, setChartMode] = useState<'chart' | 'table'>('chart');
  const [catType, setCatType] = useState<'expense' | 'income'>('expense');

  const curCurrency = state.meta.settings.currency;
  const isFa = state.meta.settings.lang === 'fa';
  const isJalali = state.meta.settings.calendar === 'jalali';
  const monthCount = rangeMode === '12m' ? 12 : 6;

  const activeCustomRange = useMemo(() => {
    if (reportCustomRange?.from && reportCustomRange?.to) {
      return reportCustomRange;
    }
    const def = getMonthRange(activeMonth.y, activeMonth.m, isJalali);
    return { from: def.from, to: todayISO() >= def.from ? todayISO() : def.to };
  }, [reportCustomRange, activeMonth, isJalali]);

  // Month labels for fixed 6m / 12m windows and Net Worth series
  const monthLabels = useMemo(() => {
    const list: { y: number; m: number; short: string; full: string }[] = [];
    const curM = activeMonth.m;
    const curY = activeMonth.y;
    for (let i = monthCount - 1; i >= 0; i--) {
      let m = curM - i;
      let y = curY;
      while (m <= 0) {
        m += 12;
        y -= 1;
      }
      const fullLabel = isJalali
        ? (isFa ? JALALI_MONTH_NAMES_FA[m - 1] : JALALI_MONTH_NAMES_EN[m - 1])
        : (isFa ? GREGORIAN_MONTH_NAMES_FA[m - 1] : GREGORIAN_MONTH_NAMES_EN[m - 1]);
      const short = isFa ? fullLabel : fullLabel.slice(0, 3);
      list.push({ y, m, short, full: fullLabel });
    }
    return list;
  }, [activeMonth, isJalali, isFa, monthCount]);

  // Cashflow buckets & KPIs
  const cashflowStats = useMemo(() => {
    const isCustom = rangeMode === 'custom';
    const series = isCustom
      ? buildCustomRangeSeries(allTransactions, activeCustomRange.from, activeCustomRange.to, isJalali, isFa)
      : buildMonthlyReportSeries(allTransactions, monthLabels, isJalali);

    let sumInc = 0;
    let sumExp = 0;
    let maxExpense = 0;
    for (const bucket of series) {
      sumInc += bucket.inc;
      sumExp += bucket.exp;
      if (bucket.exp > maxExpense) maxExpense = bucket.exp;
    }

    const activeFrom = series[0]?.from || activeCustomRange.from;
    const activeTo = series[series.length - 1]?.to || activeCustomRange.to;
    const periodDays = Math.max(1, diffDaysISO(activeFrom, activeTo));
    const avgExp = Math.round(sumExp / Math.max(1, monthCount));
    const avgInc = Math.round(sumInc / Math.max(1, monthCount));
    const dailyAvg = isCustom ? Math.round(sumExp / periodDays) : Math.round(avgExp / 30);
    const savingsRate = sumInc > 0 ? Math.max(0, Math.round(((sumInc - sumExp) / sumInc) * 100)) : 0;
    const rawMax = Math.max(...series.map(d => Math.max(d.inc, d.exp)), 0);
    const axisMax = niceAxisMax(rawMax);

    return {
      series,
      isCustom,
      activeFrom,
      activeTo,
      avgExp,
      avgInc,
      dailyAvg,
      maxExpense,
      axisMax,
      savingsRate,
      sumExp,
      sumInc,
    };
  }, [rangeMode, allTransactions, activeCustomRange, monthLabels, monthCount, isJalali, isFa]);

  // Month forecast calculation (past months: daysLeft = 0; future months: no daily inflation)
  const totalDays = isJalali
    ? jalaliMonthLength(activeMonth.y, activeMonth.m)
    : new Date(activeMonth.y, activeMonth.m, 0).getDate();
  const currentYM = getCurrentYearMonth(isJalali);
  const isCurrentMonth = activeMonth.y === currentYM.y && activeMonth.m === currentYM.m;
  const isPastMonth = activeMonth.y < currentYM.y || (activeMonth.y === currentYM.y && activeMonth.m < currentYM.m);

  const effectiveDay = isPastMonth ? totalDays : (isCurrentMonth ? getCurrentDay(isJalali) : 0);
  const daysLeft = isPastMonth ? 0 : Math.max(0, totalDays - effectiveDay);

  const curMonthRange = getMonthRange(activeMonth.y, activeMonth.m, isJalali);
  const curMonthTransactions = useMemo(
    () => allTransactions.filter(tx => tx.date >= curMonthRange.from && tx.date <= curMonthRange.to),
    [allTransactions, curMonthRange.from, curMonthRange.to]
  );

  const { curMonthExp, curMonthInc } = useMemo(() => {
    let exp = 0;
    let inc = 0;
    for (const tx of curMonthTransactions) {
      const amt = Math.round(tx.amount) || 0;
      if (tx.type === 'expense') exp += amt;
      else if (tx.type === 'income') inc += amt;
    }
    return { curMonthExp: Math.round(exp), curMonthInc: Math.round(inc) };
  }, [curMonthTransactions]);

  const forecast = useMemo(() => {
    const recCtx = computeRecurringForecastContext(
      state.meta.recurring || [],
      curMonthTransactions,
      activeMonth.y,
      activeMonth.m,
      effectiveDay,
      isPastMonth,
      isCurrentMonth,
      isJalali
    );
    return calculateMonthForecast({
      dayOfMonth: effectiveDay,
      totalDaysInMonth: totalDays,
      totalSpent: curMonthExp,
      recurringSpent: recCtx.recurringSpent,
      upcomingBillsRemaining: recCtx.upcomingBillsRemaining,
      totalIncome: curMonthInc,
      monthlyBudget: state.meta.settings.budget || 0,
    });
  }, [
    state.meta.recurring,
    state.meta.settings.budget,
    curMonthTransactions,
    activeMonth.y,
    activeMonth.m,
    effectiveDay,
    isPastMonth,
    isCurrentMonth,
    isJalali,
    totalDays,
    curMonthExp,
    curMonthInc,
  ]);

  // Category share breakdown (scoped to active custom range when in custom mode, otherwise activeMonth)
  const shareScopedTransactions = useMemo(() => {
    if (rangeMode === 'custom') {
      return allTransactions.filter(
        tx => tx.date >= cashflowStats.activeFrom && tx.date <= cashflowStats.activeTo
      );
    }
    return curMonthTransactions;
  }, [rangeMode, allTransactions, cashflowStats.activeFrom, cashflowStats.activeTo, curMonthTransactions]);

  const { items: categoryBreakdown, total: categoryTotal } = useMemo(
    () => computeCategoryBreakdown(shareScopedTransactions, state.meta.categories, catType, isFa),
    [shareScopedTransactions, state.meta.categories, catType, isFa]
  );

  const hasCategoryData = categoryBreakdown.length > 0;
  const donutRadius = 46;
  const donutCircumference = 2 * Math.PI * donutRadius;

  const donutSegments = useMemo(() => {
    let offset = 0;
    return categoryBreakdown.map(item => {
      const ratio = categoryTotal > 0 ? item.amount / categoryTotal : 0;
      const dashLen = Math.max(0, ratio * donutCircumference);
      const dashOffset = -offset;
      offset += dashLen;
      return { ...item, dashLen, dashOffset };
    });
  }, [categoryBreakdown, categoryTotal, donutCircumference]);

  // Section 6: Month-over-Month Comparison
  const monthComparison = useMemo(
    () => computeMonthComparison(allTransactions, state.meta.categories, activeMonth.y, activeMonth.m, isJalali, isFa),
    [allTransactions, state.meta.categories, activeMonth.y, activeMonth.m, isJalali, isFa]
  );

  // Section 7: Net Worth Historical Trend
  const netWorthSeries = useMemo(
    () => computeNetWorthSeries(state.meta.accounts || [], state.meta.assets || [], allTransactions, monthLabels, isJalali),
    [state.meta.accounts, state.meta.assets, allTransactions, monthLabels, isJalali]
  );

  // Section 8: Year in Review
  const yearReview = useMemo(
    () => computeYearReview(allTransactions, state.meta.categories, activeMonth.y, isJalali, isFa),
    [allTransactions, state.meta.categories, activeMonth.y, isJalali, isFa]
  );

  const handlePrintPdf = () => {
    window.print();
  };

  const formatPct = (val: number): string => {
    return isFa ? `${toPersianDigits(val)}٪` : `${val}%`;
  };

  // SVG Chart dimensions matching Reference RTE-003
  const barW = 560;
  const barH = 200;
  const padL = 48;
  const padR = 10;
  const padT = 14;
  const padB = 26;
  const plotW = barW - padL - padR;
  const plotH = barH - padT - padB;
  const colCount = Math.max(1, cashflowStats.series.length);
  const groupW = plotW / colCount;
  const singleBarW = Math.max(3, Math.min(14, Math.floor((groupW - 4) / 2) - 1));
  const barGap = colCount > 14 ? 1 : 3;
  const labelEvery = colCount > 12 ? Math.ceil(colCount / 8) : 1;

  // Net worth SVG geometry
  const nwW = 560;
  const nwH = 140;
  const nwPadL = 52;
  const nwPadR = 12;
  const nwPadT = 12;
  const nwPadB = 24;
  const nwPlotW = nwW - nwPadL - nwPadR;
  const nwPlotH = nwH - nwPadT - nwPadB;
  const nwVals = netWorthSeries.map(p => p.value);
  const nwMin = Math.min(...nwVals, 0);
  const nwRawMax = Math.max(...nwVals, 1);
  const nwMax = nwRawMax - nwMin < 2 ? nwMin + 2 : nwRawMax;
  const nwX = (i: number) => nwPadL + (netWorthSeries.length > 1 ? (nwPlotW * i) / (netWorthSeries.length - 1) : nwPlotW / 2);
  const nwY = (v: number) => nwPadT + nwPlotH - ((v - nwMin) / (nwMax - nwMin)) * nwPlotH;
  const nwLinePath = netWorthSeries
    .map((p, i) => `${i === 0 ? 'M' : 'L'}${nwX(i).toFixed(1)} ${nwY(p.value).toFixed(1)}`)
    .join(' ');
  const nwAreaPath = netWorthSeries.length > 0
    ? `${nwLinePath} L${nwX(netWorthSeries.length - 1).toFixed(1)} ${(nwPadT + nwPlotH).toFixed(1)} L${nwX(0).toFixed(1)} ${(nwPadT + nwPlotH).toFixed(1)} Z`
    : '';

  const customChipText = rangeMode === 'custom' && reportCustomRange
    ? t('reports.customRangeLabel', {
        from: formatShortDate(reportCustomRange.from, isJalali, isFa),
        to: formatShortDate(reportCustomRange.to, isJalali, isFa),
      })
    : t('reports.rangeCustom');

  return (
    <div id="reports-view" style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
      {/* 1. Header with Range Chips & PDF button */}
      <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
        <h1
          style={{
            fontFamily: 'var(--display)',
            fontSize: '30px',
            fontWeight: 600,
            lineHeight: 1.2,
            color: 'var(--ink)',
          }}
        >
          {t('reports.title')}
        </h1>

        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', flexWrap: 'wrap', gap: '8px' }}>
          <div
            role="radiogroup"
            data-action="range"
            aria-label={t('reports.rangeGroupLabel')}
            style={{ display: 'flex', flexWrap: 'wrap', gap: '8px' }}
          >
            <button
              type="button"
              role="radio"
              aria-checked={rangeMode === '6m'}
              data-range-btn="6m"
              onClick={() => setRangeMode('6m')}
              className={`chip ${rangeMode === '6m' ? 'active' : ''}`}
              style={{ padding: '7px 14px', fontSize: '13px' }}
            >
              {t('reports.range6m')}
            </button>

            <button
              type="button"
              role="radio"
              aria-checked={rangeMode === '12m'}
              data-range-btn="12m"
              onClick={() => setRangeMode('12m')}
              className={`chip ${rangeMode === '12m' ? 'active' : ''}`}
              style={{ padding: '7px 14px', fontSize: '13px' }}
            >
              {t('reports.range12m')}
            </button>

            <button
              type="button"
              role="radio"
              aria-checked={rangeMode === 'custom'}
              data-range-btn="custom"
              onClick={() => {
                setRangeMode('custom');
                openModal('date_range');
              }}
              className={`chip ${rangeMode === 'custom' ? 'active' : ''}`}
              style={{ padding: '7px 14px', fontSize: '13px', display: 'flex', alignItems: 'center', gap: '6px' }}
            >
              <Calendar size={14} />
              <span>{customChipText}</span>
            </button>
          </div>

          <button
            type="button"
            data-action="export-pdf"
            onClick={handlePrintPdf}
            className="chip"
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: '6px',
              padding: '7px 14px',
              fontSize: '13px',
              fontWeight: 600,
              color: 'var(--ink)',
            }}
          >
            <FileText size={14} />
            <span>{t('reports.exportPdf')}</span>
          </button>
        </div>
      </div>

      {/* 2. KPIs Grid (2x2 matching Reference tiles) */}
      <div
        id="reports-kpi-grid"
        style={{ display: 'grid', gridTemplateColumns: 'repeat(2, minmax(0, 1fr))', gap: '10px' }}
      >
        <div className="card" style={{ padding: '12px 14px' }}>
          <div style={{ fontSize: '12px', color: 'var(--ink-2)' }}>
            {cashflowStats.isCustom ? t('reports.totalExpense') : t('reports.avgMonthlyExpense')}
          </div>
          <div className="num" style={{ fontSize: '18px', fontWeight: 800, color: 'var(--ink)', marginTop: '4px' }}>
            {formatCurrency(cashflowStats.isCustom ? cashflowStats.sumExp : cashflowStats.avgExp, curCurrency, false, isFa)}
          </div>
          <div style={{ fontSize: '11px', color: 'var(--ink-3)', marginTop: '2px' }}>
            {formatCurrency(cashflowStats.dailyAvg, curCurrency, false, isFa)} {t('reports.daily')}
          </div>
        </div>

        <div className="card" style={{ padding: '12px 14px' }}>
          <div style={{ fontSize: '12px', color: 'var(--ink-2)' }}>
            {cashflowStats.isCustom ? t('reports.totalIncome') : t('reports.avgMonthlyIncome')}
          </div>
          <div className="num" style={{ fontSize: '18px', fontWeight: 800, color: 'var(--ink)', marginTop: '4px' }}>
            {formatCurrency(cashflowStats.isCustom ? cashflowStats.sumInc : cashflowStats.avgInc, curCurrency, false, isFa)}
          </div>
        </div>

        <div className="card" style={{ padding: '12px 14px' }}>
          <div style={{ fontSize: '12px', color: 'var(--ink-2)' }}>
            {t('reports.maxExpense')}
          </div>
          <div className="num" style={{ fontSize: '18px', fontWeight: 800, color: 'var(--ink)', marginTop: '4px' }}>
            {cashflowStats.maxExpense > 0 ? formatCurrency(cashflowStats.maxExpense, curCurrency, false, isFa) : '—'}
          </div>
        </div>

        <div className="card" style={{ padding: '12px 14px' }}>
          <div style={{ fontSize: '12px', color: 'var(--ink-2)' }}>
            {t('reports.savingsRate')}
          </div>
          <div className="num" style={{ fontSize: '18px', fontWeight: 800, color: 'var(--accent)', marginTop: '4px' }}>
            {formatPct(cashflowStats.savingsRate)}
          </div>
          <div style={{ fontSize: '11px', color: 'var(--ink-3)', marginTop: '2px' }}>
            {t('reports.ofIncome')}
          </div>
        </div>
      </div>

      {/* 3. Monthly Cashflow Section (SVG Chart / Accessible Table) */}
      <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <span style={{ fontSize: '16px', fontWeight: 700, color: 'var(--ink)' }}>
            {cashflowStats.isCustom ? t('reports.trendRange') : t('reports.monthlyCashflow')}
          </span>

          <div className="segmented-control" style={{ background: 'var(--surface-2)', padding: '3px', width: '156px' }}>
            <button
              id="btn-report-chart"
              type="button"
              data-action="repview"
              data-view="chart"
              onClick={() => setChartMode('chart')}
              className={`segmented-btn ${chartMode === 'chart' ? 'active' : ''}`}
              style={{ padding: '5px 8px', fontSize: '12px', display: 'flex', alignItems: 'center', gap: '4px' }}
            >
              <BarChart3 size={14} />
              <span>{t('reports.chart')}</span>
            </button>
            <button
              id="btn-report-table"
              type="button"
              data-action="repview"
              data-view="table"
              onClick={() => setChartMode('table')}
              className={`segmented-btn ${chartMode === 'table' ? 'active' : ''}`}
              style={{ padding: '5px 8px', fontSize: '12px', display: 'flex', alignItems: 'center', gap: '4px' }}
            >
              <TableIcon size={14} />
              <span>{t('reports.table')}</span>
            </button>
          </div>
        </div>

        <div id="cashflow-card" className="card" style={{ display: 'flex', flexDirection: 'column', gap: '10px', padding: '12px 14px' }}>
          {chartMode === 'chart' ? (
            <div id="cashflow-chart-container" style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
              <div id="cashflow-bar-chart" dir="ltr" style={{ width: '100%' }}>
                <svg
                  viewBox={`0 0 ${barW} ${barH}`}
                  width="100%"
                  role="img"
                  aria-label={cashflowStats.isCustom ? t('reports.trendRange') : t('reports.monthlyCashflow')}
                  style={{ display: 'block', height: 'auto', overflow: 'visible' }}
                >
                  {[0, 1, 2, 3, 4].map(tickIdx => {
                    const val = (cashflowStats.axisMax / 4) * tickIdx;
                    const yy = padT + plotH - (val / cashflowStats.axisMax) * plotH;
                    return (
                      <g key={tickIdx}>
                        <line
                          x1={padL}
                          x2={barW - padR}
                          y1={yy}
                          y2={yy}
                          stroke={tickIdx === 0 ? 'var(--axis)' : 'var(--grid)'}
                          strokeWidth="1"
                        />
                        <text
                          x={padL - 6}
                          y={yy + 4}
                          textAnchor="end"
                          fill="var(--ink-3)"
                          fontSize="10"
                        >
                          {formatCompactAxis(val, isFa)}
                        </text>
                      </g>
                    );
                  })}

                  {cashflowStats.series.map((bucket, idx) => {
                    const cx = padL + groupW * idx + groupW / 2;
                    const xInc = cx - singleBarW - barGap / 2;
                    const xExp = cx + barGap / 2;
                    const incH = Math.max(2, (bucket.inc / cashflowStats.axisMax) * plotH);
                    const expH = Math.max(2, (bucket.exp / cashflowStats.axisMax) * plotH);
                    const yInc = padT + plotH - incH;
                    const yExp = padT + plotH - expH;

                    return (
                      <g key={idx} data-month-col={idx}>
                        <rect
                          className="bar-inc"
                          x={xInc}
                          y={yInc}
                          width={singleBarW}
                          height={incH}
                          rx={Math.min(3, singleBarW / 2)}
                          fill="var(--income)"
                        >
                          <title>{`${bucket.title} — ${t('reports.income')}: ${formatCurrency(bucket.inc, curCurrency, false, isFa)}`}</title>
                        </rect>
                        <rect
                          className="bar-exp"
                          x={xExp}
                          y={yExp}
                          width={singleBarW}
                          height={expH}
                          rx={Math.min(3, singleBarW / 2)}
                          fill="var(--expense)"
                        >
                          <title>{`${bucket.title} — ${t('reports.expense')}: ${formatCurrency(bucket.exp, curCurrency, false, isFa)}`}</title>
                        </rect>
                        {idx % labelEvery === 0 && (
                          <text
                            x={cx}
                            y={barH - 6}
                            textAnchor="middle"
                            fill="var(--ink-3)"
                            fontSize={colCount > 8 ? '9.5' : '11'}
                          >
                            {bucket.label}
                          </text>
                        )}
                      </g>
                    );
                  })}
                </svg>
              </div>

              {/* Legend */}
              <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'flex-start', gap: '16px', fontSize: '12px', paddingInlineStart: '6px' }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                  <span style={{ width: '9px', height: '9px', borderRadius: '3px', background: 'var(--income)' }} />
                  <span style={{ color: 'var(--ink-2)' }}>{t('reports.income')}</span>
                </div>
                <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                  <span style={{ width: '9px', height: '9px', borderRadius: '3px', background: 'var(--expense)' }} />
                  <span style={{ color: 'var(--ink-2)' }}>{t('reports.expense')}</span>
                </div>
              </div>
            </div>
          ) : (
            <div style={{ overflowX: 'auto' }}>
              <table
                id="reports-data-table"
                style={{
                  width: '100%',
                  borderCollapse: 'collapse',
                  fontSize: '13px',
                  textAlign: 'start',
                }}
              >
                <thead>
                  <tr style={{ borderBottom: '1px solid var(--line)', color: 'var(--ink-2)' }}>
                    <th scope="col" style={{ padding: '8px 4px', fontWeight: 600 }}>
                      {cashflowStats.isCustom ? t('reports.period') : t('reports.month')}
                    </th>
                    <th scope="col" style={{ padding: '8px 4px', fontWeight: 600, color: 'var(--income-ink)' }}>{t('reports.income')}</th>
                    <th scope="col" style={{ padding: '8px 4px', fontWeight: 600, color: 'var(--expense-ink)' }}>{t('reports.expense')}</th>
                    <th scope="col" style={{ padding: '8px 4px', fontWeight: 600 }}>{t('reports.net')}</th>
                  </tr>
                </thead>
                <tbody>
                  {cashflowStats.series.map((bucket, idx) => (
                    <tr key={idx} style={{ borderBottom: '1px solid var(--surface-2)' }}>
                      <td style={{ padding: '10px 4px', fontWeight: 600 }}>{bucket.title}</td>
                      <td className="num" style={{ padding: '10px 4px', color: 'var(--income-ink)' }}>
                        {formatCurrency(bucket.inc, curCurrency, false, isFa)}
                      </td>
                      <td className="num" style={{ padding: '10px 4px', color: 'var(--expense-ink)' }}>
                        {formatCurrency(bucket.exp, curCurrency, false, isFa)}
                      </td>
                      <td
                        className="num"
                        style={{
                          padding: '10px 4px',
                          fontWeight: 700,
                          color: bucket.net >= 0 ? 'var(--income-ink)' : 'var(--expense-ink)',
                        }}
                      >
                        {formatCurrency(bucket.net, curCurrency, true, isFa)}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </div>
      </div>

      {/* 4. Category Share Breakdown */}
      <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <span style={{ fontSize: '16px', fontWeight: 700, color: 'var(--ink)' }}>
            {catType === 'expense' ? t('reports.categoryShareExpense') : t('reports.categoryShareIncome')}
          </span>

          <div
            role="radiogroup"
            data-action="repshare"
            aria-label={t('reports.shareGroupLabel')}
            className="segmented-control"
            style={{ background: 'var(--surface-2)', padding: '3px', width: '156px' }}
          >
            <button
              type="button"
              role="radio"
              aria-checked={catType === 'expense'}
              data-share-btn="expense"
              onClick={() => setCatType('expense')}
              className={`segmented-btn ${catType === 'expense' ? 'active' : ''}`}
              style={{ padding: '5px 8px', fontSize: '12px' }}
            >
              {t('reports.expense')}
            </button>
            <button
              type="button"
              role="radio"
              aria-checked={catType === 'income'}
              data-share-btn="income"
              onClick={() => setCatType('income')}
              className={`segmented-btn ${catType === 'income' ? 'active' : ''}`}
              style={{ padding: '5px 8px', fontSize: '12px' }}
            >
              {t('reports.income')}
            </button>
          </div>
        </div>

        <div id="category-share-card" className="card" style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
          {hasCategoryData ? (
            <div style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', gap: '20px' }}>
              {/* SVG Donut Chart */}
              <div
                id="category-share-donut"
                style={{
                  position: 'relative',
                  width: '140px',
                  height: '140px',
                  flexShrink: 0,
                  marginInline: 'auto',
                }}
              >
                <svg
                  viewBox="0 0 120 120"
                  width="140"
                  height="140"
                  role="img"
                  aria-label={catType === 'expense' ? t('reports.categoryShareExpense') : t('reports.categoryShareIncome')}
                >
                  <circle
                    cx="60"
                    cy="60"
                    r={donutRadius}
                    fill="none"
                    stroke="var(--surface-2)"
                    strokeWidth="14"
                  />
                  {donutSegments.map(seg => (
                    <circle
                      key={seg.catId}
                      data-donut-slice={seg.catId}
                      cx="60"
                      cy="60"
                      r={donutRadius}
                      fill="none"
                      stroke={seg.color}
                      strokeWidth="14"
                      strokeDasharray={`${seg.dashLen} ${Math.max(0, donutCircumference - seg.dashLen)}`}
                      strokeDashoffset={seg.dashOffset}
                      transform="rotate(-90 60 60)"
                    />
                  ))}
                </svg>
                <div
                  style={{
                    position: 'absolute',
                    inset: 0,
                    display: 'flex',
                    flexDirection: 'column',
                    alignItems: 'center',
                    justifyContent: 'center',
                    pointerEvents: 'none',
                    textAlign: 'center',
                    padding: '12px',
                  }}
                >
                  <span style={{ fontSize: '11px', color: 'var(--ink-2)', fontWeight: 600 }}>
                    {catType === 'expense' ? t('reports.expense') : t('reports.income')}
                  </span>
                  <span className="num" style={{ fontSize: '12px', color: 'var(--ink)', fontWeight: 800, marginTop: '2px' }}>
                    {formatCurrency(categoryTotal, curCurrency, false, isFa)}
                  </span>
                </div>
              </div>

              {/* Category Breakdown List */}
              <div id="category-share-list" style={{ flex: '1 1 220px', minWidth: 0, display: 'flex', flexDirection: 'column', gap: '12px' }}>
                {categoryBreakdown.map(item => (
                  <div key={item.catId} className="category-share-item" style={{ display: 'flex', flexDirection: 'column', gap: '4px' }}>
                    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: '8px' }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                        <div style={{ width: '10px', height: '10px', borderRadius: '50%', background: item.color }} />
                        <span style={{ fontSize: '13px', fontWeight: 600 }}>{item.catName}</span>
                      </div>
                      <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                        <span style={{ fontSize: '12px', color: 'var(--ink-2)', fontWeight: 700 }}>{item.formattedShare}</span>
                        <span className="num" style={{ fontSize: '13px', fontWeight: 600 }}>{formatCurrency(item.amount, curCurrency, false, isFa)}</span>
                      </div>
                    </div>
                    <div style={{ width: '100%', height: '6px', borderRadius: '3px', background: 'var(--surface-2)', overflow: 'hidden' }}>
                      <div
                        style={{
                          width: `${Math.min(100, Math.max(2, item.pct))}%`,
                          height: '100%',
                          borderRadius: '3px',
                          background: item.color,
                          transition: 'width 0.3s ease',
                        }}
                      />
                    </div>
                  </div>
                ))}
              </div>
            </div>
          ) : (
            <div
              id="category-share-empty"
              style={{
                display: 'flex',
                flexDirection: 'column',
                alignItems: 'center',
                justifyContent: 'center',
                padding: '32px 20px',
                gap: '12px',
                textAlign: 'center',
              }}
            >
              <div
                style={{
                  width: '48px',
                  height: '48px',
                  borderRadius: '50%',
                  background: 'var(--accent-soft)',
                  color: 'var(--accent-soft-ink)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                }}
              >
                <Sprout size={26} />
              </div>
              <div style={{ fontSize: '13px', color: 'var(--ink-2)' }}>
                {catType === 'expense' ? t('reports.noExpenseThisMonth') : t('reports.noIncomeThisMonth')}
              </div>
            </div>
          )}
        </div>
      </div>

      {/* 5. Month-End Forecast */}
      <div id="month-end-forecast-section" style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <span style={{ fontSize: '16px', fontWeight: 700, color: 'var(--ink)' }}>
            {t('reports.monthEndForecast')}
          </span>
          <span style={{ fontSize: '12px', color: 'var(--ink-2)' }}>
            {t('reports.daysLeft', { days: isFa ? toPersianDigits(daysLeft) : daysLeft })}
          </span>
        </div>

        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2, minmax(0, 1fr))', gap: '10px' }}>
          <div className="card" style={{ padding: '12px 14px' }}>
            <div style={{ fontSize: '12px', color: 'var(--ink-2)' }}>
              {t('reports.projectedSavings')}
            </div>
            <div
              className="num"
              style={{
                fontSize: '18px',
                fontWeight: 800,
                color: forecast.projectedSavings >= 0 ? 'var(--accent)' : 'var(--expense-ink)',
                marginTop: '4px',
              }}
            >
              {formatCurrency(forecast.projectedSavings, curCurrency, false, isFa)}
            </div>
          </div>

          <div className="card" style={{ padding: '12px 14px' }}>
            <div style={{ fontSize: '12px', color: 'var(--ink-2)' }}>
              {t('reports.projectedExpense')}
            </div>
            <div className="num" style={{ fontSize: '18px', fontWeight: 800, color: 'var(--ink)', marginTop: '4px' }}>
              {formatCurrency(forecast.projectedExpense, curCurrency, false, isFa)}
            </div>
          </div>
        </div>

        <div style={{ fontSize: '11.5px', color: 'var(--ink-3)', lineHeight: 1.5, padding: '0 4px' }}>
          {t('reports.forecastBasis')}
        </div>
      </div>

      {/* 6. Comparison with Previous Month (Real Data + Empty State) */}
      <div id="prev-month-comparison-section" style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
        <span style={{ fontSize: '16px', fontWeight: 700, color: 'var(--ink)' }}>
          {t('reports.prevMonthComparison')}
        </span>
        {monthComparison.hasPrevExpenses ? (
          <div id="prev-month-comparison-card" className="card" style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', flexWrap: 'wrap', gap: '8px', fontSize: '13px' }}>
              <span>
                {t('reports.thisMonth')}{' '}
                <strong className="num">{formatCurrency(monthComparison.currentTotal, curCurrency, false, isFa)}</strong>
              </span>
              <span>
                {t('reports.prevMonth')}{' '}
                <strong className="num" style={{ color: 'var(--ink-2)' }}>
                  {formatCurrency(monthComparison.prevTotal, curCurrency, false, isFa)}
                </strong>
              </span>
              <span
                id="prev-month-delta"
                className="num"
                style={{
                  fontWeight: 700,
                  color: monthComparison.deltaPct > 0 ? 'var(--expense-ink)' : 'var(--income-ink)',
                }}
              >
                {monthComparison.deltaPct > 0 ? '+' : ''}
                {formatPct(monthComparison.deltaPct)}
              </span>
            </div>

            <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
              {(() => {
                const maxCatAmt = Math.max(
                  1,
                  ...monthComparison.items.map(i => Math.max(i.currentAmount, i.prevAmount))
                );
                return monthComparison.items.map(item => (
                  <div key={item.catId} className="mom-item" style={{ display: 'flex', flexDirection: 'column', gap: '4px' }}>
                    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', fontSize: '12.5px' }}>
                      <span style={{ fontWeight: 600 }}>{item.catName}</span>
                      <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                        <span
                          className="num"
                          style={{
                            fontWeight: 700,
                            color: item.deltaPct === null
                              ? 'var(--ink-3)'
                              : item.deltaPct > 0
                                ? 'var(--expense-ink)'
                                : 'var(--income-ink)',
                          }}
                        >
                          {item.deltaPct === null ? '—' : `${item.deltaPct > 0 ? '+' : ''}${formatPct(item.deltaPct)}`}
                        </span>
                        <span className="num" style={{ fontWeight: 600 }}>
                          {formatCurrency(item.currentAmount, curCurrency, false, isFa)}
                        </span>
                      </div>
                    </div>
                    <div style={{ display: 'flex', flexDirection: 'column', gap: '3px' }}>
                      <div style={{ width: `${Math.max(2, (item.currentAmount / maxCatAmt) * 100)}%`, height: '5px', borderRadius: '3px', background: item.color }} />
                      <div style={{ width: `${Math.max(2, (item.prevAmount / maxCatAmt) * 100)}%`, height: '5px', borderRadius: '3px', background: 'var(--surface-3)' }} />
                    </div>
                  </div>
                ));
              })()}
            </div>
          </div>
        ) : (
          <div
            className="card"
            style={{
              textAlign: 'center',
              padding: '24px 16px',
              color: 'var(--ink-2)',
              fontSize: '13px',
            }}
          >
            {t('reports.needPrevMonthData')}
          </div>
        )}
      </div>

      {/* 7. Total Balance Trend (Real End-of-Month SVG Chart) */}
      <div id="net-worth-trend-section" style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
        <span style={{ fontSize: '16px', fontWeight: 700, color: 'var(--ink)' }}>
          {t('reports.netWorthTrend')}
        </span>
        <div className="card" style={{ display: 'flex', flexDirection: 'column', gap: '10px', padding: '14px' }}>
          <div id="net-worth-chart" dir="ltr" style={{ width: '100%' }}>
            <svg
              viewBox={`0 0 ${nwW} ${nwH}`}
              width="100%"
              role="img"
              aria-label={t('reports.netWorthTrend')}
              style={{ display: 'block', height: 'auto', overflow: 'visible' }}
            >
              {[nwMin, (nwMin + nwMax) / 2, nwMax].map((val, idx) => {
                const yy = nwY(val);
                return (
                  <g key={idx}>
                    <line
                      x1={nwPadL}
                      x2={nwW - nwPadR}
                      y1={yy}
                      y2={yy}
                      stroke="var(--grid)"
                      strokeWidth="1"
                    />
                    <text x={nwPadL - 6} y={yy + 4} textAnchor="end" fill="var(--ink-3)" fontSize="10">
                      {formatCompactAxis(val, isFa)}
                    </text>
                  </g>
                );
              })}

              {nwAreaPath && (
                <path d={nwAreaPath} fill="var(--accent)" fillOpacity="0.12" />
              )}
              {nwLinePath && (
                <path d={nwLinePath} fill="none" stroke="var(--accent)" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" />
              )}
              {netWorthSeries.map((pt, idx) => (
                <g key={idx}>
                  <circle cx={nwX(idx)} cy={nwY(pt.value)} r="3.5" fill="var(--accent)">
                    <title>{`${pt.label}: ${formatCurrency(pt.value, curCurrency, false, isFa)}`}</title>
                  </circle>
                  {(idx % Math.max(1, Math.ceil(netWorthSeries.length / 6)) === 0 || idx === netWorthSeries.length - 1) && (
                    <text x={nwX(idx)} y={nwH - 4} textAnchor="middle" fill="var(--ink-3)" fontSize="10.5">
                      {pt.label}
                    </text>
                  )}
                </g>
              ))}
            </svg>
          </div>

          <div style={{ fontSize: '11.5px', color: 'var(--ink-3)', textAlign: 'center' }}>
            {t('reports.netWorthDisclaimer')}
          </div>
        </div>
      </div>

      {/* 8. Year in Review (Real Annual Summary + Empty State) */}
      <div id="year-review-section" style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
        <span style={{ fontSize: '16px', fontWeight: 700, color: 'var(--ink)' }}>
          {t('reports.yearReview', { year: (isJalali && isFa) ? toPersianDigits(activeMonth.y) : activeMonth.y })}
        </span>
        {yearReview.hasData ? (
          <div id="year-review-card" style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2, minmax(0, 1fr))', gap: '10px' }}>
              <div className="card" style={{ padding: '12px 14px' }}>
                <div style={{ fontSize: '12px', color: 'var(--ink-2)' }}>{t('reports.yrIncome')}</div>
                <div className="num" style={{ fontSize: '16px', fontWeight: 800, color: 'var(--income-ink)', marginTop: '4px' }}>
                  {formatCurrency(yearReview.totalIncome, curCurrency, false, isFa)}
                </div>
              </div>
              <div className="card" style={{ padding: '12px 14px' }}>
                <div style={{ fontSize: '12px', color: 'var(--ink-2)' }}>{t('reports.yrExpense')}</div>
                <div className="num" style={{ fontSize: '16px', fontWeight: 800, color: 'var(--expense-ink)', marginTop: '4px' }}>
                  {formatCurrency(yearReview.totalExpense, curCurrency, false, isFa)}
                </div>
              </div>
              <div className="card" style={{ padding: '12px 14px' }}>
                <div style={{ fontSize: '12px', color: 'var(--ink-2)' }}>{t('reports.yrSaved')}</div>
                <div
                  className="num"
                  style={{
                    fontSize: '16px',
                    fontWeight: 800,
                    color: yearReview.netSaved >= 0 ? 'var(--income-ink)' : 'var(--expense-ink)',
                    marginTop: '4px',
                  }}
                >
                  {formatCurrency(yearReview.netSaved, curCurrency, true, isFa)}
                </div>
                <div style={{ fontSize: '11px', color: 'var(--ink-3)', marginTop: '2px' }}>
                  {formatPct(yearReview.savingsRate)} {t('reports.ofIncome')}
                </div>
              </div>
              <div className="card" style={{ padding: '12px 14px' }}>
                <div style={{ fontSize: '12px', color: 'var(--ink-2)' }}>{t('reports.yrAvgExp')}</div>
                <div className="num" style={{ fontSize: '16px', fontWeight: 800, color: 'var(--ink)', marginTop: '4px' }}>
                  {formatCurrency(yearReview.avgMonthlyExpense, curCurrency, false, isFa)}
                </div>
              </div>
            </div>

            <div className="card" style={{ display: 'flex', flexDirection: 'column', gap: '8px', fontSize: '12.5px' }}>
              {yearReview.bestMonth && (
                <div style={{ display: 'flex', justifyContent: 'space-between', gap: '8px' }}>
                  <span style={{ color: 'var(--ink-2)' }}>{t('reports.yrBest')}</span>
                  <strong className="num" style={{ color: 'var(--income-ink)' }}>
                    {yearReview.bestMonth.name} · {formatCurrency(yearReview.bestMonth.net, curCurrency, true, isFa)}
                  </strong>
                </div>
              )}
              {yearReview.worstMonth && (
                <div style={{ display: 'flex', justifyContent: 'space-between', gap: '8px' }}>
                  <span style={{ color: 'var(--ink-2)' }}>{t('reports.yrWorst')}</span>
                  <strong className="num" style={{ color: 'var(--expense-ink)' }}>
                    {yearReview.worstMonth.name} · {formatCurrency(yearReview.worstMonth.net, curCurrency, true, isFa)}
                  </strong>
                </div>
              )}
              {yearReview.topCategories.length > 0 && (
                <div style={{ display: 'flex', justifyContent: 'space-between', gap: '8px', flexWrap: 'wrap' }}>
                  <span style={{ color: 'var(--ink-2)' }}>{t('reports.yrTop')}</span>
                  <strong className="num">
                    {yearReview.topCategories
                      .map(c => `${c.catName}: ${formatCurrency(c.amount, curCurrency, false, isFa)}`)
                      .join(' · ')}
                  </strong>
                </div>
              )}
            </div>
          </div>
        ) : (
          <div
            className="card"
            style={{
              textAlign: 'center',
              padding: '24px 16px',
              color: 'var(--ink-2)',
              fontSize: '13px',
            }}
          >
            {t('reports.noDataForYear')}
          </div>
        )}
      </div>
    </div>
  );
};
