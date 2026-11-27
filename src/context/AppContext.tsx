import React, { createContext, useContext, useState, useEffect, useMemo } from 'react';
import type {
  RizKharjRootState,
  TransactionItem,
  AccountItem,
  CategoryItem,
  LoanItem,
  SavingsGoal,
  AssetItem,
  RecurringRule,
  PersonItem,
  AppSettings
} from '../types';
import { loadStateFromStorage, saveStateToStorage } from '../utils/storage';
import { getCurrentYearMonth, addMonths, todayISO, pad2, isoToJalali } from '../utils/jalali';
import { getInitialState } from '../constants/defaults';
import { setAppLocale, t, type SupportedLocale } from '../i18n';

interface AppContextType {
  state: RizKharjRootState;
  activeMonth: { y: number; m: number };
  activeTab: 'home' | 'tx' | 'reports' | 'settings';
  activeModal: string | null;
  editingTx: TransactionItem | null;
  reportCustomRange: { from: string; to: string } | null;
  setReportCustomRange: (range: { from: string; to: string } | null) => void;
  isLocked: boolean;
  needsOnboarding: boolean;
  setActiveTab: (tab: 'home' | 'tx' | 'reports' | 'settings') => void;
  openModal: (modalName: string, data?: any) => void;
  closeModal: () => void;
  prevMonth: () => void;
  nextMonth: () => void;
  jumpToCurrentMonth: () => void;
  unlockWithPin: (pin: string) => boolean;
  lockApp: () => void;
  completeOnboarding: (settings?: Partial<AppSettings>, seedData?: boolean) => void;
  currentMonthTransactions: TransactionItem[];
  allTransactions: TransactionItem[];
  accountBalances: Record<string, number>;
  totalAssetsValue: number;
  netWorth: number;
  addTransaction: (tx: Omit<TransactionItem, 'id'>) => void;
  updateTransaction: (tx: TransactionItem) => void;
  deleteTransaction: (id: string) => void;
  addAccount: (acc: Omit<AccountItem, 'id'>) => void;
  updateAccount: (acc: AccountItem) => void;
  deleteAccount: (id: string) => void;
  addCategory: (cat: Omit<CategoryItem, 'id'>) => void;
  updateCategory: (cat: CategoryItem) => void;
  deleteCategory: (id: string) => void;
  updateCategoryBudget: (catId: string, budget: number) => void;
  addLoan: (loan: Omit<LoanItem, 'id'>) => void;
  updateLoan: (loan: LoanItem) => void;
  deleteLoan: (id: string) => void;
  payLoanInstallment: (loanId: string, accId?: string) => void;
  addAsset: (asset: Omit<AssetItem, 'id'>) => void;
  updateAsset: (asset: AssetItem) => void;
  deleteAsset: (id: string) => void;
  addGoal: (goal: Omit<SavingsGoal, 'id'>) => void;
  updateGoal: (goal: SavingsGoal) => void;
  deleteGoal: (id: string) => void;
  contributeToGoal: (goalId: string, amount: number, accId: string) => void;
  addRecurring: (rule: Omit<RecurringRule, 'id'>) => void;
  updateRecurring: (rule: RecurringRule) => void;
  deleteRecurring: (id: string) => void;
  confirmRecurring: (rule: RecurringRule, customAmount?: number) => void;
  skipRecurring: (rule: RecurringRule) => void;
  addPerson: (name: string, initial: number) => void;
  deletePerson: (id: string) => void;
  updateSettings: (settings: Partial<AppSettings>) => void;
  restoreState: (newState: RizKharjRootState) => void;
  convertCurrency: (amount: number, fromCur: string, toCur: string) => number;
  resetAllData: () => void;
  seedSampleData: () => void;
}

const AppContext = createContext<AppContextType | null>(null);

