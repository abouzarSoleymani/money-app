import React, { useState } from 'react';
import { useApp } from '../../context/AppContext';
import { formatCurrency } from '../../utils/financial';
import { t } from '../../i18n';
import { X, CreditCard, Plus, Trash2, AlertCircle } from 'lucide-react';
import type { AccountType, AccountItem } from '../../types';

export const AccountsModal: React.FC = () => {
  const { state, closeModal, addAccount, deleteAccount, updateAccount, accountBalances } = useApp();
  const [name, setName] = useState('');
  const [type, setType] = useState<AccountType>('bank');
  const [initial, setInitial] = useState('');
  const [currency, setCurrency] = useState(state.meta.settings.currency || 'IRT');
  const [errorMsg, setErrorMsg] = useState<string | null>(null);
  const [editingAccount, setEditingAccount] = useState<AccountItem | null>(null);

  const isFa = state.meta.settings.lang === 'fa';

  const accountTypeColors: Record<AccountType, string> = {
    bank: '#2563eb',
    card: '#8b5cf6',
    cash: '#10b981',
    savings: '#f59e0b',
    invest: '#06b6d4',
  };

  const getAccountTypeLabel = (accType: AccountType): string => {
    switch (accType) {
      case 'bank': return t('settings.typeBank');
      case 'card': return t('settings.typeCard');
      case 'cash': return t('settings.typeCash');
      case 'savings': return t('settings.typeSavings');
      case 'invest': return t('settings.typeInvest');
      default: return accType;
    }
  };

  const handleStartEdit = (acc: AccountItem) => {
    setEditingAccount(acc);
    setName(acc.name);
    setType(acc.type);
    setCurrency(acc.currency || state.meta.settings.currency);
    setInitial(String(acc.initial || 0));
    setErrorMsg(null);
  };

  const handleCancelEdit = () => {
    setEditingAccount(null);
    setName('');
    setType('bank');
    setInitial('');
    setErrorMsg(null);
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const trimmedName = name.trim();
    if (!trimmedName) {
      setErrorMsg(t('settings.errorAccountNameRequired'));
      return;
    }

    // Check duplicate name
    const isDuplicate = state.meta.accounts.some(
      a => a.name.toLowerCase() === trimmedName.toLowerCase() && a.id !== editingAccount?.id
    );
    if (isDuplicate) {
      setErrorMsg(t('settings.errorAccountNameDuplicate'));
      return;
    }

    setErrorMsg(null);
    const numInit = Math.round(parseFloat(initial.replace(/,/g, ''))) || 0;

    if (editingAccount) {
      updateAccount({
        ...editingAccount,
        name: trimmedName,
        type,
        initial: numInit,
        currency,
        color: accountTypeColors[type] || '#2563eb',
      });
      handleCancelEdit();
    } else {
      addAccount({
        name: trimmedName,
        type,
        initial: numInit,
        currency,
        color: accountTypeColors[type] || '#2563eb',
      });
      setName('');
      setInitial('');
    }
  };

  return (
    <div className="modal-overlay" onClick={closeModal} role="dialog" aria-modal="true" aria-labelledby="accounts-modal-title">
      <div className="modal-sheet" style={{ maxWidth: '600px' }} onClick={e => e.stopPropagation()}>
        <div className="modal-header">
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <CreditCard size={20} color="var(--accent)" />
            <div id="accounts-modal-title" className="modal-title">{t('settings.accountsTitle')}</div>
          </div>
          <button onClick={closeModal} className="nav-btn" aria-label={t('common.close')} title={t('common.close')}>
            <X size={20} />
          </button>
        </div>

        <div className="modal-body" style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
          {/* Add / Edit Account Form (FRM-002) */}
          <form
            id="form-add-account"
            onSubmit={handleSubmit}
            className="card"
            style={{ padding: '16px', display: 'flex', flexDirection: 'column', gap: '10px' }}
          >
            <div style={{ fontWeight: 700, fontSize: '14px', color: 'var(--ink)' }}>
              {editingAccount ? t('settings.editAccount') : `+ ${t('settings.addAccount')}`}
            </div>

            {errorMsg && (
              <div
                id="account-error-alert"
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
                id="ae-name"
                name="ae-name"
                type="text"
                placeholder={t('settings.accountNamePlaceholder')}
                value={name}
                onChange={e => {
                  setErrorMsg(null);
                  setName(e.target.value);
                }}
              />
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
              <select
                id="ae-type"
                name="ae-type"
                value={type}
                onChange={e => setType(e.target.value as AccountType)}
              >
                <option value="bank">{t('settings.typeBank')}</option>
                <option value="card">{t('settings.typeCard')}</option>
                <option value="cash">{t('settings.typeCash')}</option>
                <option value="savings">{t('settings.typeSavings')}</option>
                <option value="invest">{t('settings.typeInvest')}</option>
              </select>

              <select
                id="ae-currency"
                name="ae-currency"
                value={currency}
                onChange={e => setCurrency(e.target.value)}
              >
                <option value="IRT">{t('settings.curToman')}</option>
                <option value="USD">{t('settings.curUsd')}</option>
                <option value="EUR">{t('settings.curEur')}</option>
              </select>
            </div>

            <div>
              <input
                id="ae-initial"
                name="ae-initial"
                type="number"
                dir="ltr"
                placeholder={t('settings.initialBalance')}
                value={initial}
                onChange={e => setInitial(e.target.value)}
              />
            </div>

            <div style={{ display: 'flex', gap: '8px' }}>
              <button
                id="btn-submit-account"
                type="submit"
                className="btn-primary"
                style={{ flex: 1, gap: '6px' }}
              >
                <Plus size={16} />
                <span>{editingAccount ? t('common.save') : t('settings.saveAccount')}</span>
              </button>
              {editingAccount && (
                <button
                  type="button"
                  className="chip"
                  onClick={handleCancelEdit}
                >
                  {t('common.cancel')}
                </button>
              )}
            </div>
          </form>

          {/* Accounts List */}
          <div id="accounts-list" style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
            {state.meta.accounts.map(acc => {
              const bal = accountBalances[acc.id] || 0;
              return (
                <div
                  key={acc.id}
                  className="account-item-row"
                  style={{
                    display: 'flex',
                    justifyContent: 'space-between',
                    alignItems: 'center',
                    background: 'var(--surface-2)',
                    padding: '12px 16px',
                    borderRadius: '12px',
                  }}
                >
                  <div
                    onClick={() => handleStartEdit(acc)}
                    style={{ display: 'flex', alignItems: 'center', gap: '10px', cursor: 'pointer', flex: 1 }}
                  >
                    <div style={{ width: '12px', height: '12px', borderRadius: '50%', background: acc.color || '#2563eb' }} />
                    <div>
                      <div style={{ fontWeight: 700, fontSize: '14px', color: 'var(--ink)' }}>{acc.name}</div>
                      <div style={{ fontSize: '11px', color: 'var(--ink-3)', marginTop: '2px' }}>
                        {getAccountTypeLabel(acc.type)}
                      </div>
                    </div>
                  </div>

                  <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                    <span className="num" style={{ fontWeight: 700, fontSize: '14px', color: bal >= 0 ? 'var(--ink)' : 'var(--expense-ink)' }}>
                      {formatCurrency(bal, acc.currency || state.meta.settings.currency, true, isFa)}
                    </span>
                    <button
                      type="button"
                      onClick={() => {
                        if (window.confirm(t('settings.confirmDeleteAccount'))) {
                          deleteAccount(acc.id);
                        }
                      }}
                      className="nav-btn"
                      aria-label={t('settings.deleteAccount')}
                      title={t('settings.deleteAccount')}
                      style={{ color: 'var(--expense-ink)' }}
                    >
                      <Trash2 size={16} />
                    </button>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      </div>
    </div>
  );
};
