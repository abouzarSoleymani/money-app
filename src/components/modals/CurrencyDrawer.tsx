import React, { useState } from 'react';
import { CURRENCIES, type CurrencyInfo } from '../../constants/currencies';
import { X, Search, Check } from 'lucide-react';

interface CurrencyDrawerProps {
  selectedCurrency: string;
  onSelect: (code: string) => void;
  onClose: () => void;
}

export const CurrencyDrawer: React.FC<CurrencyDrawerProps> = ({
  selectedCurrency,
  onSelect,
  onClose,
}) => {
  const [query, setQuery] = useState('');

  const filtered = CURRENCIES.filter(c =>
    c.nameFa.includes(query) ||
    c.code.toLowerCase().includes(query.toLowerCase()) ||
    c.symbol.toLowerCase().includes(query.toLowerCase())
  );

  return (
    <div className="panel-form-card" style={{ height: '100%', maxHeight: '85vh', overflow: 'hidden', display: 'flex', flexDirection: 'column' }}>
      {/* Header */}
      <div className="panel-header">
        <div className="panel-title">انتخاب واحد پول</div>
        <button onClick={onClose} className="panel-close-btn" title="بستن">
          <X size={18} />
        </button>
      </div>

      {/* Search Input */}
      <div style={{ position: 'relative' }}>
        <input
          type="text"
          value={query}
          onChange={e => setQuery(e.target.value)}
          placeholder="جستجوی واحد پول"
          style={{ paddingRight: '38px' }}
          autoFocus
        />
        <Search
          size={18}
          color="var(--ink-3)"
          style={{ position: 'absolute', right: '12px', top: '50%', transform: 'translateY(-50%)', pointerEvents: 'none' }}
        />
      </div>

      {/* Currency List */}
      <div style={{ flex: 1, overflowY: 'auto', display: 'flex', flexDirection: 'column', gap: '2px', margin: '4px -8px 0', padding: '0 8px' }}>
        {filtered.map((item: CurrencyInfo) => {
          const isSelected = item.code === selectedCurrency;
          return (
            <div
              key={item.code}
              onClick={() => {
                onSelect(item.code);
                onClose();
              }}
              style={{
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                padding: '12px 14px',
                borderRadius: 'var(--radius-s)',
                cursor: 'pointer',
                background: isSelected ? 'var(--surface-2)' : 'transparent',
                borderBottom: '1px solid rgba(255, 255, 255, 0.04)',
                transition: 'background 0.15s',
              }}
              onMouseEnter={e => (e.currentTarget.style.background = 'var(--surface-2)')}
              onMouseLeave={e => (e.currentTarget.style.background = isSelected ? 'var(--surface-2)' : 'transparent')}
            >
              <div style={{ display: 'flex', alignItems: 'center', gap: '14px' }}>
                <span style={{ fontSize: '15px', color: 'var(--ink-2)', minWidth: '40px', fontWeight: 600 }}>
                  {item.symbol}
                </span>
                <div>
                  <div style={{ fontSize: '15px', fontWeight: isSelected ? 700 : 500, color: 'var(--ink)' }}>
                    {item.nameFa}
                  </div>
                  <div style={{ fontSize: '12px', color: 'var(--ink-3)' }}>
                    {item.code}
                  </div>
                </div>
              </div>

              {isSelected && (
                <div style={{ color: 'var(--accent)' }}>
                  <Check size={20} strokeWidth={2.5} />
                </div>
              )}
            </div>
          );
        })}

        {filtered.length === 0 && (
          <div style={{ textAlign: 'center', color: 'var(--ink-3)', padding: '32px 0', fontSize: '14px' }}>
            ارزی یافت نشد.
          </div>
        )}
      </div>
    </div>
  );
};
