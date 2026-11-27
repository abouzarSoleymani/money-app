import {
  toPersianDigits,
  isoToJalali,
  dateToParts,
  getMonthRange,
  addMonths,
  addDaysISO,
  diffDaysISO,
  todayISO,
  formatShortDate,
  formatDisplayDate,
  JALALI_MONTH_NAMES_FA,
  JALALI_MONTH_NAMES_EN,
  GREGORIAN_MONTH_NAMES_FA,
  GREGORIAN_MONTH_NAMES_EN,
} from './jalali';
import type {
  TransactionItem,
  CategoryItem,
  AccountItem,
  AssetItem,
  RecurringRule,
} from '../types';

/**
 * Section 2.1: Implied Loan APR (Numerical Bisection Method with 80 iterations)
 * Returns annual rate as percentage, e.g. 23.5 for 23.5%
 */
export function loanImpliedRate(principal: number, payment: number, months: number): number {
  const P = principal;
  const A = payment;
  const n = months;
  if (!(P > 0) || !(A > 0) || !(n > 0) || A * n <= P * 1.0001) return 0;

  let lo = 0.0;
  let hi = 0.25; // 25% monthly rate cap
  for (let i = 0; i < 80; i++) {
    const mid = (lo + hi) / 2;
    const calcPay = (P * mid) / (1 - Math.pow(1 + mid, -n));
    if (calcPay > A) {
      hi = mid;
    } else {
      lo = mid;
    }
  }
  const monthlyRate = (lo + hi) / 2;
  const annualRate = monthlyRate * 12;
  return Math.round(annualRate * 1000) / 10; // e.g. 23.4%
}

export interface DebtItemInput {
  id: string;
  name: string;
  annualRate: number; // percentage, e.g. 23 for 23%
  monthlyPayment: number;
  currentBalance: number;
}

export interface DebtPayoffResult {
  totalMonths: number;
  totalPaid: number;
  totalInterest: number;
  items: {
    id: string;
    name: string;
    payoffMonth: number;
    totalPaid: number;
    totalInterest: number;
  }[];
}

/**
 * Section 2.2: Debt Payoff Planner (Snowball / Avalanche)
 */
export function simulateDebtPayoff(
  debts: DebtItemInput[],
  extraMonthlyBudget: number,
  strategy: 'snowball' | 'avalanche'
): DebtPayoffResult {
  const items = debts.map(d => ({
    id: d.id,
    name: d.name,
    rate: (d.annualRate > 1 ? d.annualRate / 100 : d.annualRate) / 12,
    minPayment: d.monthlyPayment,
    balance: d.currentBalance,
    totalPaid: 0,
    totalInterest: 0,
    payoffMonth: null as number | null
  }));

  let month = 0;
  let freedCashflow = 0;

  while (items.some(d => d.balance > 0.01) && month < 600) {
    month++;

    // 1. Minimum payments
    for (const d of items) {
      if (d.balance <= 0) continue;
      const interest = d.balance * d.rate;
      d.totalInterest += interest;
      d.balance += interest;

      const pay = Math.min(d.balance, d.minPayment);
      d.balance -= pay;
      d.totalPaid += pay;

      if (d.balance <= 0.01 && d.payoffMonth === null) {
        d.payoffMonth = month;
        freedCashflow += d.minPayment;
      }
    }

    // 2. Extra allocation
    let extraBudget = extraMonthlyBudget + freedCashflow;
    const activeDebts = items.filter(d => d.balance > 0.01);

    if (strategy === 'snowball') {
      activeDebts.sort((a, b) => a.balance - b.balance);
    } else {
      activeDebts.sort((a, b) => b.rate - a.rate);
    }

    for (const target of activeDebts) {
      if (extraBudget <= 0) break;
      const payment = Math.min(target.balance, extraBudget);
      target.balance -= payment;
      target.totalPaid += payment;
      extraBudget -= payment;

      if (target.balance <= 0.01 && target.payoffMonth === null) {
        target.payoffMonth = month;
        freedCashflow += target.minPayment;
      }
    }
  }

  return {
    totalMonths: month,
    totalPaid: items.reduce((sum, d) => sum + d.totalPaid, 0),
    totalInterest: items.reduce((sum, d) => sum + d.totalInterest, 0),
    items: items.map(d => ({
      id: d.id,
      name: d.name,
      payoffMonth: d.payoffMonth || month,
      totalPaid: d.totalPaid,
      totalInterest: d.totalInterest
    }))
  };
}

