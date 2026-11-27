import React, { useState } from 'react';
import { useApp } from '../../context/AppContext';
import { formatCurrency } from '../../utils/financial';
import { toPersianDigits } from '../../utils/jalali';
import { X, Clock, CheckCircle2, SkipForward, Plus, Trash2, Edit2 } from 'lucide-react';
import type { RecurringRule } from '../../types';

export const BillsModal: React.FC = () => {
  const { state, closeModal, addRecurring, deleteRecurring, confirmRecurring, skipRecurring } = useApp();
  const curCurrency = state.meta.settings.currency;

  const [showAddForm, setShowAddForm] = useState(false);
  const [amount, setAmount] = useState('');
  const [catId, setCatId] = useState(state.meta.categories[0]?.id || '');
  const [accId, setAccId] = useState(state.meta.accounts[0]?.id || '');
  const [day, setDay] = useState('1');
  const [leadDays] = useState<'0' | '1' | '3'>('3');

  // Custom pay amount state
  const [editingRuleId, setEditingRuleId] = useState<string | null>(null);
  const [customPayAmount, setCustomPayAmount] = useState('');

  const handleAdd = (e: React.FormEvent) => {
    e.preventDefault();
    const numAmt = parseFloat(amount.replace(/,/g, '')) || 0;
    const numDay = parseInt(day, 10) || 1;
    if (!(numAmt > 0)) {
      alert('لطفاً مبلغ قبض را وارد کنید.');
      return;
    }

    addRecurring({
      type: 'expense',
      amount: numAmt,
      catId,
      accId,
      freq: 'monthly',
      day: numDay,
      leadDays: parseInt(leadDays, 10) as any,
      confirmBefore: true,
      paused: false,
      last: ''
    });

    setShowAddForm(false);
    setAmount('');
  };

  const handleConfirmPay = (rule: RecurringRule) => {
    const customAmt = editingRuleId === rule.id ? parseFloat(customPayAmount.replace(/,/g, '')) : undefined;
    confirmRecurring(rule, customAmt);
    setEditingRuleId(null);
    setCustomPayAmount('');
    alert('پرداخت قبض با موفقیت به عنوان تراکنش ثبت شد.');
  };

  return (
    <div className="modal-overlay" onClick={closeModal}>
      <div className="modal-sheet" style={{ maxWidth: '640px' }} onClick={e => e.stopPropagation()}>
        <div className="modal-header">
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <Clock size={20} color="var(--accent)" />
            <div className="modal-title">قبوض و هزینه‌های دوره‌ای</div>
          </div>
          <button onClick={closeModal} className="nav-btn">
            <X size={20} />
          </button>
        </div>

        <div className="modal-body" style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <div style={{ fontSize: '13px', color: 'var(--ink-2)' }}>
              یادآوری و ثبت آسان قبوض ماهانه، اجاره، اشتراک‌ها و اینترنت
            </div>
            <button
              onClick={() => setShowAddForm(!showAddForm)}
              className="btn-primary"
              style={{ padding: '6px 12px', fontSize: '12px', gap: '4px' }}
            >
              <Plus size={15} />
              <span>{showAddForm ? 'بستن فرم' : 'افزودن قبض'}</span>
            </button>
          </div>

          {/* Add Form */}
          {showAddForm && (
            <form onSubmit={handleAdd} className="card" style={{ padding: '16px', display: 'flex', flexDirection: 'column', gap: '10px' }}>
              <div style={{ fontWeight: 700, fontSize: '14px' }}>+ تعریف قبض / پرداخت تکرارشونده</div>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
                <div>
                  <label style={{ fontSize: '12px', color: 'var(--ink-2)', marginBottom: '4px', display: 'block' }}>مبلغ قبض</label>
                  <input
                    type="number"
                    placeholder="مبلغ"
                    value={amount}
                    onChange={e => setAmount(e.target.value)}
                  />
                </div>
                <div>
                  <label style={{ fontSize: '12px', color: 'var(--ink-2)', marginBottom: '4px', display: 'block' }}>دسته‌بندی</label>
                  <select value={catId} onChange={e => setCatId(e.target.value)}>
                    {state.meta.categories.map(c => (
                      <option key={c.id} value={c.id}>{c.fa || c.name}</option>
                    ))}
                  </select>
                </div>
              </div>

              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
                <div>
                  <label style={{ fontSize: '12px', color: 'var(--ink-2)', marginBottom: '4px', display: 'block' }}>کسر از حساب</label>
                  <select value={accId} onChange={e => setAccId(e.target.value)}>
                    {state.meta.accounts.map(a => (
                      <option key={a.id} value={a.id}>{a.name}</option>
                    ))}
                  </select>
                </div>
                <div>
                  <label style={{ fontSize: '12px', color: 'var(--ink-2)', marginBottom: '4px', display: 'block' }}>روز سررسید در هر ماه</label>
                  <input
                    type="number"
                    min="1"
                    max="31"
                    value={day}
                    onChange={e => setDay(e.target.value)}
                  />
                </div>
              </div>

              <button type="submit" className="btn-primary" style={{ gap: '6px', marginTop: '4px' }}>
                <Plus size={16} />
                <span>ذخیره قانون تکرار</span>
              </button>
            </form>
          )}

          {/* Rules List */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
            {state.meta.recurring.map(rule => {
              const cat = state.meta.categories.find(c => c.id === rule.catId);
              const acc = state.meta.accounts.find(a => a.id === rule.accId);
              const isEditing = editingRuleId === rule.id;

              return (
                <div
                  key={rule.id}
                  className="card"
                  style={{
                    padding: '14px',
                    display: 'flex',
                    flexDirection: 'column',
                    gap: '10px'
                  }}
                >
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                    <div>
                      <div style={{ fontWeight: 700, fontSize: '15px' }}>
                        {cat?.fa || cat?.name || 'قبض تکرارشونده'}
                      </div>
                      <div style={{ fontSize: '12px', color: 'var(--ink-3)', marginTop: '2px' }}>
                        هر ماه روز {toPersianDigits(rule.day)} · پرداخت از {acc?.name}
                      </div>
                    </div>

                    <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                      <div className="num" style={{ fontSize: '17px', fontWeight: 700, color: 'var(--expense)' }}>
                        {formatCurrency(rule.amount, curCurrency)}
                      </div>
                      <button
                        onClick={() => deleteRecurring(rule.id)}
                        style={{ color: 'var(--expense)', padding: '4px' }}
                        title="حذف قبض"
                      >
                        <Trash2 size={16} />
                      </button>
                    </div>
                  </div>

                  {/* Actions Bar */}
                  <div style={{
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'space-between',
                    background: 'var(--surface-2)',
                    padding: '8px 12px',
                    borderRadius: 'var(--radius-s)',
                    gap: '8px'
                  }}>
                    {isEditing ? (
                      <div style={{ display: 'flex', gap: '8px', flex: 1, alignItems: 'center' }}>
                        <input
                          type="number"
                          placeholder="مبلغ جدید..."
                          value={customPayAmount}
                          onChange={e => setCustomPayAmount(e.target.value)}
                          style={{ padding: '6px', fontSize: '13px' }}
                          autoFocus
                        />
                        <button
                          onClick={() => handleConfirmPay(rule)}
                          className="btn-primary"
                          style={{ padding: '6px 12px', fontSize: '12px' }}
                        >
                          ثبت
                        </button>
                        <button
                          onClick={() => setEditingRuleId(null)}
                          className="btn-secondary"
                          style={{ padding: '6px 12px', fontSize: '12px' }}
                        >
                          لغو
                        </button>
                      </div>
                    ) : (
                      <>
                        <button
                          onClick={() => {
                            setEditingRuleId(rule.id);
                            setCustomPayAmount(String(rule.amount));
                          }}
                          style={{ fontSize: '12px', color: 'var(--ink-2)', display: 'flex', alignItems: 'center', gap: '4px' }}
                        >
                          <Edit2 size={13} />
                          <span>تغییر تعرفه</span>
                        </button>

                        <div style={{ display: 'flex', gap: '8px' }}>
                          <button
                            onClick={() => {
                              skipRecurring(rule);
                              alert('سررسید این قبض به نوبت بعد موکول شد.');
                            }}
                            className="btn-secondary"
                            style={{ padding: '6px 10px', fontSize: '12px', gap: '4px' }}
                          >
                            <SkipForward size={14} />
                            <span>رد کردن (Skip)</span>
                          </button>

                          <button
                            onClick={() => handleConfirmPay(rule)}
                            className="btn-primary"
                            style={{ padding: '6px 14px', fontSize: '12px', gap: '4px' }}
                          >
                            <CheckCircle2 size={15} />
                            <span>پرداخت شد</span>
                          </button>
                        </div>
                      </>
                    )}
                  </div>
                </div>
              );
            })}
          </div>
        </div>

        <div className="modal-footer">
          <button onClick={closeModal} className="btn-secondary" style={{ width: '100%' }}>
            بستن
          </button>
        </div>
      </div>
    </div>
  );
};
