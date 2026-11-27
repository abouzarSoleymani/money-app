import React, { useState } from 'react';
import { useApp } from '../../context/AppContext';
import {
  X,
  Building2,
  CreditCard,
  Wallet,
  TrendingUp,
  PiggyBank,
  Plus,
  Minus,
  ChevronLeft
} from 'lucide-react';
import type { AccountType } from '../../types';
import { getCurrencyInfo } from '../../constants/currencies';
import { CurrencyDrawer } from './CurrencyDrawer';

export const NewAccountPanel: React.FC = () => {
  const { closeModal, addAccount, state } = useApp();

  const [name, setName] = useState('');
  const [type, setType] = useState<AccountType>('bank');
  const [currency, setCurrency] = useState(state.meta.settings.currency || 'IRT');
  const [balance, setBalance] = useState('0');
  const [isPositive, setIsPositive] = useState(true);
  const [noTotal, setNoTotal] = useState(false);
  const [color, setColor] = useState('#3b82f6');
  const [showCurrencyDrawer, setShowCurrencyDrawer] = useState(false);

  const curInfo = getCurrencyInfo(currency);

  const colors = [
    '#3b82f6', // blue
    '#f97316', // orange
    '#34b78f', // mint green
    '#d97706', // amber
    '#ec4899', // pink
    '#22c55e', // green
    '#a855f7', // purple
    '#f43f5e', // coral/red
    '#64748b', // slate
  ];

  const accountTypes: { id: AccountType; label: string; icon: React.FC<{ size?: number }> }[] = [
    { id: 'card', label: 'کارت اعتباری', icon: CreditCard },
    { id: 'bank', label: 'حساب بانکی', icon: Building2 },
    { id: 'cash', label: 'پول نقد', icon: Wallet },
    { id: 'invest', label: 'سرمایه‌گذاری', icon: TrendingUp },
    { id: 'savings', label: 'پس‌انداز', icon: PiggyBank },
  ];

  const currentTypeObj = accountTypes.find(t => t.id === type) || accountTypes[1];
  const IconComponent = currentTypeObj.icon;

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!name.trim()) {
      alert('لطفاً نام حساب را وارد کنید.');
      return;
    }

    const rawBal = parseFloat(balance.replace(/,/g, '')) || 0;
    const finalBal = isPositive ? rawBal : -rawBal;

    addAccount({
      name: name.trim(),
      type,
      initial: finalBal,
      currency,
      noTotal,
      color,
      icon: type
    });

    closeModal();
  };

  if (showCurrencyDrawer) {
    return (
      <CurrencyDrawer
        selectedCurrency={currency}
        onSelect={code => {
          setCurrency(code);
          setShowCurrencyDrawer(false);
        }}
        onClose={() => setShowCurrencyDrawer(false)}
      />
    );
  }

  return (
    <div className="panel-form-card" style={{ maxHeight: '88vh', overflowY: 'auto' }}>
      {/* Header */}
      <div className="panel-header">
        <div className="panel-title">حساب جدید</div>
        <button onClick={closeModal} className="panel-close-btn" title="بستن">
          <X size={18} />
        </button>
      </div>

      <form onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
        {/* Name and Icon preview */}
        <div style={{ display: 'flex', gap: '12px', alignItems: 'center' }}>
          <div style={{
            width: '46px',
            height: '46px',
            borderRadius: '12px',
            background: color,
            color: '#ffffff',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            flexShrink: 0,
            boxShadow: `0 4px 12px ${color}40`
          }}>
            <IconComponent size={24} />
          </div>

          <div style={{ flex: 1 }}>
            <label style={{ display: 'block', fontSize: '12px', color: 'var(--ink-2)', marginBottom: '4px' }}>
              نام
            </label>
            <input
              type="text"
              value={name}
              onChange={e => setName(e.target.value)}
              placeholder="مثلاً UBS"
              autoFocus
            />
          </div>
        </div>

        {/* Account Types (2 rows of chips matching Image 1) */}
        <div>
          <label style={{ display: 'block', fontSize: '13px', color: 'var(--ink-2)', marginBottom: '8px' }}>
            نوع حساب
          </label>
          <div style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
            {/* Row 1 */}
            <div style={{ display: 'flex', gap: '8px' }}>
              {accountTypes.slice(0, 3).map(t => {
                const Icon = t.icon;
                const isSelected = type === t.id;
                return (
                  <button
                    key={t.id}
                    type="button"
                    onClick={() => setType(t.id)}
                    className={`chip ${isSelected ? 'active' : ''}`}
                    style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '6px' }}
                  >
                    <Icon size={16} />
                    <span>{t.label}</span>
                  </button>
                );
              })}
            </div>

            {/* Row 2 */}
            <div style={{ display: 'flex', gap: '8px' }}>
              {accountTypes.slice(3, 5).map(t => {
                const Icon = t.icon;
                const isSelected = type === t.id;
                return (
                  <button
                    key={t.id}
                    type="button"
                    onClick={() => setType(t.id)}
                    className={`chip ${isSelected ? 'active' : ''}`}
                    style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '6px' }}
                  >
                    <Icon size={16} />
                    <span>{t.label}</span>
                  </button>
                );
              })}
            </div>
          </div>
        </div>

        {/* Account Currency */}
        <div>
          <label style={{ display: 'block', fontSize: '13px', color: 'var(--ink-2)', marginBottom: '6px' }}>
            واحد پول حساب
          </label>
          <div
            onClick={() => setShowCurrencyDrawer(true)}
            style={{
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              background: 'var(--surface-2)',
              border: '1px solid var(--line)',
              borderRadius: 'var(--radius-s)',
              padding: '12px 14px',
              cursor: 'pointer'
            }}
          >
            <span style={{ fontSize: '14px', fontWeight: 600 }}>
              {curInfo.nameFa} - {curInfo.code}
            </span>
            <ChevronLeft size={18} color="var(--ink-3)" />
          </div>
        </div>

        {/* Current Balance */}
        <div>
          <label style={{ display: 'block', fontSize: '13px', color: 'var(--ink-2)', marginBottom: '6px' }}>
            موجودی فعلی
          </label>
          <div style={{
            display: 'flex',
            alignItems: 'center',
            background: 'var(--surface-2)',
            border: '1px solid var(--line)',
            borderRadius: 'var(--radius-s)',
            padding: '4px',
            gap: '8px'
          }}>
            <button
              type="button"
              onClick={() => setIsPositive(!isPositive)}
              style={{
                width: '36px',
                height: '36px',
                borderRadius: '8px',
                background: isPositive ? 'var(--surface-3)' : 'var(--expense-soft)',
                color: isPositive ? 'var(--ink)' : 'var(--expense)',
                fontWeight: 700,
                fontSize: '18px'
              }}
              title="تغییر منفی/مثبت"
            >
              {isPositive ? <Plus size={18} /> : <Minus size={18} />}
            </button>

            <input
              type="number"
              value={balance}
              onChange={e => setBalance(e.target.value)}
              placeholder="۰"
              style={{
                border: 'none',
                background: 'transparent',
                padding: '8px',
                fontSize: '16px',
                fontWeight: 600,
                textAlign: 'left',
                direction: 'ltr',
                flex: 1
              }}
            />

            <span style={{
              fontSize: '13px',
              color: 'var(--ink-2)',
              paddingLeft: '12px',
              pointerEvents: 'none'
            }}>
              {curInfo.nameFa}
            </span>
          </div>

          <div style={{ fontSize: '11px', color: 'var(--ink-3)', marginTop: '6px', lineHeight: 1.5 }}>
            موجودی امروز این حساب؛ همان عددی که در اپ بانک یا کیف پولتان می‌بینید.
          </div>
        </div>

        {/* Exclude from Net Worth Toggle */}
        <div style={{
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          background: 'var(--surface-2)',
          border: '1px solid var(--line)',
          borderRadius: 'var(--radius-s)',
          padding: '12px 14px'
        }}>
          <div style={{ flex: 1, paddingLeft: '12px' }}>
            <div style={{ fontSize: '13px', fontWeight: 600, color: 'var(--ink)' }}>
              در موجودی کل حساب نشود
            </div>
            <div style={{ fontSize: '11px', color: 'var(--ink-3)', marginTop: '2px', lineHeight: 1.4 }}>
              برای حساب مشترک، پول امانی یا هر حسابی که نمی‌خواهید جمع شود. موجودی خودش جدا دیده می‌شود.
            </div>
          </div>

          {/* Toggle Switch */}
          <div
            onClick={() => setNoTotal(!noTotal)}
            style={{
              width: '44px',
              height: '24px',
              borderRadius: '999px',
              background: noTotal ? 'var(--accent)' : 'var(--surface-3)',
              position: 'relative',
              cursor: 'pointer',
              transition: 'background 0.2s',
              flexShrink: 0
            }}
          >
            <div style={{
              width: '18px',
              height: '18px',
              borderRadius: '50%',
              background: '#ffffff',
              position: 'absolute',
              top: '3px',
              left: noTotal ? '4px' : '22px',
              transition: 'left 0.2s',
              boxShadow: '0 1px 3px rgba(0,0,0,0.3)'
            }} />
          </div>
        </div>

        {/* Color Palette (9 colors matching Image 1) */}
        <div>
          <label style={{ display: 'block', fontSize: '13px', color: 'var(--ink-2)', marginBottom: '8px' }}>
            رنگ
          </label>
          <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap' }}>
            {colors.map(c => (
              <button
                key={c}
                type="button"
                onClick={() => setColor(c)}
                style={{
                  width: '28px',
                  height: '28px',
                  borderRadius: '50%',
                  background: c,
                  border: color === c ? '2.5px solid #ffffff' : 'none',
                  boxShadow: color === c ? '0 0 8px rgba(255,255,255,0.4)' : 'none'
                }}
              />
            ))}
          </div>
        </div>

        {/* Submit Button */}
        <button
          type="submit"
          className="btn-primary"
          style={{ marginTop: '8px' }}
        >
          ذخیره
        </button>
      </form>
    </div>
  );
};