/**
 * Section 2.3: End-of-Month Forecast Algorithm
 */
export interface MonthForecastInput {
  dayOfMonth: number;
  totalDaysInMonth: number;
  totalSpent: number;
  recurringSpent: number;
  upcomingBillsRemaining: number;
  totalIncome: number;
  monthlyBudget: number;
}

export interface MonthForecastResult {
  dailyVariableAverage: number;
  projectedExpense: number;
  projectedSavings: number;
  budgetDelta: number | null;
}

export function calculateMonthForecast(currentMonthData: MonthForecastInput): MonthForecastResult {
  const isFutureMonth = currentMonthData.dayOfMonth <= 0;
  const daysPassed = isFutureMonth ? 0 : Math.max(1, currentMonthData.dayOfMonth);
  const daysLeft = isFutureMonth
    ? Math.max(0, currentMonthData.totalDaysInMonth)
    : Math.max(0, currentMonthData.totalDaysInMonth - daysPassed);

  const spentSoFar = currentMonthData.totalSpent;
  const fixedBillsPaidSoFar = currentMonthData.recurringSpent;
  const upcomingBills = currentMonthData.upcomingBillsRemaining;

  // Daily average variable spending (excluding fixed bills); zero for future months
  const dailyVariable = daysPassed > 0
    ? Math.max(0, spentSoFar - fixedBillsPaidSoFar) / daysPassed
    : 0;

  const projectedExpense = spentSoFar + upcomingBills + (dailyVariable * daysLeft);
  const projectedSavings = currentMonthData.totalIncome - projectedExpense;

  return {
    dailyVariableAverage: Math.round(dailyVariable),
    projectedExpense: Math.round(projectedExpense),
    projectedSavings: Math.round(projectedSavings),
    budgetDelta: currentMonthData.monthlyBudget > 0
      ? Math.round(currentMonthData.monthlyBudget - projectedExpense)
      : null
  };
}

export function formatCurrency(amount: number, currency: string = 'IRT', showSign: boolean = false, isFa: boolean = true): string {
  const isNeg = amount < 0;
  const abs = Math.abs(amount);
  const formatted = Math.round(abs).toLocaleString('en-US');
  const num = isFa ? toPersianDigits(formatted) : formatted;
  const curLabel = isFa
    ? (currency === 'IRT' ? 'تومان' : currency === 'IRR' ? 'ریال' : currency === 'USD' ? 'دلار' : currency === 'EUR' ? 'یورو' : currency)
    : (currency === 'IRT' ? 'Toman' : currency === 'IRR' ? 'Rial' : currency);

  if (showSign) {
    return isNeg ? `- ${num} ${curLabel}` : `+ ${num} ${curLabel}`;
  }
  return isNeg ? `- ${num} ${curLabel}` : `${num} ${curLabel}`;
}

export interface CategoryPercentageResult {
  percentage: number;
  formatted_share: string;
}

/**
 * BR-003: Category Expense / Income Share Percentage Calculation
 * Formula: round((categoryExpense / totalExpense) * 100)
 * Throws NO_EXPENSE_DATA error code when totalExpense is zero or negative (GC-0008).
 */
export function computeCategoryPercentage(
  totalExpense: number,
  categoryExpense: number,
  isFa: boolean = true
): CategoryPercentageResult {
  if (!Number.isFinite(totalExpense) || !Number.isFinite(categoryExpense) || categoryExpense < 0) {
    const err: Error & { error_code?: string } = new Error('Amount must be a non-negative finite number');
    err.error_code = 'INVALID_AMOUNT';
    throw err;
  }
  if (totalExpense <= 0) {
    const err: Error & { error_code?: string } = new Error('No expense recorded for this period');
    err.error_code = 'NO_EXPENSE_DATA';
    throw err;
  }
  const percentage = Math.round((categoryExpense / totalExpense) * 100);
  return {
    percentage,
    formatted_share: isFa ? `${toPersianDigits(percentage)}٪` : `${percentage}%`
  };
}

