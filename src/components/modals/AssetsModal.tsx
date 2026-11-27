import React, { useState, useEffect } from 'react';
import { useApp } from '../../context/AppContext';
import { formatCurrency } from '../../utils/financial';
import { toPersianDigits } from '../../utils/jalali';
import { t } from '../../i18n';
import { X, Gem, Plus, Trash2, Edit2, AlertCircle } from 'lucide-react';
import type { AssetUnit, AssetItem } from '../../types';

export const AssetsModal: React.FC = () => {
  const { state, closeModal, addAsset, updateAsset, deleteAsset } = useApp();

  const [name, setName] = useState('');
  const [qty, setQty] = useState('');
  const [unit, setUnit] = useState<AssetUnit>('g');
  const [unitPrice, setUnitPrice] = useState('');
  const [totalPrice, setTotalPrice] = useState('');
  const [editingAsset, setEditingAsset] = useState<AssetItem | null>(null);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const curCurrency = state.meta.settings.currency || 'IRT';
  const isFa = state.meta.settings.lang === 'fa';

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

  const units: { id: AssetUnit; label: string }[] = [
    { id: 'g', label: t('assets.unitGram') },
    { id: 'mesghal', label: t('assets.unitMesghal') },
    { id: 'coin', label: t('assets.unitCoin') },
    { id: 'oz', label: t('assets.unitOunce') },
    { id: 'sqm', label: t('assets.unitSqm') },
    { id: 'pc', label: t('assets.unitPiece') },
    { id: 'custom', label: t('assets.unitCustom') },
  ];

  const handleQtyChange = (val: string) => {
    setQty(val);
    setErrorMsg(null);
    const numQty = parseFloat(val);
    const numPrice = parseFloat(unitPrice.replace(/,/g, ''));
    if (!isNaN(numQty) && !isNaN(numPrice) && numQty > 0) {
      setTotalPrice(Math.round(numPrice * numQty).toString());
    }
  };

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
      setUnitPrice(Math.round(numTotal / numQty).toString());
    }
  };

  const handleStartEdit = (asset: AssetItem) => {
    setEditingAsset(asset);
    setName(asset.name);
    setQty(String(asset.qty));
    setUnit(asset.unit);
    setUnitPrice(String(asset.price));
    setTotalPrice(String(Math.round(asset.qty * asset.price)));
    setErrorMsg(null);
  };

  const handleCancelEdit = () => {
    setEditingAsset(null);
    setName('');
    setQty('');
    setUnit('g');
    setUnitPrice('');
    setTotalPrice('');
    setErrorMsg(null);
  };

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

    const numPrice = Math.round(parseFloat(unitPrice.replace(/,/g, '')));
    if (isNaN(numPrice) || numPrice <= 0) {
      setErrorMsg(t('assets.errorPriceRequired'));
      return;
    }

    setErrorMsg(null);

    if (editingAsset) {
      updateAsset({
        ...editingAsset,
        name: trimmedName,
        qty: numQty,
        unit,
        price: numPrice,
        cur: curCurrency,
      });
      handleCancelEdit();
    } else {
      addAsset({
        name: trimmedName,
        qty: numQty,
        unit,
        price: numPrice,
        cur: curCurrency,
        color: '#f59e0b',
      });
      setName('');
      setQty('');
      setUnitPrice('');
      setTotalPrice('');
    }
  };

  const assets = state.meta.assets || [];
  const totalAssetsValue = Math.round(assets.reduce((sum, a) => sum + (a.qty * a.price), 0));
  const formattedCount = isFa ? toPersianDigits(assets.length) : String(assets.length);

  return (
    <div className="modal-overlay" onClick={closeModal} role="dialog" aria-modal="true" aria-labelledby="assets-modal-title">
      <div className="modal-sheet" style={{ maxWidth: '620px' }} onClick={e => e.stopPropagation()}>
        <div className="modal-header">
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <Gem size={20} color="var(--accent)" />
            <div id="assets-modal-title" className="modal-title">{t('assets.title')}</div>
          </div>
          <button onClick={closeModal} className="nav-btn" aria-label={t('common.close')} title={t('common.close')}>
            <X size={20} />
          </button>
        </div>

        <div className="modal-body" style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
          {/* Total Assets Value Banner */}
          <div
            id="assets-total-banner"
            style={{
              background: 'var(--surface-2)',
              padding: '16px',
              borderRadius: '12px',
              display: 'flex',
              justifyContent: 'space-between',
              alignItems: 'center',
            }}
          >
            <div>
              <div style={{ fontSize: '12px', color: 'var(--ink-2)', fontWeight: 600 }}>
                {t('assets.totalValue')}
              </div>
              <div id="total-assets-val" className="num" style={{ fontSize: '22px', fontWeight: 700, color: 'var(--accent)', marginTop: '2px' }}>
                {formatCurrency(totalAssetsValue, curCurrency, true, isFa)}
              </div>
            </div>
            <span id="badge-assets-count" className="badge badge-accent">
              {t('assets.itemsCount', { count: formattedCount })}
            </span>
          </div>

          {/* Add / Edit Asset Form */}
          <form
            id="form-asset"
            onSubmit={handleSubmit}
            className="card"
            style={{ padding: '16px', display: 'flex', flexDirection: 'column', gap: '12px' }}
          >
            <div style={{ fontWeight: 700, fontSize: '14px', color: 'var(--ink)' }}>
              {editingAsset ? t('assets.editAsset') : `+ ${t('assets.addAsset')}`}
            </div>

            {errorMsg && (
              <div
                id="asset-error-alert"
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
                id="ast-name"
                name="ast-name"
                type="text"
                aria-label={t('assets.assetName')}
                placeholder={t('assets.assetNamePlaceholder')}
                value={name}
                onChange={e => setName(e.target.value)}
              />
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
              <div>
                <input
                  id="ast-qty"
                  name="ast-qty"
                  type="number"
                  step="any"
                  dir="ltr"
                  aria-label={t('assets.quantity')}
                  placeholder={t('assets.quantity')}
                  value={qty}
                  onChange={e => handleQtyChange(e.target.value)}
                />
              </div>

              <div>
                <select
                  id="ast-unit"
                  name="ast-unit"
                  aria-label={t('assets.unit')}
                  value={unit}
                  onChange={e => setUnit(e.target.value as AssetUnit)}
                >
                  {units.map(u => (
                    <option key={u.id} value={u.id}>
                      {u.label}
                    </option>
                  ))}
                </select>
              </div>
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
              <div>
                <input
                  id="ast-price"
                  name="ast-price"
                  type="number"
                  dir="ltr"
                  aria-label={t('assets.unitPrice', { currency: curCurrency === 'IRT' ? (isFa ? 'تومان' : 'Toman') : curCurrency })}
                  placeholder={t('assets.unitPrice', { currency: curCurrency === 'IRT' ? (isFa ? 'تومان' : 'Toman') : curCurrency })}
                  value={unitPrice}
                  onChange={e => handleUnitPriceChange(e.target.value)}
                />
              </div>

              <div>
                <input
                  id="ast-total"
                  name="ast-total"
                  type="number"
                  dir="ltr"
                  aria-label={t('assets.totalPrice')}
                  placeholder={t('assets.totalPrice')}
                  value={totalPrice}
                  onChange={e => handleTotalPriceChange(e.target.value)}
                />
              </div>
            </div>

            <div style={{ display: 'flex', gap: '8px', marginTop: '4px' }}>
              <button
                id="btn-submit-asset"
                type="submit"
                className="btn-primary"
                style={{ flex: 1, gap: '6px' }}
              >
                <Plus size={16} />
                <span>{editingAsset ? t('common.save') : t('assets.saveAsset')}</span>
              </button>
              {editingAsset && (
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

          {/* Assets List */}
          <div>
            <div style={{ fontWeight: 700, fontSize: '14px', marginBottom: '10px', color: 'var(--ink)' }}>
              {t('assets.registeredAssets')}
            </div>

            {assets.length === 0 ? (
              <div id="assets-empty-hint" style={{ color: 'var(--ink-3)', fontSize: '13px', textAlign: 'center', padding: '24px 16px' }}>
                {t('assets.emptyAssets')}
              </div>
            ) : (
              <div id="assets-list" style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
                {assets.map(a => {
                  const val = Math.round(a.qty * a.price);
                  const unitObj = units.find(u => u.id === a.unit);
                  const unitLabel = unitObj?.label || a.unit;
                  const formattedQty = isFa ? toPersianDigits(a.qty) : String(a.qty);

                  return (
                    <div
                      key={a.id}
                      className="asset-item-row"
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
                        onClick={() => handleStartEdit(a)}
                        style={{ cursor: 'pointer', flex: 1 }}
                      >
                        <div style={{ fontWeight: 700, fontSize: '14px', color: 'var(--ink)' }}>
                          {a.name}
                        </div>
                        <div style={{ fontSize: '11.5px', color: 'var(--ink-3)', marginTop: '2px' }}>
                          {formattedQty} {unitLabel} · {t('assets.eachUnit')} {formatCurrency(a.price, curCurrency, false, isFa)}
                        </div>
                      </div>

                      <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                        <div id={`ast-val-${a.id}`} className="num" style={{ fontSize: '15px', fontWeight: 700, color: 'var(--accent)' }}>
                          {formatCurrency(val, curCurrency, true, isFa)}
                        </div>
                        <button
                          type="button"
                          onClick={() => handleStartEdit(a)}
                          className="nav-btn"
                          aria-label={t('common.edit')}
                          title={t('common.edit')}
                        >
                          <Edit2 size={16} />
                        </button>
                        <button
                          id={`btn-delete-asset-${a.id}`}
                          type="button"
                          onClick={() => {
                            if (window.confirm(t('assets.confirmDeleteAsset'))) {
                              deleteAsset(a.id);
                              if (editingAsset?.id === a.id) {
                                handleCancelEdit();
                              }
                            }
                          }}
                          className="nav-btn"
                          aria-label={t('assets.deleteAsset')}
                          title={t('assets.deleteAsset')}
                          style={{ color: 'var(--expense-ink)' }}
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
        </div>
      </div>
    </div>
  );
};
