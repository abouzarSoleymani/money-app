import React, { useState, useMemo, useEffect } from 'react';
import { useApp } from '../../context/AppContext';
import { simulateDebtPayoff, formatCurrency, loanImpliedRate, type DebtItemInput } from '../../utils/financial';
import { toPersianDigits } from '../../utils/jalali';
import { t } from '../../i18n';
import { X, Sparkles, Trophy, CheckCircle, Users, Plus, Minus, Trash2, AlertCircle } from 'lucide-react';

export const DebtPlannerModal: React.FC = () => {
  const { state, closeModal, addPerson, deletePerson } = useApp();
  const curCurrency = state.meta.settings.currency || 'IRT';
  const isFa = state.meta.settings.lang === 'fa';
  const isMinorFiat = curCurrency === 'USD' || curCurrency === 'EUR' || curCurrency === 'GBP';
  const sliderMax = isMinorFiat ? 5000 : 15000000;
  const sliderStep = isMinorFiat ? 50 : 500000;
  const defaultPersonalPayment = isMinorFiat ? 50 : 500000;

  const [activeTab, setActiveTab] = useState<'simulation' | 'people'>('simulation');
  const [strategy, setStrategy] = useState<'snowball' | 'avalanche'>('snowball');
  const [extraMonthly, setExtraMonthly] = useState<number>(() => (isMinorFiat ? 100 : 1000000));

  // New Person Form state
  const [personName, setPersonName] = useState('');
  const [personInitial, setPersonInitial] = useState('0');
  const [isPositive, setIsPositive] = useState(false); // Default: we owe them (debt)
  const [personError, setPersonError] = useState<string | null>(null);

  // Handle ESC key to dismiss modal
  useEffect(() => {
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        closeModal();
      }
    };
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [closeModal]);

  // Aggregate loans + people debts
  const debts: DebtItemInput[] = useMemo(() => {
    const list: DebtItemInput[] = [];

    // 1. From Bank Loans
    (state.meta.loans || []).forEach(loan => {
      const remainingMonths = Math.max(0, loan.months - loan.paid);
      if (remainingMonths > 0) {
        const remainingDebt = remainingMonths * loan.payment;
        const impliedRate = loanImpliedRate(loan.principal, loan.payment, loan.months);
        list.push({
          id: loan.id,
          name: loan.name,
          annualRate: impliedRate,
          monthlyPayment: loan.payment,
          currentBalance: remainingDebt,
        });
      }
    });

    // 2. From People debts (initial < 0 means we owe them)
    (state.meta.people || []).forEach(p => {
      if (p.initial < 0) {
        const bal = Math.abs(p.initial);
        list.push({
          id: p.id,
          name: t('debtPlanner.personalDebtPrefix', { name: p.name }),
          annualRate: 0, // 0% interest
          monthlyPayment: Math.min(bal, defaultPersonalPayment),
          currentBalance: bal,
        });
      }
    });

    return list;
  }, [state.meta.loans, state.meta.people, state.meta.settings.lang, defaultPersonalPayment]);

  const result = useMemo(() => {
    if (debts.length === 0) {
      return { totalMonths: 0, totalPaid: 0, totalInterest: 0, items: [] };
    }
    return simulateDebtPayoff(debts, extraMonthly, strategy);
  }, [debts, extraMonthly, strategy]);

  const handleAddPerson = (e: React.FormEvent) => {
    e.preventDefault();
    const trimmed = personName.trim();
    if (!trimmed) {
      setPersonError(t('debtPlanner.errorNameRequired'));
      return;
    }

    const rawVal = Math.round(parseFloat(personInitial.replace(/,/g, ''))) || 0;
    const finalVal = isPositive ? Math.abs(rawVal) : -Math.abs(rawVal);

    setPersonError(null);
    addPerson(trimmed, finalVal);
    setPersonName('');
    setPersonInitial('0');
  };

  const formattedMonths = isFa ? toPersianDigits(result.totalMonths) : String(result.totalMonths);

  return (
    <div
      className="modal-overlay"
      onClick={closeModal}
      role="dialog"
      aria-modal="true"
      aria-labelledby="debt-planner-modal-title"
    >
      <div
        className="modal-sheet"
        style={{ maxWidth: '640px' }}
        onClick={e => e.stopPropagation()}
      >
        <div className="modal-header">
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <Sparkles size={20} color="var(--accent)" />
            <div id="debt-planner-modal-title" className="modal-title">
              {t('debtPlanner.title')}
            </div>
          </div>
          <button
            onClick={closeModal}
            className="nav-btn"
            aria-label={t('common.close')}
            title={t('common.close')}
          >
            <X size={20} />
          </button>
        </div>

        {/* Tab Switcher */}
        <div style={{ display: 'flex', borderBottom: '1px solid var(--line)', padding: '0 16px' }}>
          <button
            id="tab-simulation"
            type="button"
            onClick={() => setActiveTab('simulation')}
            style={{
              padding: '12px 16px',
              fontSize: '13px',
              fontWeight: 700,
              background: 'transparent',
              border: 'none',
              borderBottom: activeTab === 'simulation' ? '2px solid var(--accent)' : '2px solid transparent',
              color: activeTab === 'simulation' ? 'var(--accent)' : 'var(--ink-2)',
              cursor: 'pointer',
              display: 'flex',
              alignItems: 'center',
              gap: '6px',
            }}
          >
            <Sparkles size={16} />
            <span>{t('debtPlanner.tabSimulation')}</span>
          </button>

          <button
            id="tab-people"
            type="button"
            onClick={() => setActiveTab('people')}
            style={{
              padding: '12px 16px',
              fontSize: '13px',
              fontWeight: 700,
              background: 'transparent',
              border: 'none',
              borderBottom: activeTab === 'people' ? '2px solid var(--accent)' : '2px solid transparent',
              color: activeTab === 'people' ? 'var(--accent)' : 'var(--ink-2)',
              cursor: 'pointer',
              display: 'flex',
              alignItems: 'center',
              gap: '6px',
            }}
          >
            <Users size={16} />
            <span>{t('debtPlanner.tabPeople')}</span>
            {(state.meta.people || []).length > 0 && (
              <span
                style={{
                  fontSize: '11px',
                  background: 'var(--surface-3)',
                  padding: '2px 6px',
                  borderRadius: '10px',
                }}
              >
                {isFa ? toPersianDigits((state.meta.people || []).length) : (state.meta.people || []).length}
              </span>
            )}
          </button>
        </div>

        <div className="modal-body" style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
          {activeTab === 'simulation' ? (
            <>
              {/* Strategy Selector */}
              <div>
                <label style={{ fontSize: '13px', color: 'var(--ink-2)', marginBottom: '8px', display: 'block', fontWeight: 600 }}>
                  {t('debtPlanner.strategyLabel')}
                </label>
                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
                  <div
                    id="btn-strategy-snowball"
                    onClick={() => setStrategy('snowball')}
                    onKeyDown={e => {
                      if (e.key === 'Enter' || e.key === ' ') {
                        e.preventDefault();
                        setStrategy('snowball');
                      }
                    }}
                    role="button"
                    tabIndex={0}
                    style={{
                      border: `2px solid ${strategy === 'snowball' ? 'var(--accent)' : 'var(--line)'}`,
                      background: strategy === 'snowball' ? 'var(--accent-soft)' : 'var(--surface)',
                      padding: '14px',
                      borderRadius: 'var(--radius-s)',
                      cursor: 'pointer',
                    }}
                  >
                    <div style={{ fontWeight: 700, fontSize: '14px', color: strategy === 'snowball' ? 'var(--accent)' : 'var(--ink)' }}>
                      {t('debtPlanner.snowball')}
                    </div>
                    <div style={{ fontSize: '12px', color: 'var(--ink-2)', marginTop: '4px', lineHeight: 1.5 }}>
                      {t('debtPlanner.snowballDesc')}
                    </div>
                  </div>

                  <div
                    id="btn-strategy-avalanche"
                    onClick={() => setStrategy('avalanche')}
                    onKeyDown={e => {
                      if (e.key === 'Enter' || e.key === ' ') {
                        e.preventDefault();
                        setStrategy('avalanche');
                      }
                    }}
                    role="button"
                    tabIndex={0}
                    style={{
                      border: `2px solid ${strategy === 'avalanche' ? 'var(--accent)' : 'var(--line)'}`,
                      background: strategy === 'avalanche' ? 'var(--accent-soft)' : 'var(--surface)',
                      padding: '14px',
                      borderRadius: 'var(--radius-s)',
                      cursor: 'pointer',
                    }}
                  >
                    <div style={{ fontWeight: 700, fontSize: '14px', color: strategy === 'avalanche' ? 'var(--accent)' : 'var(--ink)' }}>
                      {t('debtPlanner.avalanche')}
                    </div>
                    <div style={{ fontSize: '12px', color: 'var(--ink-2)', marginTop: '4px', lineHeight: 1.5 }}>
                      {t('debtPlanner.avalancheDesc')}
                    </div>
                  </div>
                </div>
              </div>

              {/* Extra Monthly Payment Slider */}
              <div className="card" style={{ padding: '16px', background: 'var(--surface-2)' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '8px' }}>
                  <span style={{ fontSize: '13px', fontWeight: 600 }}>{t('debtPlanner.extraMonthlyLabel')}</span>
                  <span className="num" style={{ fontSize: '16px', fontWeight: 700, color: 'var(--accent)' }}>
                    {formatCurrency(extraMonthly, curCurrency, false, isFa)}
                  </span>
                </div>
                <input
                  id="slider-extra-monthly"
                  type="range"
                  min="0"
                  max={sliderMax}
                  step={sliderStep}
                  value={extraMonthly}
                  onChange={e => setExtraMonthly(Number(e.target.value))}
                  style={{ padding: 0, width: '100%' }}
                  aria-label={t('debtPlanner.extraMonthlyLabel')}
                />
                <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '11px', color: 'var(--ink-3)', marginTop: '4px' }}>
                  <span>{t('debtPlanner.minPaymentHint')}</span>
                  <span>{t('debtPlanner.maxPaymentHint')}</span>
                </div>
              </div>

              {/* Simulation Output Banner */}
              <div
                id="simulation-summary-banner"
                style={{
                  background: 'linear-gradient(135deg, #1E293B, #0F172A)',
                  color: '#FFFFFF',
                  padding: '18px',
                  borderRadius: 'var(--radius)',
                  display: 'grid',
                  gridTemplateColumns: 'repeat(auto-fit, minmax(130px, 1fr))',
                  gap: '14px',
                }}
              >
                <div>
                  <div style={{ fontSize: '11.5px', color: 'rgba(255,255,255,0.7)' }}>
                    {t('debtPlanner.debtFreeTimeline')}
                  </div>
                  <div id="stat-debt-free-months" className="num" style={{ fontSize: '24px', fontWeight: 800, marginTop: '4px', color: '#34D399' }}>
                    {t('debtPlanner.monthsSuffix', { count: formattedMonths })}
                  </div>
                </div>

                <div>
                  <div style={{ fontSize: '11.5px', color: 'rgba(255,255,255,0.7)' }}>
                    {t('debtPlanner.totalPaid')}
                  </div>
                  <div id="stat-total-paid" className="num" style={{ fontSize: '17px', fontWeight: 700, marginTop: '4px' }}>
                    {formatCurrency(result.totalPaid, curCurrency, false, isFa)}
                  </div>
                </div>

                <div>
                  <div style={{ fontSize: '11.5px', color: 'rgba(255,255,255,0.7)' }}>
                    {t('debtPlanner.totalInterest')}
                  </div>
                  <div id="stat-total-interest" className="num" style={{ fontSize: '17px', fontWeight: 700, marginTop: '4px', color: '#F87171' }}>
                    {formatCurrency(result.totalInterest, curCurrency, false, isFa)}
                  </div>
                </div>
              </div>

              {/* Payoff Order Schedule */}
              <div>
                <h3 style={{ fontSize: '14px', fontWeight: 700, marginBottom: '12px', display: 'flex', alignItems: 'center', gap: '6px', color: 'var(--ink)' }}>
                  <Trophy size={18} color="var(--accent)" />
                  <span>{t('debtPlanner.scheduleTitle')}</span>
                </h3>

                {result.items.length === 0 ? (
                  <div
                    id="debts-empty-hint"
                    style={{ textAlign: 'center', padding: '24px', color: 'var(--ink-3)', fontSize: '13px' }}
                  >
                    {t('debtPlanner.noDebts')}
                  </div>
                ) : (
                  <div id="debt-payoff-schedule" style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
                    {result.items.map((item, idx) => {
                      const formattedPayoff = isFa ? toPersianDigits(item.payoffMonth) : String(item.payoffMonth);
                      return (
                        <div
                          key={item.id}
                          className="card payoff-item-card"
                          style={{
                            display: 'flex',
                            justifyContent: 'space-between',
                            alignItems: 'center',
                            background: 'var(--surface-2)',
                            padding: '12px 16px',
                            borderRadius: 'var(--radius-s)',
                          }}
                        >
                          <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                            <span
                              style={{
                                width: '26px',
                                height: '26px',
                                borderRadius: '50%',
                                background: 'var(--accent)',
                                color: '#FFF',
                                fontSize: '12px',
                                display: 'flex',
                                alignItems: 'center',
                                justifyContent: 'center',
                                fontWeight: 700,
                              }}
                            >
                              {isFa ? toPersianDigits(idx + 1) : idx + 1}
                            </span>
                            <div>
                              <div style={{ fontWeight: 600, fontSize: '14px', color: 'var(--ink)' }}>
                                {item.name}
                              </div>
                              <div style={{ fontSize: '11px', color: 'var(--ink-3)' }}>
                                {t('debtPlanner.totalPaidPrefix', {
                                  amount: formatCurrency(item.totalPaid, curCurrency, false, isFa),
                                })}
                              </div>
                            </div>
                          </div>

                          <div style={{ textAlign: isFa ? 'left' : 'right' }}>
                            <div
                              id={`badge-payoff-month-${item.id}`}
                              className="badge badge-income"
                              style={{ fontSize: '12px', gap: '4px', display: 'flex', alignItems: 'center' }}
                            >
                              <CheckCircle size={14} />
                              <span>{t('debtPlanner.payoffMonthBadge', { month: formattedPayoff })}</span>
                            </div>
                          </div>
                        </div>
                      );
                    })}
                  </div>
                )}
              </div>
            </>
          ) : (
            /* People & Contacts Tab */
            <>
              {/* Add Person Form */}
              <form
                id="form-add-person"
                onSubmit={handleAddPerson}
                className="card"
                style={{ padding: '16px', display: 'flex', flexDirection: 'column', gap: '12px' }}
              >
                <div style={{ fontWeight: 700, fontSize: '14px', color: 'var(--ink)' }}>
                  + {t('debtPlanner.addPerson')}
                </div>

                {personError && (
                  <div
                    id="person-error-alert"
                    role="alert"
                    style={{
                      display: 'flex',
                      alignItems: 'center',
                      gap: '8px',
                      padding: '8px 12px',
                      borderRadius: '8px',
                      background: 'var(--expense-soft)',
                      color: 'var(--expense-ink)',
                      fontSize: '13px',
                      fontWeight: 600,
                    }}
                  >
                    <AlertCircle size={16} />
                    <span>{personError}</span>
                  </div>
                )}

                <div>
                  <label htmlFor="input-person-name" style={{ fontSize: '12px', color: 'var(--ink-2)', marginBottom: '4px', display: 'block' }}>
                    {t('debtPlanner.personName')}
                  </label>
                  <input
                    id="input-person-name"
                    name="person-name"
                    type="text"
                    aria-label={t('debtPlanner.personName')}
                    placeholder={t('debtPlanner.personNamePlaceholder')}
                    value={personName}
                    onChange={e => {
                      setPersonName(e.target.value);
                      setPersonError(null);
                    }}
                    autoFocus
                  />
                </div>

                <div>
                  <label htmlFor="input-person-initial" style={{ fontSize: '12px', color: 'var(--ink-2)', marginBottom: '4px', display: 'block' }}>
                    {t('debtPlanner.initialAmount')}
                  </label>
                  <div style={{ display: 'grid', gridTemplateColumns: 'auto 1fr', gap: '8px' }}>
                    <button
                      id="btn-toggle-sign"
                      type="button"
                      onClick={() => setIsPositive(!isPositive)}
                      style={{
                        padding: '8px 14px',
                        borderRadius: 'var(--radius-s)',
                        border: '1px solid var(--line)',
                        background: isPositive ? 'var(--income-soft)' : 'var(--expense-soft)',
                        color: isPositive ? 'var(--accent)' : 'var(--expense-ink)',
                        fontWeight: 700,
                        fontSize: '13px',
                        display: 'flex',
                        alignItems: 'center',
                        gap: '4px',
                        cursor: 'pointer',
                      }}
                      title={isPositive ? t('debtPlanner.theyOweMe') : t('debtPlanner.iOweThem')}
                    >
                      {isPositive ? <Plus size={16} /> : <Minus size={16} />}
                      <span>{isPositive ? t('debtPlanner.creditBadge') : t('debtPlanner.debtBadge')}</span>
                    </button>

                    <input
                      id="input-person-initial"
                      name="person-initial"
                      type="number"
                      dir="ltr"
                      aria-label={t('debtPlanner.initialAmount')}
                      value={personInitial}
                      onChange={e => setPersonInitial(e.target.value)}
                    />
                  </div>
                </div>

                <button
                  id="btn-save-person"
                  type="submit"
                  className="btn-primary"
                  style={{ gap: '6px', marginTop: '4px' }}
                >
                  <Plus size={16} />
                  <span>{t('debtPlanner.savePerson')}</span>
                </button>
              </form>

              {/* People List */}
              <div>
                <div style={{ fontWeight: 700, fontSize: '14px', marginBottom: '12px', color: 'var(--ink)' }}>
                  {t('debtPlanner.tabPeople')}
                </div>

                {(state.meta.people || []).length === 0 ? (
                  <div
                    id="people-empty-hint"
                    style={{ textAlign: 'center', padding: '24px', color: 'var(--ink-3)', fontSize: '13px' }}
                  >
                    {t('debtPlanner.noPeople')}
                  </div>
                ) : (
                  <div id="people-list" style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
                    {(state.meta.people || []).map(p => {
                      const isOwed = p.initial >= 0;
                      const absAmt = Math.abs(p.initial);
                      return (
                        <div
                          key={p.id}
                          className="card person-item-card"
                          style={{
                            display: 'flex',
                            justifyContent: 'space-between',
                            alignItems: 'center',
                            padding: '12px 16px',
                            background: 'var(--surface-2)',
                            borderRadius: 'var(--radius-s)',
                          }}
                        >
                          <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                            <div
                              style={{
                                width: '34px',
                                height: '34px',
                                borderRadius: '50%',
                                background: isOwed ? 'rgba(52, 183, 143, 0.15)' : 'rgba(239, 68, 68, 0.15)',
                                color: isOwed ? 'var(--accent)' : 'var(--expense-ink)',
                                display: 'flex',
                                alignItems: 'center',
                                justifyContent: 'center',
                                fontWeight: 700,
                              }}
                            >
                              <Users size={16} />
                            </div>
                            <div>
                              <div style={{ fontWeight: 700, fontSize: '14px', color: 'var(--ink)' }}>
                                {p.name}
                              </div>
                              <div style={{ fontSize: '11px', color: 'var(--ink-3)', marginTop: '2px' }}>
                                <span
                                  className={isOwed ? 'badge badge-income' : 'badge badge-expense'}
                                  style={{ fontSize: '10.5px', padding: '2px 6px' }}
                                >
                                  {isOwed ? t('debtPlanner.creditBadge') : t('debtPlanner.debtBadge')}
                                </span>
                              </div>
                            </div>
                          </div>

                          <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                            <span
                              className="num"
                              style={{
                                fontWeight: 700,
                                fontSize: '14px',
                                color: isOwed ? 'var(--accent)' : 'var(--expense-ink)',
                              }}
                            >
                              {formatCurrency(absAmt, curCurrency, false, isFa)}
                            </span>

                            <button
                              id={`btn-delete-person-${p.id}`}
                              type="button"
                              onClick={() => {
                                if (window.confirm(t('debtPlanner.confirmDeletePerson'))) {
                                  deletePerson(p.id);
                                }
                              }}
                              className="nav-btn"
                              aria-label={t('debtPlanner.deletePerson')}
                              title={t('debtPlanner.deletePerson')}
                              style={{ color: 'var(--expense-ink)', padding: '4px' }}
                            >
                              <Trash2 size={16} />
                            </button>
                          </div>
                        </div>
                      );
                    })}
                  </div>
                )}
              </div>
            </>
          )}
        </div>

        <div className="modal-footer">
          <button
            onClick={closeModal}
            className="btn-primary"
            style={{ width: '100%' }}
            aria-label={t('debtPlanner.understood')}
          >
            {t('debtPlanner.understood')}
          </button>
        </div>
      </div>
    </div>
  );
};