export interface ReportBucket {
  label: string;
  title: string;
  from: string;
  to: string;
  inc: number;
  exp: number;
  net: number;
  y?: number;
  m?: number;
}

export interface CategoryShareEntry {
  catId: string;
  catName: string;
  amount: number;
  color: string;
  pct: number;
  formattedShare: string;
}

export interface MonthComparisonItem {
  catId: string;
  catName: string;
  color: string;
  currentAmount: number;
  prevAmount: number;
  deltaPct: number | null;
}

export interface MonthComparisonResult {
  hasPrevExpenses: boolean;
  currentTotal: number;
  prevTotal: number;
  deltaPct: number;
  items: MonthComparisonItem[];
}

export interface NetWorthPoint {
  y: number;
  m: number;
  label: string;
  value: number;
}

export interface YearReviewResult {
  hasData: boolean;
  totalIncome: number;
  totalExpense: number;
  netSaved: number;
  savingsRate: number;
  avgMonthlyExpense: number;
  bestMonth: { m: number; name: string; net: number } | null;
  worstMonth: { m: number; name: string; net: number } | null;
  topCategories: { catId: string; catName: string; amount: number }[];
  monthlyNets: { m: number; short: string; net: number }[];
}

const FALLBACK_CATEGORY_COLORS = ['#f59e0b', '#8b5cf6', '#ec4899', '#14b8a6', '#3b82f6'];

function resolveCategoryDisplay(
  catId: string,
  categories: CategoryItem[],
  isFa: boolean,
  fallbackIdx: number
): { parentId: string; name: string; color: string } {
  const cat = categories.find(c => c.id === catId);
  const parentId = cat?.parent || catId;
  const parentCat = categories.find(c => c.id === parentId) || cat;
  const name = isFa
    ? (parentCat?.fa || parentCat?.name || parentCat?.en || parentId)
    : (parentCat?.en || parentCat?.name || parentCat?.fa || parentId);
  const color = parentCat?.color || FALLBACK_CATEGORY_COLORS[fallbackIdx % FALLBACK_CATEGORY_COLORS.length];
  return { parentId, name, color };
}

function resolveMonthName(m: number, isJalali: boolean, isFa: boolean): string {
  const idx = Math.max(0, Math.min(11, m - 1));
  if (isJalali) {
    return isFa ? JALALI_MONTH_NAMES_FA[idx] : JALALI_MONTH_NAMES_EN[idx];
  }
  return isFa ? GREGORIAN_MONTH_NAMES_FA[idx] : GREGORIAN_MONTH_NAMES_EN[idx];
}

function sumTransactionsInRange(transactions: TransactionItem[], fromIso: string, toIso: string): { inc: number; exp: number; net: number } {
  let inc = 0;
  let exp = 0;
  for (const tx of transactions) {
    if (tx.date < fromIso || tx.date > toIso) continue;
    const amt = Math.round(tx.amount) || 0;
    if (tx.type === 'income') inc += amt;
    else if (tx.type === 'expense') exp += amt;
  }
  return { inc: Math.round(inc), exp: Math.round(exp), net: Math.round(inc - exp) };
}

/**
 * Aggregates transactions into fixed monthly buckets for 6m / 12m cashflow trends.
 */
export function buildMonthlyReportSeries(
  transactions: TransactionItem[],
  months: { y: number; m: number; short: string; full: string }[],
  isJalali: boolean
): ReportBucket[] {
  return months.map(item => {
    const range = getMonthRange(item.y, item.m, isJalali);
    const sums = sumTransactionsInRange(transactions, range.from, range.to);
    return {
      y: item.y,
      m: item.m,
      label: item.short,
      title: item.full,
      from: range.from,
      to: range.to,
      ...sums,
    };
  });
}

/**
 * Aggregates transactions across an arbitrary ISO date range (daily <= 31d, weekly <= 190d, else monthly).
 */
