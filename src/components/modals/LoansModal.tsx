import React, { useState, useEffect } from 'react';
import { useApp } from '../../context/AppContext';
import { formatCurrency, loanImpliedRate } from '../../utils/financial';
import { toPersianDigits, todayISO } from '../../utils/jalali';
import { t } from '../../i18n';
import { X, Landmark, Plus, Trash2, CheckCircle2, Percent, AlertCircle } from 'lucide-react';

export const LoansModal: React.FC = () => {
  const { state, closeModal, addLoan, deleteLoan, payLoanInstallment } = useApp();
  const curCurrency = state.meta.settings.currency || 'IRT';
  const isFa = state.meta.settings.lang === 'fa';

  const [name, setName] = useState('');
  const [principal, setPrincipal] = useState('');
  const [payment, setPayment] = useState('');
  const [months, setMonths] = useState('');
  const [paid, setPaid] = useState('0');
  const [accId, setAccId] = useState(state.meta.accounts[0]?.id || '');
  const [makeRule, setMakeRule] = useState(true);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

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

  const numPrincipal = parseFloat(principal.replace(/,/g, '')) || 0;
  const numPayment = parseFloat(payment.replace(/,/g, '')) || 0;
  const numMonths = parseInt(months, 10) || 0;
  const numPaid = parseInt(paid, 10) || 0;

  // Live Implied APR calculation using Section 2.1 Bisection Method
  const liveApr = (numPrincipal > 0 && numPayment > 0 && numMonths > 0)
    ? loanImpliedRate(numPrincipal, numPayment, numMonths)
    : 0;

  const handleAdd = (e: React.FormEvent) => {
    e.preventDefault();
    const trimmedName = name.trim();
    if (!trimmedName) {
      setErrorMsg(t('loans.errorNameRequired'));
      return;
    }
    if (!(numPrincipal > 0)) {
      setErrorMsg(t('loans.errorPrincipalRequired'));
      return;
    }
    if (!(numPayment > 0)) {
      setErrorMsg(t('loans.errorPaymentRequired'));
      return;
    }
    if (!(numMonths > 0)) {
      setErrorMsg(t('loans.errorMonthsRequired'));
      return;
    }
    if (numPaid > numMonths) {
      setErrorMsg(t('loans.errorPaidExceedsMonths'));
      return;
    }

    setErrorMsg(null);

    addLoan({
      name: trimmedName,
      principal: Math.round(numPrincipal),
      payment: Math.round(numPayment),
      months: numMonths,
      paid: Math.min(numMonths, Math.max(0, numPaid)),
      next: todayISO(),
      accId: accId || state.meta.accounts[0]?.id || '',
      makeRule,
    });

    setName('');
    setPrincipal('');
    setPayment('');
    setMonths('');
    setPaid('0');
  };

  const loans = state.meta.loans || [];

  return (
    <div
      className="modal-overlay"
      onClick={closeModal}
      role="dialog"
      aria-modal="true"
      aria-labelledby="loans-modal-title"
    >
      <div
        className="modal-sheet"
        style={{ maxWidth: '640px' }}
        onClick={e => e.stopPropagation()}
      >
        <div className="modal-header">
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <Landmark size={20} color="var(--accent)" />
            <div id="loans-modal-title" className="modal-title">
              {t('loans.title')}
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

        <div className="modal-body" style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
          {/* Add Loan Form */}
          <form
            id="form-loan"
            onSubmit={handleAdd}
            className="card"
            style={{ padding: '16px', display: 'flex', flexDirection: 'column', gap: '12px' }}
          >
            <div style={{ fontWeight: 700, fontSize: '14px', color: 'var(--ink)' }}>
              + {t('loans.addLoan')}
            </div>

            {errorMsg && (
              <div
                id="loan-error-alert"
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
                <span>{errorMsg}</span>
              </div>
            )}

            <div>
              <input
                id="loan-name"
                name="loan-name"
                type="text"
                aria-label={t('loans.loanName')}
                placeholder={t('loans.loanNamePlaceholder')}
                value={name}
                onChange={e => {
                  setName(e.target.value);
                  setErrorMsg(null);
                }}
              />
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
              <div>
                <label
                  htmlFor="loan-principal"
                  style={{ fontSize: '12px', color: 'var(--ink-2)', marginBottom: '4px', display: 'block' }}
                >
                  {t('loans.principal')}
                </label>
                <input
                  id="loan-principal"
                  name="loan-principal"
                  type="number"
                  dir="ltr"
                  aria-label={t('loans.principal')}
                  placeholder={t('loans.principalPlaceholder')}
                  value={principal}
                  onChange={e => {
                    setPrincipal(e.target.value);
                    setErrorMsg(null);
                  }}
                />
              </div>

              <div>
                <label
                  htmlFor="loan-payment"
                  style={{ fontSize: '12px', color: 'var(--ink-2)', marginBottom: '4px', display: 'block' }}
                >
                  {t('loans.monthlyPayment')}
                </label>
                <input
                  id="loan-payment"
                  name="loan-payment"
                  type="number"
                  dir="ltr"
                  aria-label={t('loans.monthlyPayment')}
                  placeholder={t('loans.paymentPlaceholder')}
                  value={payment}
                  onChange={e => {
                    setPayment(e.target.value);
                    setErrorMsg(null);
                  }}
                />
              </div>
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
              <div>
                <label
                  htmlFor="loan-months"
                  style={{ fontSize: '12px', color: 'var(--ink-2)', marginBottom: '4px', display: 'block' }}
                >
                  {t('loans.totalMonths')}
                </label>
                <input
                  id="loan-months"
                  name="loan-months"
                  type="number"
                  dir="ltr"
                  aria-label={t('loans.totalMonths')}
                  placeholder={t('loans.monthsPlaceholder')}
                  value={months}
                  onChange={e => {
                    setMonths(e.target.value);
                    setErrorMsg(null);
                  }}
                />
              </div>

              <div>
                <label
                  htmlFor="loan-paid"
                  style={{ fontSize: '12px', color: 'var(--ink-2)', marginBottom: '4px', display: 'block' }}
                >
                  {t('loans.paidInstallments')}
                </label>
                <input
                  id="loan-paid"
                  name="loan-paid"
                  type="number"
                  dir="ltr"
                  aria-label={t('loans.paidInstallments')}
                  placeholder={t('loans.paidPlaceholder')}
                  value={paid}
                  onChange={e => {
                    setPaid(e.target.value);
                    setErrorMsg(null);
                  }}
                />
              </div>
            </div>

            {/* Implied APR Calculation banner */}
            {liveApr > 0 && (
              <div
                id="banner-implied-apr"
                style={{
                  background: 'var(--accent-soft)',
                  color: 'var(--accent)',
                  padding: '10px 14px',
                  borderRadius: 'var(--radius-s)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'space-between',
                  fontSize: '13px',
                }}
              >
                <div style={{ display: 'flex', alignItems: 'center', gap: '6px', fontWeight: 600 }}>
                  <Percent size={16} />
                  <span>{t('loans.impliedApr')}</span>
                </div>
                <span id="val-implied-apr" className="num" style={{ fontSize: '17px', fontWeight: 800 }}>
                  {isFa ? `${toPersianDigits(liveApr)}٪` : `${liveApr}%`}
                </span>
              </div>
            )}

            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px', alignItems: 'center' }}>
              <div>
                <label
                  htmlFor="loan-acc-select"
                  style={{ fontSize: '12px', color: 'var(--ink-2)', marginBottom: '4px', display: 'block' }}
                >
                  {t('loans.deductAccount')}
                </label>
                <select
                  id="loan-acc-select"
                  name="loan-acc-select"
                  value={accId}
                  onChange={e => setAccId(e.target.value)}
                  aria-label={t('loans.deductAccount')}
                >
                  {state.meta.accounts.map(a => (
                    <option key={a.id} value={a.id}>
                      {a.name}
                    </option>
                  ))}
                </select>
              </div>

              <div style={{ display: 'flex', alignItems: 'center', gap: '8px', paddingTop: '18px' }}>
                <input
                  type="checkbox"
                  id="makeRuleCheck"
                  checked={makeRule}
                  onChange={e => setMakeRule(e.target.checked)}
                  style={{ width: '18px', height: '18px', cursor: 'pointer' }}
                />
                <label htmlFor="makeRuleCheck" style={{ fontSize: '13px', cursor: 'pointer' }}>
                  {t('loans.autoBillReminder')}
                </label>
              </div>
            </div>

            <button
              id="btn-submit-loan"
              type="submit"
              className="btn-primary"
              style={{ gap: '6px', marginTop: '4px' }}
            >
              <Plus size={16} />
              <span>{t('loans.saveLoan')}</span>
            </button>
          </form>

          {/* Active Loans List */}
          <div>
            <div style={{ fontWeight: 700, fontSize: '14px', marginBottom: '12px', color: 'var(--ink)' }}>
              {t('loans.activeLoans')}
            </div>

            {loans.length === 0 ? (
              <div
                id="loans-empty-hint"
                style={{ textAlign: 'center', padding: '24px', color: 'var(--ink-3)', fontSize: '13px' }}
              >
                {t('loans.emptyLoans')}
              </div>
            ) : (
              <div id="loans-list" style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
                {loans.map(loan => {
                  const percent = Math.min(100, Math.round((loan.paid / loan.months) * 100));
                  const remainingMonths = Math.max(0, loan.months - loan.paid);
                  const remainingDebt = remainingMonths * loan.payment;
                  const impliedRate = loanImpliedRate(loan.principal, loan.payment, loan.months);
                  const formattedPaid = isFa ? toPersianDigits(loan.paid) : String(loan.paid);
                  const formattedMonths = isFa ? toPersianDigits(loan.months) : String(loan.months);
                  const formattedPercent = isFa ? toPersianDigits(percent) : String(percent);
                  const isSettled = remainingMonths === 0;

                  return (
                    <div
                      key={loan.id}
                      className="card loan-item-card"
                      style={{ padding: '16px', display: 'flex', flexDirection: 'column', gap: '12px' }}
                    >
                      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
                        <div>
                          <div style={{ fontWeight: 700, fontSize: '15px', color: 'var(--ink)' }}>
                            {loan.name}
                          </div>
                          <div style={{ fontSize: '12px', color: 'var(--ink-3)', marginTop: '2px' }}>
                            {t('loans.principalLabel')}: {formatCurrency(loan.principal, curCurrency, false, isFa)} · {t('loans.paymentLabel')}: {formatCurrency(loan.payment, curCurrency, false, isFa)}
                          </div>
                        </div>

                        <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                          {impliedRate > 0 && (
                            <span className="badge badge-accent" style={{ fontSize: '11px' }}>
                              {t('loans.interestRate', { rate: isFa ? toPersianDigits(impliedRate) : impliedRate })}
                            </span>
                          )}
                          <button
                            id={`btn-delete-loan-${loan.id}`}
                            type="button"
                            onClick={(e) => {
                              e.stopPropagation();
                              if (window.confirm(t('loans.confirmDelete'))) {
                                deleteLoan(loan.id);
                              }
                            }}
                            className="nav-btn"
                            aria-label={t('loans.deleteLoan')}
                            title={t('loans.deleteLoan')}
                            style={{ color: 'var(--expense-ink)', padding: '4px' }}
                          >
                            <Trash2 size={16} />
                          </button>
                        </div>
                      </div>

                      {/* Progress bar */}
                      <div>
                        <div
                          style={{
                            display: 'flex',
                            justifyContent: 'space-between',
                            fontSize: '12px',
                            color: 'var(--ink-2)',
                            marginBottom: '4px',
                          }}
                        >
                          <span className="loan-progress-text">
                            {t('loans.progressLabel', { paid: formattedPaid, total: formattedMonths })}
                          </span>
                          <span className="num">
                            {isFa ? `${formattedPercent}٪` : `${formattedPercent}%`}
                          </span>
                        </div>
                        <div className="progress-track" style={{ margin: 0, height: '8px' }}>
                          <div
                            className="progress-fill"
                            style={{ width: `${percent}%`, background: 'var(--accent)' }}
                          />
                        </div>
                      </div>

                      <div
                        style={{
                          display: 'flex',
                          justifyContent: 'space-between',
                          alignItems: 'center',
                          background: 'var(--surface-2)',
                          padding: '10px 14px',
                          borderRadius: 'var(--radius-s)',
                        }}
                      >
                        <div style={{ fontSize: '12px' }}>
                          <span style={{ color: 'var(--ink-3)' }}>{t('loans.remainingDebt')} </span>
                          <span
                            id={`loan-remaining-${loan.id}`}
                            className="num"
                            style={{ fontWeight: 700, color: isSettled ? 'var(--income)' : 'var(--expense)' }}
                          >
                            {formatCurrency(remainingDebt, curCurrency, false, isFa)}
                          </span>
                        </div>

                        {!isSettled ? (
                          <button
                            id={`btn-pay-installment-${loan.id}`}
                            type="button"
                            onClick={(e) => {
                              e.stopPropagation();
                              payLoanInstallment(loan.id);
                            }}
                            className="btn-primary"
                            style={{ padding: '6px 14px', fontSize: '12px', gap: '4px' }}
                          >
                            <CheckCircle2 size={15} />
                            <span>
                              {t('loans.payInstallment', { count: isFa ? toPersianDigits(loan.paid + 1) : loan.paid + 1 })}
                            </span>
                          </button>
                        ) : (
                          <span id={`badge-settled-${loan.id}`} className="badge badge-income" style={{ fontSize: '12px' }}>
                            {t('loans.fullySettled')}
                          </span>
                        )}
                      </div>
                    </div>
                  );
                })}
              </div>
            )}
          </div>
        </div>

        <div className="modal-footer">
          <button
            onClick={closeModal}
            className="btn-secondary"
            style={{ width: '100%' }}
            aria-label={t('common.close')}
          >
            {t('common.close')}
          </button>
        </div>
      </div>
    </div>
  );
};