export const AppProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [state, setState] = useState<RizKharjRootState>(() => {
    const s = loadStateFromStorage();
    if (!s.meta.loans) s.meta.loans = [];
    if (!s.meta.budgets) s.meta.budgets = {};
    if (!s.meta.assets) s.meta.assets = [];
    setAppLocale((s.meta.settings.lang as SupportedLocale) || 'fa');
    return s;
  });

  const [activeTab, setActiveTab] = useState<'home' | 'tx' | 'reports' | 'settings'>('home');
  const [activeModal, setActiveModal] = useState<string | null>(null);
  const [editingTx, setEditingTx] = useState<TransactionItem | null>(null);
  const [reportCustomRange, setReportCustomRange] = useState<{ from: string; to: string } | null>(null);

  // Flow 4: PIN Security State
  const [isLocked, setIsLocked] = useState<boolean>(() => {
    return Boolean(state.meta.settings.pin && state.meta.settings.pin.trim().length === 4);
  });

  // Flow 1: Onboarding State
  const needsOnboarding = Boolean(!state.meta.onboardingDone);

  const isJalali = state.meta.settings.calendar === 'jalali';
  const [activeMonth, setActiveMonth] = useState(() => getCurrentYearMonth(isJalali));

  // Keep activeMonth aligned with calendar mode when switching Jalali <-> Gregorian
  useEffect(() => {
    setActiveMonth(getCurrentYearMonth(isJalali));
  }, [isJalali]);

  // Sync state to local storage whenever it changes
  useEffect(() => {
    saveStateToStorage(state);
    const root = document.documentElement;
    root.setAttribute('data-theme', state.meta.settings.theme || 'system');
    root.setAttribute('data-accent', state.meta.settings.accent || 'green');
    setAppLocale((state.meta.settings.lang as SupportedLocale) || 'fa');
  }, [state]);

  const activeMonthKey = `${activeMonth.y}-${pad2(activeMonth.m)}`;

  const currentMonthTransactions = useMemo(() => {
    return state.tx[activeMonthKey]?.items || [];
  }, [state.tx, activeMonthKey]);

  const allTransactions = useMemo(() => {
    return Object.values(state.tx).flatMap(m => m.items || []);
  }, [state.tx]);

  // Currency Converter helper using state.meta.settings.rates
  const convertCurrency = (amount: number, fromCur: string, toCur: string): number => {
    if (fromCur === toCur || !amount) return amount;
    const rates = state.meta.settings.rates || {};
    const baseCur = state.meta.settings.currency || 'IRT';

    let fromRate = 1;
    if (fromCur !== baseCur) {
      fromRate = rates[fromCur] || 1;
    }

    let toRate = 1;
    if (toCur !== baseCur) {
      toRate = rates[toCur] || 1;
    }

    const inBase = amount * fromRate;
    return Math.round(inBase / toRate);
  };

  // Compute live account balances and Net Worth
  const { accountBalances, totalAssetsValue, netWorth } = useMemo(() => {
    const balances: Record<string, number> = {};
    (state.meta.accounts || []).forEach(acc => {
      balances[acc.id] = acc.initial || 0;
    });

    allTransactions.forEach(tx => {
      if (tx.type === 'expense') {
        if (balances[tx.accId] !== undefined) {
          balances[tx.accId] -= tx.amount;
        }
      } else if (tx.type === 'income') {
        if (balances[tx.accId] !== undefined) {
          balances[tx.accId] += tx.amount;
        }
      } else if (tx.type === 'transfer') {
        if (balances[tx.accId] !== undefined) {
          balances[tx.accId] -= tx.amount;
        }
        if (tx.toId && balances[tx.toId] !== undefined) {
          balances[tx.toId] += tx.toAmount || tx.amount;
        }
      } else if (tx.type === 'debt') {
        if (tx.sub === 'lent' || tx.sub === 'paid') {
          if (balances[tx.accId] !== undefined) balances[tx.accId] -= tx.amount;
        } else if (tx.sub === 'borrowed' || tx.sub === 'received') {
          if (balances[tx.accId] !== undefined) balances[tx.accId] += tx.amount;
        }
      }
    });

    // Total cash from accounts (excluding noTotal)
    let totalCash = 0;
    (state.meta.accounts || []).forEach(acc => {
      if (!acc.noTotal) {
        totalCash += balances[acc.id] || 0;
      }
    });

    // Total valuable assets (gold, coins, forex)
    const assetsVal = (state.meta.assets || []).reduce((sum, a) => sum + (a.qty * a.price), 0);

    return {
      accountBalances: balances,
      totalAssetsValue: assetsVal,
      netWorth: totalCash + assetsVal
    };
  }, [state.meta.accounts, state.meta.assets, allTransactions]);

  const prevMonth = () => setActiveMonth(cur => addMonths(cur.y, cur.m, -1));
  const nextMonth = () => setActiveMonth(cur => addMonths(cur.y, cur.m, 1));
  const jumpToCurrentMonth = () => setActiveMonth(getCurrentYearMonth(isJalali));

  const unlockWithPin = (enteredPin: string): boolean => {
    if (enteredPin === state.meta.settings.pin) {
      setIsLocked(false);
      return true;
    }
    return false;
  };

  const lockApp = () => {
    if (state.meta.settings.pin) {
      setIsLocked(true);
    }
  };

  const completeOnboarding = (settings?: Partial<AppSettings>, seedData: boolean = true) => {
    if (seedData) {
      const s = getInitialState();
      s.meta.onboardingDone = true;
      if (settings) s.meta.settings = { ...s.meta.settings, ...settings };
      setState(s);
    } else {
      setState(prev => ({
        ...prev,
        meta: {
          ...prev.meta,
          firstUse: Date.now(),
          onboardingDone: true,
          sampleSeeded: false,
          settings: { ...prev.meta.settings, ...settings }
        },
        tx: {}
      }));
    }
  };

  const openModal = (modalName: string, data?: any) => {
    if (modalName === 'edit_tx') {
      setEditingTx(data);
    } else {
      setEditingTx(null);
    }
    setActiveModal(modalName);
  };

  const closeModal = () => {
    setActiveModal(null);
    setEditingTx(null);
  };

  const getTxMonthKey = (isoDate: string): string => {
    if (!isoDate || isoDate.length < 7) return activeMonthKey;
    if (isJalali) {
      const j = isoToJalali(isoDate);
      return `${j.y}-${pad2(j.m)}`;
    }
    return isoDate.substring(0, 7);
  };

  // Transaction Actions
  const addTransaction = (txData: Omit<TransactionItem, 'id'>) => {
    const newTx: TransactionItem = {
      ...txData,
      id: 'tx_' + Math.random().toString(36).substring(2, 9)
    };
    const targetKey = getTxMonthKey(newTx.date);

    setState(prev => {
      const monthObj = prev.tx[targetKey] || { items: [] };
      return {
        ...prev,
        meta: { ...prev.meta, updatedAt: Date.now() },
        tx: {
          ...prev.tx,
          [targetKey]: {
            items: [newTx, ...monthObj.items]
          }
        }
      };
    });
    closeModal();
  };

  const updateTransaction = (updatedTx: TransactionItem) => {
    const targetKey = getTxMonthKey(updatedTx.date);
    setState(prev => {
      const newTxState: Record<string, { items: TransactionItem[] }> = {};
      Object.entries(prev.tx).forEach(([k, month]) => {
        newTxState[k] = {
          items: month.items.filter(t => t.id !== updatedTx.id)
        };
      });
      const targetMonth = newTxState[targetKey] || { items: [] };
      newTxState[targetKey] = {
        items: [updatedTx, ...targetMonth.items]
      };
      return {
        ...prev,
        meta: { ...prev.meta, updatedAt: Date.now() },
        tx: newTxState
      };
    });
    closeModal();
  };

  const deleteTransaction = (id: string) => {
    setState(prev => {
      const newTxState: Record<string, { items: TransactionItem[] }> = {};
      Object.entries(prev.tx).forEach(([k, month]) => {
        newTxState[k] = {
          items: month.items.filter(t => t.id !== id)
        };
      });
      return {
        ...prev,
        meta: { ...prev.meta, updatedAt: Date.now() },
        tx: newTxState
      };
    });
  };

  // Accounts
  const addAccount = (acc: Omit<AccountItem, 'id'>) => {
    const newAcc: AccountItem = { ...acc, id: 'a_' + Math.random().toString(36).substring(2, 9) };
    setState(prev => ({
      ...prev,
      meta: { ...prev.meta, accounts: [...prev.meta.accounts, newAcc] }
    }));
  };

  const updateAccount = (acc: AccountItem) => {
    setState(prev => ({
      ...prev,
      meta: {
        ...prev.meta,
        accounts: prev.meta.accounts.map(a => (a.id === acc.id ? acc : a))
      }
    }));
  };

  const deleteAccount = (id: string) => {
    setState(prev => ({
      ...prev,
      meta: {
        ...prev.meta,
        accounts: prev.meta.accounts.filter(a => a.id !== id)
      }
    }));
  };

  // Categories & Budgets
  const addCategory = (cat: Omit<CategoryItem, 'id'>) => {
    const newCat: CategoryItem = { ...cat, id: 'c_' + Math.random().toString(36).substring(2, 9) };
    setState(prev => ({
      ...prev,
      meta: { ...prev.meta, categories: [...prev.meta.categories, newCat] }
    }));
  };

  const updateCategory = (cat: CategoryItem) => {
    setState(prev => ({
      ...prev,
      meta: {
        ...prev.meta,
        categories: prev.meta.categories.map(c => (c.id === cat.id ? cat : c))
      }
    }));
  };

  const deleteCategory = (id: string) => {
    setState(prev => ({
      ...prev,
      meta: {
        ...prev.meta,
        categories: prev.meta.categories.filter(c => c.id !== id && c.parent !== id)
      }
    }));
  };

  const updateCategoryBudget = (catId: string, budget: number) => {
    setState(prev => ({
      ...prev,
      meta: {
        ...prev.meta,
        budgets: { ...prev.meta.budgets, [catId]: budget }
      }
    }));
  };

  // Loans Management (Section 1.2 ه & Flow 5)
  const addLoan = (loan: Omit<LoanItem, 'id'>) => {
    const newLoan: LoanItem = { ...loan, id: 'ln_' + Math.random().toString(36).substring(2, 9) };
    setState(prev => {
      const loans = [...(prev.meta.loans || []), newLoan];
      let recurring = [...prev.meta.recurring];

      // Automatically create a recurring payment rule if requested
      if (newLoan.makeRule && newLoan.accId) {
        recurring.push({
          id: 'rec_ln_' + newLoan.id,
          type: 'expense',
          amount: newLoan.payment,
          accId: newLoan.accId,
          freq: 'monthly',
          day: 1,
          leadDays: 3,
          confirmBefore: true,
          paused: false,
          last: ''
        });
      }

      return {
        ...prev,
        meta: { ...prev.meta, loans, recurring, updatedAt: Date.now() }
      };
    });
  };

  const updateLoan = (loan: LoanItem) => {
    setState(prev => ({
      ...prev,
      meta: {
        ...prev.meta,
        loans: (prev.meta.loans || []).map(l => (l.id === loan.id ? loan : l)),
        updatedAt: Date.now()
      }
    }));
  };

  const deleteLoan = (id: string) => {
    setState(prev => ({
      ...prev,
      meta: {
        ...prev.meta,
        loans: (prev.meta.loans || []).filter(l => l.id !== id),
        recurring: prev.meta.recurring.filter(r => r.id !== 'rec_ln_' + id),
        updatedAt: Date.now()
      }
    }));
  };

  const payLoanInstallment = (loanId: string, accId?: string) => {
    const loan = (state.meta.loans || []).find(l => l.id === loanId);
    if (!loan || loan.paid >= loan.months) return;

    const targetAccId = accId || loan.accId || state.meta.accounts[0]?.id;
    if (!targetAccId) return;

    const date = todayISO();
    const newTx: TransactionItem = {
      id: 'tx_' + Math.random().toString(36).substring(2, 9),
      type: 'expense',
      amount: loan.payment,
      date,
      note: t('loans.installmentNote', { name: loan.name, paid: loan.paid + 1, total: loan.months }),
      accId: targetAccId
    };
    const targetKey = getTxMonthKey(date);

    setState(prev => {
      const monthObj = prev.tx[targetKey] || { items: [] };
      return {
        ...prev,
        meta: {
          ...prev.meta,
          loans: (prev.meta.loans || []).map(l =>
            l.id === loanId ? { ...l, paid: Math.min(l.months, l.paid + 1) } : l
          ),
          updatedAt: Date.now()
        },
        tx: {
          ...prev.tx,
          [targetKey]: {
            items: [newTx, ...monthObj.items]
          }
        }
      };
    });
  };

  // Assets Management (Section 1.2 ز)
  const addAsset = (asset: Omit<AssetItem, 'id'>) => {
    const newAsset: AssetItem = { ...asset, id: 'ast_' + Math.random().toString(36).substring(2, 9) };
    setState(prev => ({
      ...prev,
      meta: { ...prev.meta, assets: [...(prev.meta.assets || []), newAsset] }
    }));
  };

  const updateAsset = (asset: AssetItem) => {
    setState(prev => ({
      ...prev,
      meta: {
        ...prev.meta,
        assets: (prev.meta.assets || []).map(a => a.id === asset.id ? asset : a)
      }
    }));
  };

  const deleteAsset = (id: string) => {
    setState(prev => ({
      ...prev,
      meta: {
        ...prev.meta,
        assets: (prev.meta.assets || []).filter(a => a.id !== id)
      }
    }));
  };

  // Goals Management (Section 1.2 و)
  const addGoal = (goal: Omit<SavingsGoal, 'id'>) => {
    const newGoal: SavingsGoal = { ...goal, id: 'g_' + Math.random().toString(36).substring(2, 9) };
    setState(prev => ({
      ...prev,
      meta: { ...prev.meta, goals: [...(prev.meta.goals || []), newGoal] }
    }));
  };

  const updateGoal = (goal: SavingsGoal) => {
    setState(prev => ({
      ...prev,
      meta: {
        ...prev.meta,
        goals: (prev.meta.goals || []).map(g => (g.id === goal.id ? goal : g))
      }
    }));
  };

  const deleteGoal = (id: string) => {
    setState(prev => ({
      ...prev,
      meta: {
        ...prev.meta,
        goals: (prev.meta.goals || []).filter(g => g.id !== id)
      }
    }));
  };

  const contributeToGoal = (goalId: string, amount: number, accId: string) => {
    const goal = (state.meta.goals || []).find(g => g.id === goalId);
    if (!goal || !(amount > 0)) return;

    const date = todayISO();
    const newTx: TransactionItem = {
      id: 'tx_' + Math.random().toString(36).substring(2, 9),
      type: 'expense',
      amount,
      date,
      note: t('goals.contributionNote', { name: goal.name }),
      accId
    };
    const targetKey = getTxMonthKey(date);

    // Update goal saved amount & append transaction atomically without dismissing modal
    setState(prev => {
      const monthObj = prev.tx[targetKey] || { items: [] };
      return {
        ...prev,
        meta: {
          ...prev.meta,
          goals: (prev.meta.goals || []).map(g =>
            g.id === goalId ? { ...g, saved: g.saved + amount } : g
          ),
          updatedAt: Date.now()
        },
        tx: {
          ...prev.tx,
          [targetKey]: {
            items: [newTx, ...monthObj.items]
          }
        }
      };
    });
  };

  // Recurring bills management (Section 1.2 د & Flow 3)
  const addRecurring = (rule: Omit<RecurringRule, 'id'>) => {
    const newRule: RecurringRule = { ...rule, id: 'rec_' + Math.random().toString(36).substring(2, 9) };
    setState(prev => ({
      ...prev,
      meta: { ...prev.meta, recurring: [...prev.meta.recurring, newRule] }
    }));
  };

  const updateRecurring = (rule: RecurringRule) => {
    setState(prev => ({
      ...prev,
      meta: {
        ...prev.meta,
        recurring: prev.meta.recurring.map(r => (r.id === rule.id ? rule : r))
      }
    }));
  };

  const deleteRecurring = (id: string) => {
    setState(prev => ({
      ...prev,
      meta: {
        ...prev.meta,
        recurring: prev.meta.recurring.filter(r => r.id !== id)
      }
    }));
  };

  const confirmRecurring = (rule: RecurringRule, customAmount?: number) => {
    const payAmt = customAmount !== undefined && customAmount > 0 ? customAmount : rule.amount;

    addTransaction({
      type: rule.type,
      amount: payAmt,
      date: todayISO(),
      note: 'پرداخت خودکار قبض / تکرار دوره‌ای',
      accId: rule.accId,
      catId: rule.catId,
      toId: rule.toId,
      recId: rule.id
    });

    // Update rule.last with today
    setState(prev => ({
      ...prev,
      meta: {
        ...prev.meta,
        recurring: prev.meta.recurring.map(r =>
          r.id === rule.id ? { ...r, last: todayISO() } : r
        )
      }
    }));
  };

  const skipRecurring = (rule: RecurringRule) => {
    setState(prev => ({
      ...prev,
      meta: {
        ...prev.meta,
        recurring: prev.meta.recurring.map(r =>
          r.id === rule.id ? { ...r, last: todayISO() } : r
        )
      }
    }));
  };

  // People (Debt parties)
  const addPerson = (name: string, initial: number) => {
    const newPerson: PersonItem = { id: 'p_' + Math.random().toString(36).substring(2, 9), name, initial };
    setState(prev => ({
      ...prev,
      meta: { ...prev.meta, people: [...prev.meta.people, newPerson] }
    }));
  };

  const deletePerson = (id: string) => {
    setState(prev => ({
      ...prev,
      meta: {
        ...prev.meta,
        people: prev.meta.people.filter(p => p.id !== id)
      }
    }));
  };

  const updateSettings = (newSettings: Partial<AppSettings>) => {
    setState(prev => ({
      ...prev,
      meta: {
        ...prev.meta,
        settings: { ...prev.meta.settings, ...newSettings }
      }
    }));
  };

  const restoreState = (newState: RizKharjRootState) => {
    if (newState && newState.meta && newState.meta.v) {
      if (newState.meta.settings?.lang) {
        setAppLocale((newState.meta.settings.lang as SupportedLocale) || 'fa');
      }
      if (!newState.meta.assets) {
        newState.meta.assets = [];
      }
      if (!newState.meta.loans) {
        newState.meta.loans = [];
      }
      if (!newState.meta.goals) {
        newState.meta.goals = [];
      }
      setState(newState);
    }
  };

  const resetAllData = () => {
    const emptyState = getInitialState();
    emptyState.tx = {};
    emptyState.meta.loans = [];
    emptyState.meta.sampleSeeded = false;
    emptyState.meta.onboardingDone = true;
    setState(emptyState);
  };

  const seedSampleData = () => {
    const s = getInitialState();
    s.meta.onboardingDone = true;
    setState(s);
  };

  return (
    <AppContext.Provider
      value={{
        state,
        activeMonth,
        activeTab,
        activeModal,
        editingTx,
        reportCustomRange,
        setReportCustomRange,
        isLocked,
        needsOnboarding,
        setActiveTab,
        openModal,
        closeModal,
        prevMonth,
        nextMonth,
        jumpToCurrentMonth,
        unlockWithPin,
        lockApp,
        completeOnboarding,
        currentMonthTransactions,
        allTransactions,
        accountBalances,
        totalAssetsValue,
        netWorth,
        addTransaction,
        updateTransaction,
        deleteTransaction,
        addAccount,
        updateAccount,
        deleteAccount,
        addCategory,
        updateCategory,
        deleteCategory,
        updateCategoryBudget,
        addLoan,
        updateLoan,
        deleteLoan,
        payLoanInstallment,
        addAsset,
        updateAsset,
        deleteAsset,
        addGoal,
        updateGoal,
        deleteGoal,
        contributeToGoal,
        addRecurring,
        updateRecurring,
        deleteRecurring,
        confirmRecurring,
        skipRecurring,
        addPerson,
        deletePerson,
        updateSettings,
        restoreState,
        convertCurrency,
        resetAllData,
        seedSampleData
      }}
    >
      {children}
    </AppContext.Provider>
  );
};

export const useApp = () => {
  const context = useContext(AppContext);
  if (!context) throw new Error('useApp must be used within an AppProvider');
  return context;
};
