import React, { useState, useEffect } from 'react';
import { useApp } from '../../context/AppContext';
import { formatCurrency } from '../../utils/financial';
import { toPersianDigits, formatDisplayDate } from '../../utils/jalali';
import { t } from '../../i18n';
import { X, Target, Plus, Trash2, PiggyBank, Calendar, AlertCircle, CheckCircle2 } from 'lucide-react';

export const GoalsModal: React.FC = () => {
  const { state, closeModal, addGoal, deleteGoal, contributeToGoal } = useApp();
  const curCurrency = state.meta.settings.currency || 'IRT';
  const isJalali = state.meta.settings.calendar === 'jalali';
  const isFa = state.meta.settings.lang === 'fa';

  const [name, setName] = useState('');
  const [target, setTarget] = useState('');
  const [saved, setSaved] = useState('0');
  const [deadline, setDeadline] = useState('');
  const [color, setColor] = useState('#10B981');
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  // Deposit input per goal
  const [depositGoalId, setDepositGoalId] = useState<string | null>(null);
  const [depositAmount, setDepositAmount] = useState('');
  const [depositAccId, setDepositAccId] = useState(state.meta.accounts[0]?.id || '');
  const [depositError, setDepositError] = useState<string | null>(null);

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

  const handleAdd = (e: React.FormEvent) => {
    e.preventDefault();
    const trimmedName = name.trim();
    const numTarget = parseFloat(target.replace(/,/g, '')) || 0;
    const numSaved = parseFloat(saved.replace(/,/g, '')) || 0;

    if (!trimmedName) {
      setErrorMsg(t('goals.errorNameRequired'));
      return;
    }
    if (!(numTarget > 0)) {
      setErrorMsg(t('goals.errorTargetRequired'));
      return;
    }

    setErrorMsg(null);

    addGoal({
      name: trimmedName,
      target: Math.round(numTarget),
      saved: Math.max(0, Math.round(numSaved)),
      deadline: deadline || undefined,
      icon: 'Target',
      color,
    });

    setName('');
    setTarget('');
    setSaved('0');
    setDeadline('');
  };

  const handleContribute = (goalId: string) => {
    const amt = parseFloat(depositAmount.replace(/,/g, '')) || 0;
    if (!(amt > 0)) {
      setDepositError(t('goals.errorDepositRequired'));
      return;
    }

    const targetAccId = depositAccId || state.meta.accounts[0]?.id;
    if (!targetAccId) return;

    setDepositError(null);
    contributeToGoal(goalId, Math.round(amt), targetAccId);
    setDepositGoalId(null);
    setDepositAmount('');
  };

  const goals = state.meta.goals || [];

  return (
    <div
      className="modal-overlay"
      onClick={closeModal}
      role="dialog"
      aria-modal="true"
      aria-labelledby="goals-modal-title"
    >
      <div
        className="modal-sheet"
        style={{ maxWidth: '640px' }}
        onClick={e => e.stopPropagation()}
      >
        <div className="modal-header">
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <Target size={20} color="var(--accent)" />
            <div id="goals-modal-title" className="modal-title">
              {t('goals.title')}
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
          {/* Add Goal Form */}
          <form
            id="form-goal"
            onSubmit={handleAdd}
            className="card"
            style={{ padding: '16px', display: 'flex', flexDirection: 'column', gap: '12px' }}
          >
            <div style={{ fontWeight: 700, fontSize: '14px', color: 'var(--ink)' }}>
              + {t('goals.addGoal')}
            </div>

            {errorMsg && (
              <div
                id="goal-error-alert"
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
                id="goal-name"
                name="goal-name"
                type="text"
                aria-label={t('goals.goalName')}
                placeholder={t('goals.goalNamePlaceholder')}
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
                  htmlFor="goal-target"
                  style={{ fontSize: '12px', color: 'var(--ink-2)', marginBottom: '4px', display: 'block' }}
                >
                  {t('goals.targetAmount')}
                </label>
                <input
                  id="goal-target"
                  name="goal-target"
                  type="number"
                  dir="ltr"
                  aria-label={t('goals.targetAmount')}
                  placeholder={t('goals.targetPlaceholder')}
                  value={target}
                  onChange={e => {
                    setTarget(e.target.value);
                    setErrorMsg(null);
                  }}
                />
              </div>

              <div>
                <label
                  htmlFor="goal-saved"
                  style={{ fontSize: '12px', color: 'var(--ink-2)', marginBottom: '4px', display: 'block' }}
                >
                  {t('goals.savedAmount')}
                </label>
                <input
                  id="goal-saved"
                  name="goal-saved"
                  type="number"
                  dir="ltr"
                  aria-label={t('goals.savedAmount')}
                  placeholder={t('goals.savedPlaceholder')}
                  value={saved}
                  onChange={e => {
                    setSaved(e.target.value);
                    setErrorMsg(null);
                  }}
                />
              </div>
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px', alignItems: 'center' }}>
              <div>
                <label
                  htmlFor="goal-deadline"
                  style={{ fontSize: '12px', color: 'var(--ink-2)', marginBottom: '4px', display: 'block' }}
                >
                  {t('goals.deadline')}
                </label>
                <input
                  id="goal-deadline"
                  name="goal-deadline"
                  type="date"
                  dir="ltr"
                  aria-label={t('goals.deadline')}
                  value={deadline}
                  onChange={e => setDeadline(e.target.value)}
                />
              </div>

              <div>
                <label
                  style={{ fontSize: '12px', color: 'var(--ink-2)', marginBottom: '4px', display: 'block' }}
                >
                  {t('goals.colorLabel')}
                </label>
                <div style={{ display: 'flex', gap: '8px', paddingTop: '4px' }}>
                  {['#10B981', '#2563EB', '#7C3AED', '#EA580C', '#E11D48'].map(c => (
                    <button
                      key={c}
                      type="button"
                      onClick={() => setColor(c)}
                      aria-label={c}
                      style={{
                        width: '28px',
                        height: '28px',
                        borderRadius: '50%',
                        background: c,
                        border: color === c ? '2px solid var(--ink)' : '2px solid transparent',
                        cursor: 'pointer',
                      }}
                    />
                  ))}
                </div>
              </div>
            </div>

            <button
              id="btn-submit-goal"
              type="submit"
              className="btn-primary"
              style={{ gap: '6px', marginTop: '4px' }}
            >
              <Plus size={16} />
              <span>{t('goals.saveGoal')}</span>
            </button>
          </form>

          {/* Goals List */}
          <div>
            <div style={{ fontWeight: 700, fontSize: '14px', marginBottom: '12px', color: 'var(--ink)' }}>
              {t('goals.activeGoals')}
            </div>

            {goals.length === 0 ? (
              <div
                id="goals-empty-hint"
                style={{ textAlign: 'center', padding: '24px', color: 'var(--ink-3)', fontSize: '13px' }}
              >
                {t('goals.emptyGoals')}
              </div>
            ) : (
              <div id="goals-list" style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
                {goals.map(goal => {
                  const percent = Math.min(100, Math.round((goal.saved / goal.target) * 100));
                  const remaining = Math.max(0, goal.target - goal.saved);
                  const isContributing = depositGoalId === goal.id;
                  const isReached = goal.saved >= goal.target;
                  const formattedPercent = isFa ? toPersianDigits(percent) : String(percent);

                  return (
                    <div
                      key={goal.id}
                      className="card goal-item-card"
                      style={{ padding: '16px', display: 'flex', flexDirection: 'column', gap: '12px' }}
                    >
                      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                          <div
                            style={{
                              width: '36px',
                              height: '36px',
                              borderRadius: '10px',
                              background: `${goal.color}20`,
                              color: goal.color,
                              display: 'flex',
                              alignItems: 'center',
                              justifyContent: 'center',
                              flexShrink: 0,
                            }}
                          >
                            <Target size={20} />
                          </div>
                          <div>
                            <div style={{ fontWeight: 700, fontSize: '15px', color: 'var(--ink)' }}>
                              {goal.name}
                            </div>
                            {goal.deadline && (
                              <div
                                style={{
                                  fontSize: '12px',
                                  color: 'var(--ink-3)',
                                  display: 'flex',
                                  alignItems: 'center',
                                  gap: '4px',
                                  marginTop: '2px',
                                }}
                              >
                                <Calendar size={13} />
                                <span>{t('goals.deadlinePrefix', { date: formatDisplayDate(goal.deadline, isJalali, isFa) })}</span>
                              </div>
                            )}
                          </div>
                        </div>

                        <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                          {isReached && (
                            <span
                              id={`badge-goal-reached-${goal.id}`}
                              className="badge badge-income"
                              style={{ fontSize: '11px', display: 'flex', alignItems: 'center', gap: '4px' }}
                            >
                              <CheckCircle2 size={13} />
                              <span>{t('goals.goalReached')}</span>
                            </span>
                          )}
                          <button
                            id={`btn-delete-goal-${goal.id}`}
                            type="button"
                            onClick={e => {
                              e.stopPropagation();
                              if (window.confirm(t('goals.confirmDelete'))) {
                                deleteGoal(goal.id);
                              }
                            }}
                            className="nav-btn"
                            aria-label={t('goals.deleteGoal')}
                            title={t('goals.deleteGoal')}
                            style={{ color: 'var(--expense-ink)', padding: '4px' }}
                          >
                            <Trash2 size={16} />
                          </button>
                        </div>
                      </div>

                      {/* Progress Bar */}
                      <div>
                        <div
                          style={{
                            display: 'flex',
                            justifyContent: 'space-between',
                            fontSize: '12px',
                            marginBottom: '4px',
                            color: 'var(--ink-2)',
                          }}
                        >
                          <span className="goal-progress-text">
                            {t('goals.progressLabel', {
                              saved: formatCurrency(goal.saved, curCurrency, false, isFa),
                              total: formatCurrency(goal.target, curCurrency, false, isFa),
                            })}
                          </span>
                          <span className="num" style={{ fontWeight: 700, color: goal.color }}>
                            {isFa ? `${formattedPercent}٪` : `${formattedPercent}%`}
                          </span>
                        </div>
                        <div className="progress-track" style={{ margin: 0, height: '8px' }}>
                          <div
                            className="progress-fill"
                            style={{ width: `${percent}%`, background: goal.color }}
                          />
                        </div>
                      </div>

                      {/* Deposit Box */}
                      {isContributing ? (
                        <div
                          id={`deposit-drawer-${goal.id}`}
                          style={{
                            background: 'var(--surface-2)',
                            padding: '12px',
                            borderRadius: 'var(--radius-s)',
                            display: 'flex',
                            flexDirection: 'column',
                            gap: '10px',
                          }}
                        >
                          <div style={{ fontWeight: 600, fontSize: '13px', color: 'var(--ink)' }}>
                            {t('goals.depositTitle')}
                          </div>

                          {depositError && (
                            <div
                              id={`deposit-error-alert-${goal.id}`}
                              role="alert"
                              style={{
                                display: 'flex',
                                alignItems: 'center',
                                gap: '6px',
                                padding: '6px 10px',
                                borderRadius: '6px',
                                background: 'var(--expense-soft)',
                                color: 'var(--expense-ink)',
                                fontSize: '12px',
                                fontWeight: 600,
                              }}
                            >
                              <AlertCircle size={14} />
                              <span>{depositError}</span>
                            </div>
                          )}

                          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '8px' }}>
                            <input
                              id={`input-deposit-${goal.id}`}
                              type="number"
                              dir="ltr"
                              placeholder={t('goals.depositAmount')}
                              aria-label={t('goals.depositAmount')}
                              value={depositAmount}
                              onChange={e => {
                                setDepositAmount(e.target.value);
                                setDepositError(null);
                              }}
                              autoFocus
                            />
                            <select
                              id={`select-deposit-acc-${goal.id}`}
                              value={depositAccId}
                              onChange={e => setDepositAccId(e.target.value)}
                              aria-label={t('goals.depositAccount')}
                            >
                              {state.meta.accounts.map(a => (
                                <option key={a.id} value={a.id}>
                                  {a.name}
                                </option>
                              ))}
                            </select>
                          </div>
                          <div style={{ display: 'flex', gap: '8px' }}>
                            <button
                              id={`btn-confirm-deposit-${goal.id}`}
                              type="button"
                              onClick={() => handleContribute(goal.id)}
                              className="btn-primary"
                              style={{ padding: '8px 14px', fontSize: '13px' }}
                            >
                              {t('goals.btnConfirmDeposit')}
                            </button>
                            <button
                              id={`btn-cancel-deposit-${goal.id}`}
                              type="button"
                              onClick={() => {
                                setDepositGoalId(null);
                                setDepositError(null);
                              }}
                              className="btn-secondary"
                              style={{ padding: '8px 14px', fontSize: '13px' }}
                            >
                              {t('common.cancel')}
                            </button>
                          </div>
                        </div>
                      ) : (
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
                            <span style={{ color: 'var(--ink-3)' }}>
                              {t('goals.remainingPrefix', {
                                remaining: formatCurrency(remaining, curCurrency, false, isFa),
                              })}
                            </span>
                          </div>

                          <button
                            id={`btn-contribute-goal-${goal.id}`}
                            type="button"
                            onClick={() => {
                              setDepositGoalId(goal.id);
                              setDepositAmount('');
                              setDepositError(null);
                            }}
                            className="btn-primary"
                            style={{ padding: '6px 14px', fontSize: '12px', gap: '4px' }}
                          >
                            <PiggyBank size={15} />
                            <span>{t('goals.btnDeposit')}</span>
                          </button>
                        </div>
                      )}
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