export function buildCustomRangeSeries(
  transactions: TransactionItem[],
  fromIso: string,
  toIso: string,
  isJalali: boolean,
  isFa: boolean
): ReportBucket[] {
  const start = fromIso <= toIso ? fromIso : toIso;
  const end = fromIso <= toIso ? toIso : fromIso;
  const days = diffDaysISO(start, end);
  const out: ReportBucket[] = [];

  if (days <= 31) {
    for (let d = start; d <= end; d = addDaysISO(d, 1)) {
      const parts = isJalali ? isoToJalali(d) : dateToParts(d);
      const sums = sumTransactionsInRange(transactions, d, d);
      out.push({
        label: isFa ? toPersianDigits(parts.d) : String(parts.d),
        title: formatDisplayDate(d, isJalali, isFa),
        from: d,
        to: d,
        ...sums,
      });
    }
    return out;
  }

  if (days <= 190) {
    for (let f = start; f <= end; f = addDaysISO(f, 7)) {
      const rawEnd = addDaysISO(f, 6);
      const e = rawEnd > end ? end : rawEnd;
      const sums = sumTransactionsInRange(transactions, f, e);
      out.push({
        label: formatShortDate(f, isJalali, isFa),
        title: `${formatShortDate(f, isJalali, isFa)} – ${formatShortDate(e, isJalali, isFa)}`,
        from: f,
        to: e,
        ...sums,
      });
    }
    return out;
  }

  const startParts = isJalali ? isoToJalali(start) : dateToParts(start);
  const endParts = isJalali ? isoToJalali(end) : dateToParts(end);
  let y = startParts.y;
  let m = startParts.m;
  let guard = 0;

  while ((y < endParts.y || (y === endParts.y && m <= endParts.m)) && guard++ < 600) {
    const mr = getMonthRange(y, m, isJalali);
    const f2 = mr.from < start ? start : mr.from;
    const e2 = mr.to > end ? end : mr.to;
    const fullName = resolveMonthName(m, isJalali, isFa);
    const sums = sumTransactionsInRange(transactions, f2, e2);
    out.push({
      y,
      m,
      label: isFa ? fullName : fullName.slice(0, 3),
      title: `${fullName} ${isFa && isJalali ? toPersianDigits(y) : y}`,
      from: f2,
      to: e2,
      ...sums,
    });
    const next = addMonths(y, m, 1);
    y = next.y;
    m = next.m;
  }
  return out;
}

/**
 * Computes sorted category share breakdown with split-transaction support via computeCategoryPercentage (BR-003).
 */
export function computeCategoryBreakdown(
  transactions: TransactionItem[],
  categories: CategoryItem[],
  catType: 'expense' | 'income',
  isFa: boolean
): { items: CategoryShareEntry[]; total: number } {
  const map: Record<string, number> = {};
  let total = 0;

  for (const tx of transactions) {
    if (tx.type !== catType) continue;
    if (tx.split && tx.split.length > 0) {
      for (const s of tx.split) {
        if (!s.catId || !(s.amount > 0)) continue;
        const { parentId } = resolveCategoryDisplay(s.catId, categories, isFa, 0);
        const amt = Math.round(s.amount);
        map[parentId] = (map[parentId] || 0) + amt;
        total += amt;
      }
      continue;
    }
    if (!tx.catId || !(tx.amount > 0)) continue;
    const { parentId } = resolveCategoryDisplay(tx.catId, categories, isFa, 0);
    const amt = Math.round(tx.amount);
    map[parentId] = (map[parentId] || 0) + amt;
    total += amt;
  }

  if (total <= 0) {
    return { items: [], total: 0 };
  }

  const items = Object.entries(map)
    .sort((a, b) => b[1] - a[1])
    .map(([catId, amount], idx) => {
      const { name, color } = resolveCategoryDisplay(catId, categories, isFa, idx);
      const share = computeCategoryPercentage(total, amount, isFa);
      return {
        catId,
        catName: name,
        amount,
        color,
        pct: share.percentage,
        formattedShare: share.formatted_share,
      };
    });

  return { items, total };
}

/**
 * Computes recurring bills already paid this month and remaining scheduled recurring expenses.
 */
