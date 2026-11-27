import React, { useState } from 'react';
import { useApp } from '../../context/AppContext';
import { X, Gem, ChevronLeft, AlertCircle } from 'lucide-react';
import type { AssetUnit } from '../../types';
import { getCurrencyInfo } from '../../constants/currencies';
import { CurrencyDrawer } from './CurrencyDrawer';
import { t } from '../../i18n';

export const NewAssetPanel: React.FC = () => {
  const { closeModal, addAsset, state } = useApp();

  const [name, setName] = useState('');
  const [unit, setUnit] = useState<AssetUnit>('g');
  const [customUnit, setCustomUnit] = useState('');
  const [qty, setQty] = useState('');
  const [currency, setCurrency] = useState(state.meta.settings.currency || 'IRT');
  const [unitPrice, setUnitPrice] = useState('');
  const [totalPrice, setTotalPrice] = useState('');
  const [color, setColor] = useState('#f59e0b');
  const [showCurrencyDrawer, setShowCurrencyDrawer] = useState(false);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const curInfo = getCurrencyInfo(currency);
  const isFa = state.meta.settings.lang === 'fa';

  const units: { id: AssetUnit; label: string }[] = [
    { id: 'g', label: t('assets.unitGram') },
    { id: 'mesghal', label: t('assets.unitMesghal') },
    { id: 'coin', label: t('assets.unitCoin') },
    { id: 'oz', label: t('assets.unitOunce') },
    { id: 'sqm', label: t('assets.unitSqm') },
    { id: 'pc', label: t('assets.unitPiece') },
    { id: 'custom', label: t('assets.unitCustom') },
  ];

  const currentUnitLabel = unit === 'custom' && customUnit ? customUnit : (units.find(u => u.id === unit)?.label || t('assets.unit'));

  // Real-time two-way calculation
  const handleUnitPriceChange = (val: string) => {
    setUnitPrice(val);
    setErrorMsg(null);
    const numPrice = parseFloat(val.replace(/,/g, ''));
    const numQty = parseFloat(qty);
    if (!isNaN(numPrice) && !isNaN(numQty) && numQty > 0) {
      setTotalPrice(Math.round(numPrice * numQty).toString());
    }
  };

  const handleTotalPriceChange = (val: string) => {
    setTotalPrice(val);
    setErrorMsg(null);
    const numTotal = parseFloat(val.replace(/,/g, ''));
    const numQty = parseFloat(qty);
    if (!isNaN(numTotal) && !isNaN(numQty) && numQty > 0) {
      setUnitPrice((Math.round((numTotal / numQty) * 100) / 100).toString());
    }
  };

  const handleQtyChange = (val: string) => {
    setQty(val);
    setErrorMsg(null);
    const numQty = parseFloat(val);
    const numPrice = parseFloat(unitPrice.replace(/,/g, ''));
    if (!isNaN(numQty) && !isNaN(numPrice) && numQty > 0) {
      setTotalPrice(Math.round(numPrice * numQty).toString());
    }
  };

  const colors = [
    '#f59e0b', // gold/amber
    '#34b78f', // mint green
    '#3b82f6', // blue
    '#8b5cf6', // purple
    '#ec4899', // pink
    '#ef4444', // red
    '#64748b', // slate
  ];

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const trimmedName = name.trim();
    if (!trimmedName) {
      setErrorMsg(t('assets.errorNameRequired'));
      return;
    }
    const numQty = parseFloat(qty);
    if (isNaN(numQty) || numQty <= 0) {
      setErrorMsg(t('assets.errorQtyRequired'));
      return;
    }

    const numPrice = parseFloat(unitPrice.replace(/,/g, '')) || (parseFloat(totalPrice.replace(/,/g, '')) / (numQty || 1));
    if (isNaN(numPrice) || numPrice <= 0) {
      setErrorMsg(t('assets.errorPriceRequired'));
      return;
    }

    addAsset({
      name: trimmedName,
      qty: numQty,
      unit,
      unitName: unit === 'custom' ? customUnit : undefined,
      price: Math.round(numPrice),
      cur: currency,
      color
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
    <div className="panel-form-card" data-testid="panel-new-asset">
      {/* Header */}
      <div className="panel-header">
        <div className="panel-title">{t('assets.addAsset')}</div>
        <button onClick={closeModal} className="panel-close-btn" title={t('common.close')}>
          <X size={18} />
        </button>
      </div>

      {errorMsg && (
        <div
          role="alert"
          style={{
            display: 'flex',
            alignItems: 'center',
            gap: '8px',
            background: 'rgba(239, 68, 68, 0.12)',
            color: 'var(--red)',
            padding: '10px 14px',
            borderRadius: 'var(--radius-s)',
            fontSize: '13px',
            marginBottom: '14px',
          }}
        >
          <AlertCircle size={16} />
          <span>{errorMsg}</span>
        </div>
      )}

      <form onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
        {/* Name with Gold Diamond Icon */}
        <div style={{ display: 'flex', gap: '10px', alignItems: 'center' }}>
          <div style={{
            width: '44px',
            height: '44px',
            borderRadius: '12px',
            background: 'var(--surface-2)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            color: color || '#f59e0b',
            border: '1px solid var(--line)',
            flexShrink: 0
          }}>
            <Gem size={24} />
          </div>

          <div style={{ flex: 1 }}>
            <input
              type="text"
              value={name}
              onChange={e => {
                setName(e.target.value);
                setErrorMsg(null);
              }}
              placeholder={t('assets.assetNamePlaceholder')}
              autoFocus
              data-testid="input-new-asset-name"
            />
          </div>
        </div>

        {/* Unit Chips */}
        <div>
          <label style={{ display: 'block', fontSize: '13px', color: 'var(--ink-2)', marginBottom: '8px' }}>
            {t('assets.unit')}
          </label>
          <div className="chip-row">
            {units.map(u => (
              <button
                key={u.id}
                type="button"
                onClick={() => setUnit(u.id)}
                className={`chip ${unit === u.id ? 'active' : ''}`}
              >
                {u.label}
              </button>
            ))}
          </div>

          {unit === 'custom' && (
            <input
              type="text"
              value={customUnit}
              onChange={e => setCustomUnit(e.target.value)}
              placeholder={t('assets.customUnitPlaceholder')}
              style={{ marginTop: '8px' }}
              data-testid="input-new-asset-custom-unit"
            />
          )}
        </div>

        {/* Quantity Field */}
        <div>
          <label style={{ display: 'block', fontSize: '13px', color: 'var(--ink-2)', marginBottom: '8px' }}>
            {t('assets.quantity')}
          </label>
          <div style={{ position: 'relative' }}>
            <input
              type="number"
              step="any"
              value={qty}
              onChange={e => handleQtyChange(e.target.value)}
              placeholder="0"
              style={{ paddingInlineEnd: '56px', direction: 'ltr', textAlign: 'start' }}
              data-testid="input-new-asset-qty"
            />
            <span style={{
              position: 'absolute',
              insetInlineEnd: '14px',
              top: '50%',
              transform: 'translateY(-50%)',
              fontSize: '13px',
              color: 'var(--ink-2)',
              pointerEvents: 'none'
            }}>
              {currentUnitLabel}
            </span>
          </div>
        </div>

        {/* Valuation Currency */}
        <div>
          <label style={{ display: 'block', fontSize: '13px', color: 'var(--ink-2)', marginBottom: '8px' }}>
            {t('assets.valuationCurrency')}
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
              {isFa ? curInfo.nameFa : curInfo.nameEn} - {curInfo.code}
            </span>
            <ChevronLeft size={18} color="var(--ink-3)" className="rtl-mirror" />
          </div>
        </div>

        {/* Unit Price Field */}
        <div>
          <label style={{ display: 'block', fontSize: '13px', color: 'var(--ink-2)', marginBottom: '8px' }}>
            {t('assets.unitPrice', { currency: isFa ? curInfo.nameFa : curInfo.code })}
          </label>
          <div style={{ position: 'relative' }}>
            <input
              type="number"
              value={unitPrice}
              onChange={e => handleUnitPriceChange(e.target.value)}
              placeholder="0"
              style={{ paddingInlineEnd: '56px', direction: 'ltr', textAlign: 'start' }}
              data-testid="input-new-asset-unit-price"
            />
            <span style={{
              position: 'absolute',
              insetInlineEnd: '14px',
              top: '50%',
              transform: 'translateY(-50%)',
              fontSize: '13px',
              color: 'var(--ink-2)',
              pointerEvents: 'none'
            }}>
              {isFa ? curInfo.nameFa : curInfo.code}
            </span>
          </div>
        </div>

        {/* Total Value Field */}
        <div>
          <label style={{ display: 'block', fontSize: '13px', color: 'var(--ink-2)', marginBottom: '8px' }}>
            {t('assets.totalPrice')}
          </label>
          <div style={{ position: 'relative' }}>
            <input
              type="number"
              value={totalPrice}
              onChange={e => handleTotalPriceChange(e.target.value)}
              placeholder="0"
              style={{ paddingInlineEnd: '56px', direction: 'ltr', textAlign: 'start' }}
              data-testid="input-new-asset-total-price"
            />
            <span style={{
              position: 'absolute',
              insetInlineEnd: '14px',
              top: '50%',
              transform: 'translateY(-50%)',
              fontSize: '13px',
              color: 'var(--ink-2)',
              pointerEvents: 'none'
            }}>
              {isFa ? curInfo.nameFa : curInfo.code}
            </span>
          </div>

          <div style={{ fontSize: '11px', color: 'var(--ink-3)', marginTop: '6px' }}>
            {t('assets.twoWayCalcHint')}
          </div>
        </div>

        {/* Color Picker */}
        <div>
          <label style={{ display: 'block', fontSize: '13px', color: 'var(--ink-2)', marginBottom: '8px' }}>
            {t('settings.color')}
          </label>
          <div style={{ display: 'flex', gap: '10px' }}>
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
          data-testid="btn-save-new-asset"
        >
          {t('common.save')}
        </button>
      </form>
    </div>
  );
};
