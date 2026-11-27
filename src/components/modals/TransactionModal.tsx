import React, { useState, useEffect, useRef } from 'react';
import { useApp } from '../../context/AppContext';
import { formatCurrency } from '../../utils/financial';
import { todayISO, toPersianDigits } from '../../utils/jalali';
import { saveReceipt, getReceipt, deleteReceipt } from '../../utils/indexedDB';
import { t } from '../../i18n';
import {
  X,
  TrendingDown,
  TrendingUp,
  ArrowRightLeft,
  HandCoins,
  Camera,
  Layers,
  Repeat,
  Plus,
  Trash2,
  CheckCircle,
  Image as ImageIcon,
  AlertCircle,
} from 'lucide-react';
import type { TransactionType, DebtSubType, SplitItem } from '../../types';

export const TransactionModal: React.FC = () => {
  const {
    state,
    closeModal,
    addTransaction,
    updateTransaction,
    editingTx,
    convertCurrency,
    addRecurring,
  } = useApp();

  const isFa = state.meta.settings.lang === 'fa';

  const [type, setType] = useState<TransactionType>(editingTx?.type || 'expense');
  const [amountStr, setAmountStr] = useState<string>(
    editingTx?.amount ? Math.round(editingTx.amount).toLocaleString('en-US') : ''
  );
  const [date, setDate] = useState<string>(editingTx?.date || todayISO());
  const [note, setNote] = useState<string>(editingTx?.note || '');
  const [accId, setAccId] = useState<string>(
    editingTx?.accId || state.meta.accounts[0]?.id || ''
  );
  const [errorMessage, setErrorMessage] = useState<string | null>(null);

  // Category & Subcategory selection
  const [parentCatId, setParentCatId] = useState<string>(() => {
    if (editingTx?.catId) {
      const cat = state.meta.categories.find(c => c.id === editingTx.catId);
      return cat?.parent || editingTx.catId;
    }
    return 'food';
  });

  const [selectedSubCatId, setSelectedSubCatId] = useState<string>(() => {
    if (editingTx?.sub && editingTx.type !== 'debt') return editingTx.sub;
    if (editingTx?.catId) {
      const cat = state.meta.categories.find(c => c.id === editingTx.catId);
      if (cat?.parent) return cat.id;
    }
    return '';
  });

  // Transfer specific
  const [toId, setToId] = useState<string>(
    editingTx?.toId || state.meta.accounts[1]?.id || state.meta.accounts[0]?.id || ''
  );

  // Debt specific
  const [debtSub, setDebtSub] = useState<DebtSubType>(
    (editingTx?.sub as DebtSubType) || 'lent'
  );
  const [personId, setPersonId] = useState<string>(
    editingTx?.personId || state.meta.people[0]?.id || ''
  );

  // Split transaction
  const [isSplit, setIsSplit] = useState<boolean>(Boolean(editingTx?.split && editingTx.split.length > 0));
  const [splits, setSplits] = useState<SplitItem[]>(editingTx?.split || []);

  // Recurring switch
  const [makeRecurring, setMakeRecurring] = useState<boolean>(false);

  // Receipt attachment
  const [attId, setAttId] = useState<string | undefined>(editingTx?.attId);
  const [receiptPreview, setReceiptPreview] = useState<string | null>(null);
  const [isUploadingPhoto, setIsUploadingPhoto] = useState<boolean>(false);
  const fileInputRef = useRef<HTMLInputElement>(null);

  // Load existing receipt if editing
  useEffect(() => {
    if (editingTx?.attId) {
      getReceipt(editingTx.attId).then(data => {
        if (data) setReceiptPreview(data);
      });
    }
  }, [editingTx]);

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

  const rawAmount = Math.round(parseFloat(amountStr.replace(/,/g, '')) || 0);
  const sourceAcc = state.meta.accounts.find(a => a.id === accId);
  const targetAcc = state.meta.accounts.find(a => a.id === toId);

  // Auto calculate converted destination amount if currencies differ
  const convertedToAmount = (type === 'transfer' && sourceAcc && targetAcc && sourceAcc.currency !== targetAcc.currency)
    ? Math.round(convertCurrency(rawAmount, sourceAcc.currency, targetAcc.currency))
    : rawAmount;

  // Filter categories by type
  const mainCategories = state.meta.categories.filter(
    c => !c.parent && (type === 'income' ? c.type === 'income' : c.type === 'expense')
  );

  // Subcategories for selected parent
  const subCategories = state.meta.categories.filter(c => c.parent === parentCatId);

  // Handle amount formatting
  const handleAmountChange = (val: string) => {
    setErrorMessage(null);
    const clean = val.replace(/[^0-9]/g, '');
    if (!clean) {
      setAmountStr('');
      return;
    }
    const num = parseInt(clean, 10);
    setAmountStr(num.toLocaleString('en-US'));
  };

  const handleQuickAdd = (delta: number) => {
    setErrorMessage(null);
    const cur = parseFloat(amountStr.replace(/,/g, '')) || 0;
    const next = Math.round(cur + delta);
    setAmountStr(next.toLocaleString('en-US'));
  };

  // Photo receipt upload handler
  const handlePhotoUpload = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;

    try {
      setIsUploadingPhoto(true);
      const newAttId = await saveReceipt(file);
      setAttId(newAttId);
      const preview = await getReceipt(newAttId);
      setReceiptPreview(preview);
    } catch (err) {
      setErrorMessage((err as Error).message);
    } finally {
      setIsUploadingPhoto(false);
    }
  };

  const handleRemovePhoto = async () => {
    if (attId) {
      await deleteReceipt(attId);
      setAttId(undefined);
      setReceiptPreview(null);
    }
  };

  // Split transaction handlers
  const handleAddSplitRow = () => {
    setSplits(prev => [
      ...prev,
      { catId: mainCategories[0]?.id || 'other_exp', amount: 0, note: '' }
    ]);
  };

  const handleUpdateSplit = (idx: number, patch: Partial<SplitItem>) => {
    setSplits(prev => prev.map((s, i) => (i === idx ? { ...s, ...patch } : s)));
  };

  const handleRemoveSplit = (idx: number) => {
    setSplits(prev => prev.filter((_, i) => i !== idx));
  };

  const totalSplit = splits.reduce((sum, s) => sum + (Math.round(s.amount) || 0), 0);
  const remainingSplit = rawAmount - totalSplit;

  // Submit Handler
  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const cleanAmount = Math.round(rawAmount);

    if (!cleanAmount || cleanAmount <= 0 || isNaN(cleanAmount)) {
      setErrorMessage(t('transaction.errorAmount'));
      return;
    }
    if (!accId) {
      setErrorMessage(t('transaction.errorAccount'));
      return;
    }

    const finalCatId = selectedSubCatId || parentCatId;
    const finalSub = type === 'debt' ? debtSub : (selectedSubCatId || undefined);

    const txPayload = {
      type,
      amount: cleanAmount,
      date,
      note: note.trim(),
      accId,
      catId: (type === 'expense' || type === 'income') ? finalCatId : undefined,
      sub: finalSub,
      toId: type === 'transfer' ? toId : undefined,
      toAmount: type === 'transfer' ? convertedToAmount : undefined,
      personId: type === 'debt' ? personId : undefined,
      attId,
      split: isSplit && splits.length > 0 ? splits : undefined,
    };

    if (editingTx) {
      updateTransaction({ ...txPayload, id: editingTx.id });
    } else {
      addTransaction(txPayload);

      // Create recurring rule if switch is active
      if (makeRecurring && type !== 'debt') {
        const dayOfMonth = parseInt(date.split('-')[2], 10) || 1;
        addRecurring({
          type: type as any,
          amount: cleanAmount,
          accId,
          catId: finalCatId,
          toId: type === 'transfer' ? toId : undefined,
          freq: 'monthly',
          day: dayOfMonth,
          leadDays: 3,
          confirmBefore: true,
          paused: false,
          last: todayISO(),
        });
      }
    }

    closeModal();
  };

  return (
    <div className="modal-overlay" onClick={closeModal}>
      <div id="modal-tx" className="modal-sheet" style={{ maxWidth: '620px' }} onClick={e => e.stopPropagation()}>
        {/* Modal Header & Type Switcher */}
        <div className="modal-header" style={{ flexDirection: 'column', gap: '14px', alignItems: 'stretch' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <div className="modal-title" style={{ fontSize: '18px', fontWeight: 800 }}>
              {editingTx ? t('transaction.editTitle') : t('transaction.newTitle')}
            </div>
            <button onClick={closeModal} className="nav-btn" aria-label={t('common.cancel')}>
              <X size={20} />
            </button>
          </div>

          {/* 4 Tabs: Expense, Income, Transfer, Debt */}
          <div
            style={{
              display: 'grid',
              gridTemplateColumns: 'repeat(4, 1fr)',
              background: 'var(--surface-2)',
              borderRadius: 'var(--radius-s)',
              padding: '4px',
              gap: '4px',
            }}
          >
            {[
              { id: 'expense', label: t('transaction.expense'), icon: TrendingDown, color: 'var(--expense)' },
              { id: 'income', label: t('transaction.income'), icon: TrendingUp, color: 'var(--income)' },
              { id: 'transfer', label: t('transaction.transfer'), icon: ArrowRightLeft, color: 'var(--transfer)' },
              { id: 'debt', label: t('transaction.debt'), icon: HandCoins, color: 'var(--debt)' },
            ].map(tab => {
              const Icon = tab.icon;
              const isActive = type === tab.id;
              return (
                <button
                  key={tab.id}
                  type="button"
                  data-tx-type={tab.id}
                  onClick={() => {
                    setType(tab.id as any);
                    setErrorMessage(null);
                  }}
                  style={{
                    padding: '10px 0',
                    borderRadius: '10px',
                    fontSize: '13px',
                    fontWeight: isActive ? 700 : 500,
                    background: isActive ? tab.color : 'transparent',
                    color: isActive ? '#FFFFFF' : 'var(--ink-2)',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    gap: '6px',
                    transition: 'all 0.15s ease',
                  }}
                >
                  <Icon size={16} />
                  <span>{tab.label}</span>
                </button>
              );
            })}
          </div>
        </div>

        {/* Modal Body Form */}
        <form onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column', flex: 1, overflow: 'hidden' }}>
          <div className="modal-body" style={{ display: 'flex', flexDirection: 'column', gap: '18px', overflowY: 'auto' }}>
            {/* Accessible Inline Error Alert */}
            {errorMessage && (
              <div
                role="alert"
                id="tx-error-alert"
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  gap: '8px',
                  padding: '10px 14px',
                  borderRadius: '10px',
                  background: 'rgba(229, 83, 83, 0.12)',
                  color: 'var(--expense)',
                  fontSize: '13px',
                  fontWeight: 600,
                }}
              >
                <AlertCircle size={18} />
                <span>{errorMessage}</span>
              </div>
            )}

            {/* Amount Input with Live Formatting */}
            <div>
              <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '6px' }}>
                <label htmlFor="tx-amount" style={{ fontSize: '13px', fontWeight: 600, color: 'var(--ink-2)' }}>
                  {t('transaction.amount')} ({sourceAcc?.currency || state.meta.settings.currency})
                </label>
                {rawAmount > 0 && (
                  <span className="num" style={{ fontSize: '13px', color: 'var(--accent)', fontWeight: 600 }}>
                    {formatCurrency(rawAmount, sourceAcc?.currency || state.meta.settings.currency)}
                  </span>
                )}
              </div>

              <input
                id="tx-amount"
                type="text"
                placeholder="۰"
                value={amountStr}
                onChange={e => handleAmountChange(e.target.value)}
                autoFocus
                style={{ fontSize: '24px', fontWeight: 800, padding: '14px', textAlign: 'left', direction: 'ltr' }}
              />

              {/* Quick Amount Buttons */}
              <div style={{ display: 'flex', gap: '6px', marginTop: '8px', flexWrap: 'wrap' }}>
                {[100000, 500000, 1000000, 5000000].map(val => (
                  <button
                    key={val}
                    type="button"
                    onClick={() => handleQuickAdd(val)}
                    style={{
                      padding: '4px 10px',
                      background: 'var(--surface-2)',
                      borderRadius: '999px',
                      fontSize: '11px',
                      color: 'var(--ink-2)',
                      border: '1px solid var(--line)',
                    }}
                  >
                    + {isFa ? toPersianDigits((val / 1000).toLocaleString()) : (val / 1000).toLocaleString()} {t('transaction.thousand')}
                  </button>
                ))}
              </div>
            </div>

            {/* Categories & Subcategories (For Expense & Income) */}
            {(type === 'expense' || type === 'income') && !isSplit && (
              <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
                <label htmlFor="tx-category" style={{ fontSize: '13px', fontWeight: 600, color: 'var(--ink-2)' }}>
                  {t('transaction.mainAndSubCat')}
                </label>

                {/* Main Category Dropdown */}
                <select
                  id="tx-category"
                  value={parentCatId}
                  onChange={e => {
                    setParentCatId(e.target.value);
                    setSelectedSubCatId('');
                  }}
                >
                  {mainCategories.map(c => (
                    <option key={c.id} value={c.id}>
                      {isFa ? (c.fa || c.name) : (c.name || c.fa)}
                    </option>
                  ))}
                </select>

                {/* Subcategory Chips */}
                {subCategories.length > 0 && (
                  <div>
                    <div style={{ fontSize: '11px', color: 'var(--ink-3)', marginBottom: '6px' }}>
                      {t('transaction.subcategories')}
                    </div>
                    <div style={{ display: 'flex', gap: '6px', flexWrap: 'wrap' }}>
                      <button
                        type="button"
                        onClick={() => setSelectedSubCatId('')}
                        style={{
                          padding: '6px 12px',
                          borderRadius: '999px',
                          fontSize: '12px',
                          border: `1.5px solid ${!selectedSubCatId ? 'var(--accent)' : 'var(--line)'}`,
                          background: !selectedSubCatId ? 'var(--accent-soft)' : 'var(--surface-2)',
                          color: !selectedSubCatId ? 'var(--accent)' : 'var(--ink-2)',
                          fontWeight: !selectedSubCatId ? 700 : 500,
                        }}
                      >
                        {t('transaction.allParentCategory')}
                      </button>

                      {subCategories.map(sc => {
                        const isSubActive = selectedSubCatId === sc.id;
                        return (
                          <button
                            key={sc.id}
                            type="button"
                            onClick={() => setSelectedSubCatId(sc.id)}
                            style={{
                              padding: '6px 12px',
                              borderRadius: '999px',
                              fontSize: '12px',
                              border: `1.5px solid ${isSubActive ? 'var(--accent)' : 'var(--line)'}`,
                              background: isSubActive ? 'var(--accent-soft)' : 'var(--surface-2)',
                              color: isSubActive ? 'var(--accent)' : 'var(--ink-2)',
                              fontWeight: isSubActive ? 700 : 500,
                            }}
                          >
                            {isFa ? (sc.fa || sc.name) : (sc.name || sc.fa)}
                          </button>
                        );
                      })}
                    </div>
                  </div>
                )}
              </div>
            )}

            {/* Split Transactions Feature */}
            {type === 'expense' && (
              <div className="card" style={{ padding: '12px 14px', background: 'var(--surface-2)' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                    <Layers size={17} color="var(--accent)" />
                    <span style={{ fontSize: '13px', fontWeight: 600 }}>{t('transaction.splitExpense')}</span>
                  </div>
                  <input
                    type="checkbox"
                    checked={isSplit}
                    onChange={e => {
                      setIsSplit(e.target.checked);
                      if (e.target.checked && splits.length === 0) {
                        setSplits([
                          { catId: parentCatId, amount: Math.round(rawAmount / 2), note: '' },
                          { catId: mainCategories[1]?.id || 'other_exp', amount: Math.round(rawAmount / 2), note: '' }
                        ]);
                      }
                    }}
                    style={{ width: '18px', height: '18px' }}
                  />
                </div>

                {isSplit && (
                  <div style={{ display: 'flex', flexDirection: 'column', gap: '8px', marginTop: '12px' }}>
                    {splits.map((s, idx) => (
                      <div key={idx} style={{ display: 'flex', gap: '6px', alignItems: 'center' }}>
                        <select
                          value={s.catId}
                          onChange={e => handleUpdateSplit(idx, { catId: e.target.value })}
                          style={{ flex: 2, padding: '8px' }}
                        >
                          {mainCategories.map(c => (
                            <option key={c.id} value={c.id}>
                              {isFa ? (c.fa || c.name) : (c.name || c.fa)}
                            </option>
                          ))}
                        </select>
                        <input
                          type="number"
                          placeholder={t('transaction.amount')}
                          value={s.amount || ''}
                          onChange={e => handleUpdateSplit(idx, { amount: Math.round(parseFloat(e.target.value) || 0) })}
                          style={{ flex: 2, padding: '8px' }}
                        />
                        <button
                          type="button"
                          onClick={() => handleRemoveSplit(idx)}
                          style={{ color: 'var(--expense)', padding: '6px' }}
                          title={t('common.delete')}
                        >
                          <Trash2 size={16} />
                        </button>
                      </div>
                    ))}

                    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', fontSize: '12px', marginTop: '4px' }}>
                      <button
                        type="button"
                        onClick={handleAddSplitRow}
                        style={{ color: 'var(--accent)', fontWeight: 600, display: 'flex', alignItems: 'center', gap: '4px' }}
                      >
                        <Plus size={14} />
                        <span>{t('transaction.addSplitRow')}</span>
                      </button>
                      <span style={{ color: remainingSplit === 0 ? 'var(--income)' : 'var(--warn)', fontWeight: 600 }}>
                        {remainingSplit === 0
                          ? t('transaction.splitMatched')
                          : t('transaction.splitRemaining', { amount: formatCurrency(remainingSplit, sourceAcc?.currency) })}
                      </span>
                    </div>
                  </div>
                )}
              </div>
            )}

            {/* Debt Specific Fields */}
            {type === 'debt' && (
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
                <div>
                  <label style={{ fontSize: '13px', fontWeight: 600, color: 'var(--ink-2)', marginBottom: '6px', display: 'block' }}>
                    {t('transaction.debtType')}
                  </label>
                  <select value={debtSub} onChange={e => setDebtSub(e.target.value as any)}>
                    <option value="lent">{t('transaction.debtLent')}</option>
                    <option value="borrowed">{t('transaction.debtBorrowed')}</option>
                    <option value="received">{t('transaction.debtReceived')}</option>
                    <option value="paid">{t('transaction.debtPaid')}</option>
                  </select>
                </div>

                <div>
                  <label style={{ fontSize: '13px', fontWeight: 600, color: 'var(--ink-2)', marginBottom: '6px', display: 'block' }}>
                    {t('transaction.debtPerson')}
                  </label>
                  <select value={personId} onChange={e => setPersonId(e.target.value)}>
                    {state.meta.people.map(p => (
                      <option key={p.id} value={p.id}>{p.name}</option>
                    ))}
                  </select>
                </div>
              </div>
            )}

            {/* Accounts Selection */}
            <div style={{ display: 'grid', gridTemplateColumns: type === 'transfer' ? '1fr 1fr' : '1fr', gap: '10px' }}>
              <div>
                <label htmlFor="tx-account" style={{ fontSize: '13px', fontWeight: 600, color: 'var(--ink-2)', marginBottom: '6px', display: 'block' }}>
                  {type === 'transfer' ? t('transaction.sourceAccount') : t('transaction.bankAccount')}
                </label>
                <select id="tx-account" value={accId} onChange={e => setAccId(e.target.value)}>
                  {state.meta.accounts.map(a => (
                    <option key={a.id} value={a.id}>{a.name} ({a.currency})</option>
                  ))}
                </select>
              </div>

              {type === 'transfer' && (
                <div>
                  <label style={{ fontSize: '13px', fontWeight: 600, color: 'var(--ink-2)', marginBottom: '6px', display: 'block' }}>
                    {t('transaction.targetAccount')}
                  </label>
                  <select value={toId} onChange={e => setToId(e.target.value)}>
                    {state.meta.accounts.map(a => (
                      <option key={a.id} value={a.id}>{a.name} ({a.currency})</option>
                    ))}
                  </select>
                </div>
              )}
            </div>

            {/* Transfer Currency Conversion Notice */}
            {type === 'transfer' && sourceAcc && targetAcc && sourceAcc.currency !== targetAcc.currency && (
              <div
                style={{
                  background: 'var(--accent-soft)',
                  color: 'var(--accent)',
                  padding: '10px 14px',
                  borderRadius: 'var(--radius-s)',
                  fontSize: '13px',
                  display: 'flex',
                  justifyContent: 'space-between',
                  alignItems: 'center',
                }}
              >
                <span>{t('transaction.transferConversionNotice')}</span>
                <span className="num" style={{ fontWeight: 800 }}>
                  {formatCurrency(convertedToAmount, targetAcc.currency)}
                </span>
              </div>
            )}

            {/* Date & Note Inputs */}
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
              <div>
                <label htmlFor="tx-date" style={{ fontSize: '13px', fontWeight: 600, color: 'var(--ink-2)', marginBottom: '6px', display: 'block' }}>
                  {t('transaction.date')}
                </label>
                <input
                  id="tx-date"
                  type="date"
                  value={date}
                  onChange={e => setDate(e.target.value)}
                />
              </div>

              <div>
                <label htmlFor="tx-note" style={{ fontSize: '13px', fontWeight: 600, color: 'var(--ink-2)', marginBottom: '6px', display: 'block' }}>
                  {t('transaction.note')}
                </label>
                <input
                  id="tx-note"
                  type="text"
                  placeholder={t('transaction.optionalNotePlaceholder')}
                  value={note}
                  onChange={e => setNote(e.target.value)}
                />
              </div>
            </div>

            {/* Recurring Rule Switch (For new transactions) */}
            {!editingTx && type !== 'debt' && (
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <input
                  type="checkbox"
                  id="recurringSwitch"
                  checked={makeRecurring}
                  onChange={e => setMakeRecurring(e.target.checked)}
                  style={{ width: '18px', height: '18px' }}
                />
                <label htmlFor="recurringSwitch" style={{ fontSize: '13px', cursor: 'pointer', display: 'flex', alignItems: 'center', gap: '6px' }}>
                  <Repeat size={15} color="var(--accent)" />
                  <span>{t('transaction.makeRecurring')}</span>
                </label>
              </div>
            )}

            {/* Receipt Photo Attachment in IndexedDB */}
            <div className="card" style={{ padding: '12px 14px', background: 'var(--surface-2)' }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                  <Camera size={17} color="var(--accent)" />
                  <span style={{ fontSize: '13px', fontWeight: 600 }}>{t('transaction.receiptPhoto')}</span>
                </div>

                <button
                  type="button"
                  onClick={() => fileInputRef.current?.click()}
                  className="btn-secondary"
                  style={{ padding: '6px 12px', fontSize: '12px', gap: '4px' }}
                >
                  <ImageIcon size={14} />
                  <span>{isUploadingPhoto ? t('transaction.compressingPhoto') : receiptPreview ? t('transaction.changePhoto') : t('transaction.attachPhoto')}</span>
                </button>
                <input
                  ref={fileInputRef}
                  type="file"
                  accept="image/*"
                  style={{ display: 'none' }}
                  onChange={handlePhotoUpload}
                />
              </div>

              {receiptPreview && (
                <div style={{ marginTop: '10px', display: 'flex', alignItems: 'center', gap: '12px' }}>
                  <img
                    src={receiptPreview}
                    alt="Receipt preview"
                    style={{
                      width: '64px',
                      height: '64px',
                      objectFit: 'cover',
                      borderRadius: '8px',
                      border: '1px solid var(--line)',
                    }}
                  />
                  <div style={{ flex: 1, fontSize: '12px', color: 'var(--ink-2)' }}>
                    {t('transaction.receiptStoredNotice')}
                  </div>
                  <button
                    type="button"
                    onClick={handleRemovePhoto}
                    style={{ color: 'var(--expense)', padding: '6px' }}
                    title={t('transaction.removeReceipt')}
                  >
                    <Trash2 size={16} />
                  </button>
                </div>
              )}
            </div>
          </div>

          {/* Modal Footer */}
          <div className="modal-footer">
            <button id="tx-submit" type="submit" className="btn-primary" style={{ gap: '6px' }}>
              <CheckCircle size={18} />
              <span>{editingTx ? t('transaction.saveChanges') : t('transaction.submit')}</span>
            </button>
            <button id="tx-cancel" type="button" onClick={closeModal} className="btn-secondary">
              {t('common.cancel')}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};