export function computeRecurringForecastContext(
  recurring: RecurringRule[],
  monthTransactions: TransactionItem[],
  monthYear: number,
  monthNum: number,
  currentDay: number,
  isPastMonth: boolean,
  isCurrentMonth: boolean,
  isJalali: boolean
): { recurringSpent: number; upcomingBillsRemaining: number } {
  let recurringSpent = 0;
  for (const tx of monthTransactions) {
    if (tx.type === 'expense' && tx.recId) {
      recurringSpent += Math.round(tx.amount) || 0;
    }
  }

  if (isPastMonth) {
    return { recurringSpent: Math.round(recurringSpent), upcomingBillsRemaining: 0 };
  }

  const effectiveDay = isCurrentMonth ? currentDay : 0;
  let upcomingBillsRemaining = 0;
  for (const rule of recurring) {
    if (rule.paused || rule.type !== 'expense' || rule.freq !== 'monthly') continue;
    const alreadyPaidThisMonth = Boolean(
      rule.last &&
      (() => {
        const parts = isJalali ? isoToJalali(rule.last) : dateToParts(rule.last);
        return parts.y === monthYear && parts.m === monthNum;
      })()
    );
    if (!alreadyPaidThisMonth && rule.day > effectiveDay) {
      upcomingBillsRemaining += Math.round(rule.amount) || 0;
    }
  }

  return {
    recurringSpent: Math.round(recurringSpent),
    upcomingBillsRemaining: Math.round(upcomingBillsRemaining),
  };
}

/**
 * Compares current month category spending against the previous month (RTE-003 Section 7).
 */
export function computeMonthComparison(
  transactions: TransactionItem[],
  categories: CategoryItem[],
  activeYear: number,
  activeMonth: number,
  isJalali: boolean,
  isFa: boolean
): MonthComparisonResult {
  const curRange = getMonthRange(activeYear, activeMonth, isJalali);
  const prevYM = addMonths(activeYear, activeMonth, -1);
  const prevRange = getMonthRange(prevYM.y, prevYM.m, isJalali);

  const curTxs = transactions.filter(tx => tx.date >= curRange.from && tx.date <= curRange.to);
  const prevTxs = transactions.filter(tx => tx.date >= prevRange.from && tx.date <= prevRange.to);

  const curBreak = computeCategoryBreakdown(curTxs, categories, 'expense', isFa);
  const prevBreak = computeCategoryBreakdown(prevTxs, categories, 'expense', isFa);

  if (prevBreak.total <= 0) {
    return {
      hasPrevExpenses: false,
      currentTotal: curBreak.total,
      prevTotal: 0,
      deltaPct: 0,
      items: [],
    };
  }

  const curMap = new Map(curBreak.items.map(i => [i.catId, i]));
  const prevMap = new Map(prevBreak.items.map(i => [i.catId, i]));
  const allIds = Array.from(new Set([...curMap.keys(), ...prevMap.keys()]));

  const items = allIds
    .map((catId, idx) => {
      const c = curMap.get(catId);
      const p = prevMap.get(catId);
      const currentAmount = c?.amount || 0;
      const prevAmount = p?.amount || 0;
      const { name, color } = resolveCategoryDisplay(catId, categories, isFa, idx);
      const deltaPct = prevAmount > 0 ? Math.round(((currentAmount - prevAmount) / prevAmount) * 100) : null;
      return { catId, catName: name, color, currentAmount, prevAmount, deltaPct };
    })
    .sort((a, b) => (b.currentAmount + b.prevAmount) - (a.currentAmount + a.prevAmount))
    .slice(0, 6);

  const deltaPct = Math.round(((curBreak.total - prevBreak.total) / prevBreak.total) * 100);
  return {
    hasPrevExpenses: true,
    currentTotal: curBreak.total,
    prevTotal: prevBreak.total,
    deltaPct,
    items,
  };
}

/**
 * Computes end-of-month Net Worth points across the active reporting months.
 */
