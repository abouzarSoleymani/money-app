export type TransactionType = 'expense' | 'income' | 'transfer' | 'debt';
export type AccountType = 'bank' | 'cash' | 'card' | 'savings' | 'invest';
export type DebtSubType = 'lent' | 'borrowed' | 'received' | 'paid';
export type AssetUnit = 'sqm' | 'g' | 'mesghal' | 'coin' | 'oz' | 'pc' | 'custom';
export type Frequency = 'weekly' | 'n_weeks' | 'monthly' | 'n_months' | 'yearly';
export type ThemeMode = 'system' | 'light' | 'dark';
export type AccentColor = 'green' | 'blue' | 'purple' | 'orange' | 'rose';

export interface AppSettings {
  lang: 'fa' | 'en' | 'de';
  currency: string;
  calendar: 'jalali' | 'gregorian';
  budget: number;
  weeklyBudget: number;
  rates: Record<string, number>;
  pin: string;
  backupReminder: 'weekly' | 'monthly' | 'off';
  theme: ThemeMode;
  accent: AccentColor;
}

export interface AccountItem {
  id: string;
  name: string;
  type: AccountType;
  initial: number;
  currency: string;
  noTotal?: boolean;
  color: string;
  icon?: string;
}

export interface CategoryItem {
  id: string;
  name?: string;
  fa?: string;
  en?: string;
  de?: string;
  type?: 'expense' | 'income';
  parent?: string;
  icon: string;
  color: string;
  isDefault?: boolean;
}

export interface SplitItem {
  catId: string;
  sub?: string;
  amount: number;
  note?: string;
}

export interface TransactionItem {
  id: string;
  type: TransactionType;
  amount: number;
  date: string; // YYYY-MM-DD
  note: string;
  accId: string;
  catId?: string;
  sub?: string;
  toId?: string;
  toAmount?: number;
  personId?: string;
  baseAmt?: number;
  baseCur?: string;
  recId?: string;
  recDue?: string;
  attId?: string;
  split?: SplitItem[];
}

export interface RecurringRule {
  id: string;
  type: 'expense' | 'income' | 'transfer';
  amount: number;
  catId?: string;
  accId: string;
  toId?: string;
  freq: Frequency;
  interval?: number;
  day: number;
  leadDays: 0 | 1 | 3;
  confirmBefore: boolean;
  paused: boolean;
  last: string;
}

export interface LoanItem {
  id: string;
  name: string;
  principal: number;
  payment: number;
  months: number;
  paid: number;
  next: string;
  accId?: string;
  makeRule: boolean;
}

export interface SavingsGoal {
  id: string;
  name: string;
  target: number;
  saved: number;
  deadline?: string;
  icon: string;
  color: string;
}

export interface AssetItem {
  id: string;
  name: string;
  qty: number;
  unit: AssetUnit;
  unitName?: string;
  price: number;
  cur: string;
  color?: string;
}

export interface PersonItem {
  id: string;
  name: string;
  initial: number;
}

export interface MonthTxContainer {
  items: TransactionItem[];
}

export interface RizKharjRootState {
  meta: {
    v: 7;
    firstUse: number;
    updatedAt: number;
    settings: AppSettings;
    categories: CategoryItem[];
    accounts: AccountItem[];
    budgets: Record<string, number>;
    recurring: RecurringRule[];
    loans: LoanItem[];
    people: PersonItem[];
    goals: SavingsGoal[];
    assets: AssetItem[];
    sampleSeeded: boolean;
    onboardingDone?: boolean;
  };
  tx: Record<string, MonthTxContainer>;
}
