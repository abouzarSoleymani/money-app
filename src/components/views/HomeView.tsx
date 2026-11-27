import React, { useState, useMemo } from 'react';
import { useApp } from '../../context/AppContext';
import { formatCurrency } from '../../utils/financial';
import {
  formatHeaderDate,
  toPersianDigits,
  JALALI_MONTH_NAMES_FA,
  JALALI_MONTH_NAMES_EN,
  GREGORIAN_MONTH_NAMES_FA,
  GREGORIAN_MONTH_NAMES_EN,
  getCurrentYearMonth,
} from '../../utils/jalali';
import { t } from '../../i18n';
import {
  Eye,
  EyeOff,
  Edit2,
  ChevronRight,
  ChevronLeft,
  Target,
  Sprout,
  Users,
  Gem,
  PiggyBank,
  Notebook,
  Plus,
  Wallet,
  Building2,
  Landmark,
} from 'lucide-react';

export const HomeView: React.FC = () => {
  const {
    state,
    activeMonth,
    prevMonth,
    nextMonth,
    jumpToCurrentMonth,
    currentMonthTransactions,
    accountBalances,
    totalAssetsValue,
    netWorth,
    openModal,
    setActiveTab,
  } = useApp();

  const [isBalanceHidden, setIsBalanceHidden] = useState(false);

  const isFa = state.meta.settings.lang === 'fa';
  const isJalali = state.meta.settings.calendar === 'jalali';
  const curCurrency = state.meta.settings.currency;

  // Header Persian/English Date
  const headerDateStr = useMemo(() => {
    return formatHeaderDate(isJalali, isFa);
  }, [isJalali, isFa]);

  // Current Month Name and Status
  const currentYM = useMemo(() => getCurrentYearMonth(isJalali), [isJalali]);
  const isCurrentMonth = activeMonth.y === currentYM.y && activeMonth.m === currentYM.m;

  const monthName = isJalali
    ? (isFa ? JALALI_MONTH_NAMES_FA[activeMonth.m - 1] : JALALI_MONTH_NAMES_EN[activeMonth.m - 1])
    : (isFa ? GREGORIAN_MONTH_NAMES_FA[activeMonth.m - 1] : GREGORIAN_MONTH_NAMES_EN[activeMonth.m - 1]);

  const yearDisplay = (isJalali && isFa)
    ? toPersianDigits(activeMonth.y)
    : activeMonth.y;

  // Monthly totals (integer arithmetic BR-001)
  const { totalIncome, totalExpense, netBalance } = useMemo(() => {
    let inc = 0;
    let exp = 0;

    currentMonthTransactions.forEach(item => {
      const amt = Math.round(item.amount) || 0;
      if (item.type === 'income') inc += amt;
      if (item.type === 'expense') exp += amt;
    });

    return {
      totalIncome: Math.round(inc),
      totalExpense: Math.round(exp),
      netBalance: Math.round(inc - exp),
    };
  }, [currentMonthTransactions]);

  // Total balance across accounts (integer arithmetic BR-001)
  const totalBalance = useMemo(() => {
    return Math.round(
      Object.values(accountBalances).reduce((sum, b) => sum + (Math.round(b) || 0), 0)
    );
  }, [accountBalances]);

  // Spending grouped by category
  const categoryExpenses = useMemo(() => {
    const map: Record<string, number> = {};
    currentMonthTransactions.forEach(item => {
      if (item.type === 'expense' && item.catId) {
        const cat = state.meta.categories.find(c => c.id === item.catId);
        const parentId = cat?.parent || item.catId;
        const amt = Math.round(item.amount) || 0;
        map[parentId] = (map[parentId] || 0) + amt;
      }
    });
    return map;
  }, [currentMonthTransactions, state.meta.categories]);

  const hasCategoryExpenses = Object.keys(categoryExpenses).length > 0;

  // Monthly budget
  const monthlyBudget = Math.round(state.meta.settings.budget || 0);
  const budgetProgress = monthlyBudget > 0 ? Math.min(100, (totalExpense / monthlyBudget) * 100) : 0;

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
      {/* 1. Header: RizKharj & Date */}
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
        <div style={{ fontSize: '20px', fontWeight: 800, color: 'var(--ink)' }}>
          {t('common.appName')}
        </div>
        <div style={{ fontSize: '13px', color: 'var(--ink-2)' }}>
          {headerDateStr}
        </div>
      </div>

      {/* 2. Total Balance Card */}
      <div id="balance-card">
        <div style={{ display: 'flex', alignItems: 'center', gap: '6px', fontSize: '13px', color: 'var(--ink-2)' }}>
          <span>{t('dashboard.totalBalance')}</span>
          <button
            id="btn-toggle-balance"
            onClick={() => setIsBalanceHidden(!isBalanceHidden)}
            style={{ color: 'var(--ink-3)', padding: '2px' }}
            title={isBalanceHidden ? t('dashboard.showBalance') : t('dashboard.hideBalance')}
          >
            {isBalanceHidden ? <EyeOff size={16} /> : <Eye size={16} />}
          </button>
        </div>

        <div
          id="total-balance-value"
          className="num"
          style={{ fontSize: '24px', fontWeight: 800, color: 'var(--ink)', marginTop: '4px' }}
        >
          {isBalanceHidden ? '••••••••' : formatCurrency(totalBalance, curCurrency, true, isFa)}
        </div>

        {totalAssetsValue > 0 && (
          <div
            id="net-worth-row"
            data-testid="net-worth-row"
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: '6px',
              fontSize: '12px',
              color: 'var(--ink-2)',
              marginTop: '6px',
              paddingTop: '6px',
              borderTop: '1px dashed var(--line)',
            }}
          >
            <span>{t('assets.netWorth')}:</span>
            <span
              className="num"
              style={{ fontWeight: 700, color: 'var(--accent)' }}
              data-testid="net-worth-value"
            >
              {isBalanceHidden ? '••••••••' : formatCurrency(netWorth, curCurrency, true, isFa)}
            </span>
          </div>
        )}
      </div>

      {/* 3. Accounts Row */}
      <div>
        <div className="section-header">
          <span className="section-title">{t('dashboard.accounts')}</span>
          <button
            onClick={() => openModal('new_account')}
            className="section-action"
            style={{ display: 'flex', alignItems: 'center', gap: '4px' }}
          >
            <Edit2 size={13} />
            <span>{t('dashboard.edit')}</span>
          </button>
        </div>

        <div
          id="accounts-row"
          style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(auto-fill, minmax(130px, 1fr))',
            gap: '12px',
          }}
        >
          {state.meta.accounts.map(acc => {
            const bal = Math.round(accountBalances[acc.id] || 0);
            const isCash = acc.type === 'cash';
            return (
              <div
                key={acc.id}
                onClick={() => openModal('new_account')}
                className="card card-clickable account-card"
                data-account-id={acc.id}
                style={{
                  padding: '14px',
                  display: 'flex',
                  flexDirection: 'column',
                  gap: '8px',
                  borderRadius: '14px',
                  background: 'var(--surface)',
                }}
              >
                <div
                  style={{
                    width: '32px',
                    height: '32px',
                    borderRadius: '8px',
                    background: isCash ? 'rgba(52, 183, 143, 0.15)' : 'rgba(59, 130, 246, 0.15)',
                    color: isCash ? 'var(--accent)' : '#3b82f6',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                  }}
                >
                  {isCash ? <Wallet size={18} /> : <Building2 size={18} />}
                </div>

                <div>
                  <div
                    style={{
                      fontSize: '13px',
                      color: 'var(--ink-2)',
                      whiteSpace: 'nowrap',
                      overflow: 'hidden',
                      textOverflow: 'ellipsis',
                    }}
                  >
                    {acc.name}
                  </div>
                  <div
                    className="num account-balance"
                    style={{ fontSize: '14px', fontWeight: 700, color: 'var(--ink)', marginTop: '2px' }}
                  >
                    {isBalanceHidden ? '••••' : formatCurrency(bal, acc.currency)}
                  </div>
                </div>
              </div>
            );
          })}

          {/* Add Account Card */}
          <div
            id="btn-new-account"
            onClick={() => openModal('new_account')}
            className="card card-clickable"
            style={{
              padding: '14px',
              display: 'flex',
              flexDirection: 'column',
              alignItems: 'center',
              justifyContent: 'center',
              gap: '6px',
              borderRadius: '14px',
              border: '1px dashed var(--line-dashed)',
              background: 'transparent',
              minHeight: '88px',
            }}
          >
            <div
              style={{
                display: 'flex',
                alignItems: 'center',
                gap: '6px',
                color: 'var(--ink-2)',
                fontSize: '13px',
                fontWeight: 600,
              }}
            >
              <Plus size={16} />
              <span>{t('dashboard.add')}</span>
            </div>
          </div>
        </div>
      </div>

      {/* 4. Month Navigator Card & Income/Expense Summary */}
      <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
        {/* Month Selector Pill */}
        <div
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            background: 'var(--surface-2)',
            borderRadius: '12px',
            padding: '10px 14px',
          }}
        >
          <button onClick={prevMonth} title={t('dashboard.prevMonth')} style={{ color: 'var(--ink-2)', padding: '4px' }}>
            <ChevronRight size={18} />
          </button>

          <div
            onClick={jumpToCurrentMonth}
            style={{ display: 'flex', alignItems: 'center', gap: '8px', cursor: 'pointer' }}
          >
            <span style={{ fontSize: '15px', fontWeight: 700, color: 'var(--ink)' }}>
              {monthName} {yearDisplay}
            </span>
            {isCurrentMonth && (
              <span
                style={{
                  fontSize: '11px',
                  color: 'var(--ink-3)',
                  background: 'rgba(255, 255, 255, 0.06)',
                  padding: '2px 8px',
                  borderRadius: '999px',
                }}
              >
                {t('dashboard.thisMonth')}
              </span>
            )}
          </div>

          <button onClick={nextMonth} title={t('dashboard.nextMonth')} style={{ color: 'var(--ink-2)', padding: '4px' }}>
            <ChevronLeft size={18} />
          </button>
        </div>

        {/* Split Income / Expense Card */}
        <div className="card" style={{ padding: 0, overflow: 'hidden' }}>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', borderBottom: '1px solid var(--line)' }}>
            {/* Income Card */}
            <div
              id="stat-income"
              onClick={() => setActiveTab('tx')}
              className="card-clickable"
              style={{
                padding: '14px 16px',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                borderInlineEnd: '1px solid var(--line)',
              }}
            >
              <div>
                <div style={{ display: 'flex', alignItems: 'center', gap: '6px', fontSize: '12px', color: 'var(--ink-2)' }}>
                  <span style={{ width: '8px', height: '8px', borderRadius: '50%', background: 'var(--income)' }} />
                  <span>{t('dashboard.income')}</span>
                </div>
                <div className="num" style={{ fontSize: '15px', fontWeight: 700, color: 'var(--ink)', marginTop: '4px' }}>
                  {formatCurrency(totalIncome, curCurrency)}
                </div>
              </div>
              <ChevronLeft size={16} color="var(--ink-3)" />
            </div>

            {/* Expense Card */}
            <div
              id="stat-expense"
              onClick={() => setActiveTab('tx')}
              className="card-clickable"
              style={{
                padding: '14px 16px',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
              }}
            >
              <div>
                <div style={{ display: 'flex', alignItems: 'center', gap: '6px', fontSize: '12px', color: 'var(--ink-2)' }}>
                  <span style={{ width: '8px', height: '8px', borderRadius: '50%', background: 'var(--expense)' }} />
                  <span>{t('dashboard.expense')}</span>
                </div>
                <div className="num" style={{ fontSize: '15px', fontWeight: 700, color: 'var(--ink)', marginTop: '4px' }}>
                  {formatCurrency(totalExpense, curCurrency)}
                </div>
              </div>
              <ChevronLeft size={16} color="var(--ink-3)" />
            </div>
          </div>

          {/* Month Balance Row */}
          <div
            id="stat-net-balance"
            onClick={() => setActiveTab('tx')}
            className="card-clickable"
            style={{
              padding: '12px 16px',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
            }}
          >
            <span style={{ fontSize: '13px', color: 'var(--ink-2)' }}>
              {t('dashboard.monthRemaining')}
            </span>
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <span
                className="num"
                style={{ fontSize: '14px', fontWeight: 700, color: netBalance >= 0 ? 'var(--income)' : 'var(--expense)' }}
              >
                {formatCurrency(netBalance, curCurrency)}
              </span>
              <ChevronLeft size={16} color="var(--ink-3)" />
            </div>
          </div>
        </div>
      </div>

      {/* 5. Monthly Budget Banner */}
      <div
        onClick={() => openModal('categories')}
        className="card card-clickable"
        style={{
          display: 'flex',
          alignItems: 'center',
          gap: '14px',
          padding: '16px',
          borderRadius: '14px',
        }}
      >
        <div
          style={{
            width: '38px',
            height: '38px',
            borderRadius: '10px',
            background: 'rgba(52, 183, 143, 0.15)',
            color: 'var(--accent)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            flexShrink: 0,
          }}
        >
          <Target size={22} />
        </div>

        <div style={{ flex: 1 }}>
          <div style={{ fontSize: '14px', fontWeight: 700, color: 'var(--ink)' }}>
            {t('dashboard.monthlyBudget')}
          </div>
          <div style={{ fontSize: '12px', color: 'var(--ink-2)', marginTop: '2px' }}>
            {monthlyBudget > 0
              ? t('dashboard.budgetConsumed', { pct: isFa ? toPersianDigits(Math.round(budgetProgress)) : Math.round(budgetProgress) })
              : t('dashboard.setBudgetHint')}
          </div>
        </div>

        <ChevronLeft size={16} color="var(--ink-3)" />
      </div>

      {/* 6. Expenses by Category */}
      <div>
        <div className="section-header">
          <span className="section-title">{t('dashboard.expensesByCategory')}</span>
          <button
            onClick={() => setActiveTab('reports')}
            className="section-action"
          >
            {t('common.report')}
          </button>
        </div>

        {hasCategoryExpenses ? (
          <div className="card" style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
            {Object.entries(categoryExpenses).map(([catId, amount]) => {
              const cat = state.meta.categories.find(c => c.id === catId);
              const pct = totalExpense > 0 ? (amount / totalExpense) * 100 : 0;
              return (
                <div key={catId} style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                    <div style={{ width: '10px', height: '10px', borderRadius: '50%', background: cat?.color || 'var(--accent)' }} />
                    <span style={{ fontSize: '13px', color: 'var(--ink)' }}>{isFa ? (cat?.fa || cat?.name) : (cat?.name || cat?.fa || catId)}</span>
                  </div>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                    <span style={{ fontSize: '11px', color: 'var(--ink-3)' }}>
                      {isFa ? toPersianDigits(Math.round(pct)) : Math.round(pct)}٪
                    </span>
                    <span className="num" style={{ fontSize: '13px', fontWeight: 600 }}>
                      {formatCurrency(Math.round(amount), curCurrency)}
                    </span>
                  </div>
                </div>
              );
            })}
          </div>
        ) : (
          <div
            className="card"
            style={{
              display: 'flex',
              flexDirection: 'column',
              alignItems: 'center',
              justifyContent: 'center',
              padding: '36px 20px',
              gap: '12px',
              textAlign: 'center',
            }}
          >
            <div
              style={{
                width: '48px',
                height: '48px',
                borderRadius: '50%',
                background: 'rgba(52, 183, 143, 0.1)',
                color: 'var(--accent)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <Sprout size={28} />
            </div>
            <div style={{ fontSize: '13px', color: 'var(--ink-2)' }}>
              {t('dashboard.noExpensesThisMonth')}
            </div>
          </div>
        )}
      </div>

      {/* 7. Debt & Credit & Loans */}
      <div>
        <div className="section-header">
          <span className="section-title">{t('dashboard.debtAndCredit')}</span>
          <div style={{ display: 'flex', gap: '8px' }}>
            <button
              onClick={() => openModal('loans')}
              className="section-action"
              id="btn-open-loans"
              data-testid="btn-open-loans"
            >
              {t('dashboard.loans')}
            </button>
            <button
              onClick={() => openModal('debt_planner')}
              className="section-action"
              id="btn-open-debt-planner"
              data-testid="btn-open-debt-planner"
            >
              {t('dashboard.debtPlanner')}
            </button>
          </div>
        </div>

        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2, minmax(0, 1fr))', gap: '10px' }}>
          {/* People Debts Card */}
          <div
            id="debt-card"
            data-testid="debt-card"
            onClick={() => openModal('debt_planner')}
            className="card card-clickable"
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: '12px',
              padding: '14px',
              minWidth: 0,
            }}
          >
            <div
              style={{
                width: '36px',
                height: '36px',
                borderRadius: '10px',
                background: 'rgba(52, 183, 143, 0.15)',
                color: 'var(--accent)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                flexShrink: 0,
              }}
            >
              <Users size={20} />
            </div>

            <div style={{ flex: 1, minWidth: 0 }}>
              <div style={{ fontSize: '13px', fontWeight: 700, color: 'var(--ink)' }}>
                {t('dashboard.debtAndCredit')}
              </div>
              <div style={{ fontSize: '11.5px', color: 'var(--ink-2)', marginTop: '2px', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                {(state.meta.people || []).length > 0
                  ? t('dashboard.peopleDebtsCount', { count: isFa ? toPersianDigits(state.meta.people.length) : state.meta.people.length })
                  : t('dashboard.addPersonHint')}
              </div>
            </div>
          </div>

          {/* Loans Card */}
          <div
            id="loans-card"
            data-testid="loans-card"
            onClick={() => openModal('loans')}
            className="card card-clickable"
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: '12px',
              padding: '14px',
              minWidth: 0,
            }}
          >
            <div
              style={{
                width: '36px',
                height: '36px',
                borderRadius: '10px',
                background: 'rgba(59, 130, 246, 0.15)',
                color: '#3b82f6',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                flexShrink: 0,
              }}
            >
              <Landmark size={20} />
            </div>

            <div style={{ flex: 1, minWidth: 0 }}>
              <div style={{ fontSize: '13px', fontWeight: 700, color: 'var(--ink)' }}>
                {t('dashboard.loans')}
              </div>
              <div style={{ fontSize: '11.5px', color: 'var(--ink-2)', marginTop: '2px', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                {(state.meta.loans || []).length > 0
                  ? t('dashboard.activeLoansCount', { count: isFa ? toPersianDigits(state.meta.loans.length) : state.meta.loans.length })
                  : t('dashboard.addLoan')}
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* 8. Assets */}
      <div>
        <div className="section-header">
          <span className="section-title">{t('dashboard.assets')}</span>
          <button
            onClick={() => openModal('assets')}
            className="section-action"
            data-testid="btn-manage-assets"
          >
            {(state.meta.assets || []).length > 0 ? t('common.edit') : t('dashboard.addAsset')}
          </button>
        </div>

        <div
          onClick={() => openModal('assets')}
          className="card card-clickable"
          id="assets-card"
          data-testid="assets-card"
          style={{
            display: 'flex',
            alignItems: 'center',
            gap: '14px',
            padding: '16px',
          }}
        >
          <div
            style={{
              width: '38px',
              height: '38px',
              borderRadius: '10px',
              background: 'rgba(52, 183, 143, 0.15)',
              color: 'var(--accent)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              flexShrink: 0,
            }}
          >
            <Gem size={22} />
          </div>

          <div style={{ flex: 1 }}>
            {(state.meta.assets || []).length > 0 ? (
              <>
                <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                  <span style={{ fontSize: '14px', fontWeight: 700, color: 'var(--ink)' }}>
                    {t('dashboard.assets')}
                  </span>
                  <span
                    className="badge"
                    style={{
                      fontSize: '11px',
                      padding: '2px 8px',
                      background: 'rgba(52, 183, 143, 0.12)',
                      color: 'var(--accent)',
                      borderRadius: '12px',
                    }}
                    data-testid="home-assets-count-badge"
                  >
                    {t('assets.itemsCount', { count: isFa ? toPersianDigits(state.meta.assets.length) : state.meta.assets.length })}
                  </span>
                </div>
                <div
                  className="num"
                  style={{
                    fontSize: '16px',
                    fontWeight: 800,
                    color: 'var(--accent)',
                    marginTop: '4px',
                  }}
                  data-testid="home-total-assets-value"
                >
                  {formatCurrency(totalAssetsValue, curCurrency, true, isFa)}
                </div>
              </>
            ) : (
              <>
                <div style={{ fontSize: '14px', fontWeight: 700, color: 'var(--ink)' }}>
                  {t('dashboard.addAsset')}
                </div>
                <div style={{ fontSize: '12px', color: 'var(--ink-2)', marginTop: '2px', lineHeight: 1.4 }}>
                  {t('dashboard.addAssetHint')}
                </div>
              </>
            )}
          </div>

          <ChevronLeft size={16} color="var(--ink-3)" className="rtl-mirror" />
        </div>
      </div>

      {/* 9. Savings Goals */}
      <div>
        <div className="section-header">
          <span className="section-title">{t('dashboard.savingsGoals')}</span>
          <button
            onClick={() => openModal('goals')}
            className="section-action"
            id="btn-open-goals"
            data-testid="btn-open-goals"
          >
            {(state.meta.goals || []).length > 0 ? t('common.edit') : t('dashboard.addGoal')}
          </button>
        </div>

        <div
          id="goals-card"
          data-testid="goals-card"
          onClick={() => openModal('goals')}
          className="card card-clickable"
          style={{
            display: 'flex',
            alignItems: 'center',
            gap: '14px',
            padding: '16px',
            minWidth: 0,
          }}
        >
          <div
            style={{
              width: '38px',
              height: '38px',
              borderRadius: '10px',
              background: 'rgba(52, 183, 143, 0.15)',
              color: 'var(--accent)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              flexShrink: 0,
            }}
          >
            <PiggyBank size={22} />
          </div>

          <div style={{ flex: 1, minWidth: 0 }}>
            <div style={{ fontSize: '14px', fontWeight: 700, color: 'var(--ink)' }}>
              {t('dashboard.savingsGoals')}
            </div>
            <div style={{ fontSize: '12px', color: 'var(--ink-2)', marginTop: '2px', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
              {(state.meta.goals || []).length > 0
                ? t('dashboard.activeGoalsCount', { count: isFa ? toPersianDigits(state.meta.goals.length) : state.meta.goals.length })
                : t('dashboard.addGoalHint')}
            </div>
          </div>

          <ChevronLeft size={16} color="var(--ink-3)" className="rtl-mirror" />
        </div>
      </div>

      {/* 10. Recent Transactions */}
      <div>
        <div className="section-header">
          <span className="section-title">{t('dashboard.recentTransactions')}</span>
        </div>

        {currentMonthTransactions.length > 0 ? (
          <div
            id="recent-transactions-list"
            className="card"
            style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}
          >
            {currentMonthTransactions.slice(0, 5).map(tx => {
              const cat = state.meta.categories.find(c => c.id === tx.catId);
              const isInc = tx.type === 'income';
              const amt = Math.round(tx.amount);
              return (
                <div
                  key={tx.id}
                  onClick={() => openModal('edit_tx', tx)}
                  className="card-clickable recent-tx-item"
                  data-tx-id={tx.id}
                  style={{
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'space-between',
                    padding: '8px 4px',
                  }}
                >
                  <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                    <div
                      style={{
                        width: '32px',
                        height: '32px',
                        borderRadius: '8px',
                        background: isInc ? 'rgba(52, 183, 143, 0.15)' : 'rgba(229, 83, 83, 0.15)',
                        color: isInc ? 'var(--income)' : 'var(--expense)',
                        display: 'flex',
                        alignItems: 'center',
                        justifyContent: 'center',
                      }}
                    >
                      <span style={{ fontSize: '12px', fontWeight: 700 }}>{isInc ? '+' : '-'}</span>
                    </div>
                    <div>
                      <div style={{ fontSize: '13px', fontWeight: 600, color: 'var(--ink)' }}>
                        {tx.note || (isFa ? (cat?.fa || cat?.name) : (cat?.name || cat?.fa)) || t('nav.transactions')}
                      </div>
                      <div style={{ fontSize: '11px', color: 'var(--ink-3)' }}>
                        {isFa ? (cat?.fa || cat?.name) : (cat?.name || cat?.fa) || ''}
                      </div>
                    </div>
                  </div>

                  <div
                    className="num"
                    style={{
                      fontSize: '14px',
                      fontWeight: 700,
                      color: isInc ? 'var(--income)' : 'var(--expense)',
                    }}
                  >
                    {isInc ? '+' : '-'} {formatCurrency(amt, curCurrency)}
                  </div>
                </div>
              );
            })}
          </div>
        ) : (
          <div
            id="recent-transactions-empty"
            className="card"
            style={{
              display: 'flex',
              flexDirection: 'column',
              alignItems: 'center',
              justifyContent: 'center',
              padding: '36px 20px',
              gap: '10px',
              textAlign: 'center',
            }}
          >
            <div
              style={{
                width: '48px',
                height: '48px',
                borderRadius: '10px',
                background: 'rgba(255, 255, 255, 0.05)',
                color: 'var(--ink-2)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <Notebook size={26} />
            </div>
            <div>
              <div style={{ fontSize: '13px', fontWeight: 600, color: 'var(--ink)' }}>
                {t('dashboard.noTransactionsYet')}
              </div>
              <div style={{ fontSize: '12px', color: 'var(--ink-3)', marginTop: '4px' }}>
                {t('dashboard.firstTxHint')}
              </div>
            </div>
          </div>
        )}
      </div>
    </div>
  );
};