export function computeNetWorthSeries(
  accounts: AccountItem[],
  assets: AssetItem[],
  transactions: TransactionItem[],
  months: { y: number; m: number; short: string }[],
  isJalali: boolean
): NetWorthPoint[] {
  const today = todayISO();
  const assetsVal = Math.round(assets.reduce((sum, a) => sum + ((a.qty || 0) * (a.price || 0)), 0));
  const includedAccountIds = new Set(accounts.filter(a => !a.noTotal).map(a => a.id));

  return months.map(item => {
    const range = getMonthRange(item.y, item.m, isJalali);
    const asOfIso = range.to > today ? today : range.to;
    const balances: Record<string, number> = {};
    for (const acc of accounts) {
      balances[acc.id] = Math.round(acc.initial || 0);
    }
    for (const tx of transactions) {
      if (tx.date > asOfIso) continue;
      const amt = Math.round(tx.amount) || 0;
      if (tx.type === 'income' && balances[tx.accId] !== undefined) {
        balances[tx.accId] += amt;
      } else if (tx.type === 'expense' && balances[tx.accId] !== undefined) {
        balances[tx.accId] -= amt;
      } else if (tx.type === 'transfer') {
        if (balances[tx.accId] !== undefined) balances[tx.accId] -= amt;
        if (tx.toId && balances[tx.toId] !== undefined) balances[tx.toId] += Math.round(tx.toAmount ?? amt);
      } else if (tx.type === 'debt' && balances[tx.accId] !== undefined) {
        if (tx.sub === 'lent' || tx.sub === 'paid') balances[tx.accId] -= amt;
        else if (tx.sub === 'borrowed' || tx.sub === 'received') balances[tx.accId] += amt;
      }
    }

    let cashTotal = 0;
    for (const id of includedAccountIds) {
      cashTotal += balances[id] || 0;
    }

    return {
      y: item.y,
      m: item.m,
      label: item.short,
      value: Math.round(cashTotal + assetsVal),
    };
  });
}

/**
 * Computes annual income, expenses, savings rate, best/worst month, and top 3 categories for a calendar year.
 */
export function computeYearReview(
  transactions: TransactionItem[],
  categories: CategoryItem[],
  year: number,
  isJalali: boolean,
  isFa: boolean
): YearReviewResult {
  let totalIncome = 0;
  let totalExpense = 0;
  let withData = 0;
  let bestMonth: { m: number; name: string; net: number } | null = null;
  let worstMonth: { m: number; name: string; net: number } | null = null;
  const monthlyNets: { m: number; short: string; net: number }[] = [];

  for (let m = 1; m <= 12; m++) {
    const r = getMonthRange(year, m, isJalali);
    const sums = sumTransactionsInRange(transactions, r.from, r.to);
    const mName = resolveMonthName(m, isJalali, isFa);
    monthlyNets.push({ m, short: isFa ? mName.slice(0, 3) : mName.slice(0, 3), net: sums.net });
    totalIncome += sums.inc;
    totalExpense += sums.exp;

    if (sums.inc > 0 || sums.exp > 0) {
      withData++;
      if (!bestMonth || sums.net > bestMonth.net) {
        bestMonth = { m, name: mName, net: sums.net };
      }
      if (!worstMonth || sums.net < worstMonth.net) {
        worstMonth = { m, name: mName, net: sums.net };
      }
    }
  }

  if (withData === 0) {
    return {
      hasData: false,
      totalIncome: 0,
      totalExpense: 0,
      netSaved: 0,
      savingsRate: 0,
      avgMonthlyExpense: 0,
      bestMonth: null,
      worstMonth: null,
      topCategories: [],
      monthlyNets: [],
    };
  }

  const yrStart = getMonthRange(year, 1, isJalali).from;
  const yrEnd = getMonthRange(year, 12, isJalali).to;
  const yrTxs = transactions.filter(tx => tx.date >= yrStart && tx.date <= yrEnd);
  const topCategories = computeCategoryBreakdown(yrTxs, categories, 'expense', isFa)
    .items.slice(0, 3)
    .map(i => ({ catId: i.catId, catName: i.catName, amount: i.amount }));

  const netSaved = Math.round(totalIncome - totalExpense);
  const savingsRate = totalIncome > 0 ? Math.max(0, Math.round((netSaved / totalIncome) * 100)) : 0;

  return {
    hasData: true,
    totalIncome: Math.round(totalIncome),
    totalExpense: Math.round(totalExpense),
    netSaved,
    savingsRate,
    avgMonthlyExpense: Math.round(totalExpense / withData),
    bestMonth,
    worstMonth: worstMonth && bestMonth && worstMonth.m !== bestMonth.m ? worstMonth : null,
    topCategories,
    monthlyNets,
  };
}
