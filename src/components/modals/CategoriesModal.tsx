import React, { useState } from 'react';
import { useApp } from '../../context/AppContext';
import { formatCurrency } from '../../utils/financial';
import { DEFAULT_CATEGORIES } from '../../constants/defaults';
import { t } from '../../i18n';
import { X, Layers, Plus, Trash2, AlertCircle, Check } from 'lucide-react';

export const CategoriesModal: React.FC = () => {
  const { state, closeModal, addCategory, deleteCategory, updateCategoryBudget } = useApp();
  const [name, setName] = useState('');
  const [type, setType] = useState<'expense' | 'income'>('expense');
  const [selectedColor, setSelectedColor] = useState('#2563eb');
  const selectedIcon = 'tag';
  const [errorMsg, setErrorMsg] = useState<string | null>(null);
  const [editingBudgetId, setEditingBudgetId] = useState<string | null>(null);
  const [budgetVal, setBudgetVal] = useState('');

  const isFa = state.meta.settings.lang === 'fa';
  const curCurrency = state.meta.settings.currency;

  const colorPalette = [
    '#ef4444', '#f97316', '#f59e0b', '#10b981', '#06b6d4',
    '#3b82f6', '#6366f1', '#8b5cf6', '#ec4899', '#64748b',
  ];

  const handleAdd = (e: React.FormEvent) => {
    e.preventDefault();
    const trimmed = name.trim();
    if (!trimmed) {
      setErrorMsg(t('settings.errorCategoryTitleRequired'));
      return;
    }

    setErrorMsg(null);
    addCategory({
      name: trimmed,
      fa: trimmed,
      en: trimmed,
      type: type,
      icon: selectedIcon,
      color: selectedColor,
      isDefault: false,
    });

    setName('');
  };

  const handleSaveBudget = (catId: string) => {
    const num = Math.round(parseFloat(budgetVal.replace(/,/g, ''))) || 0;
    updateCategoryBudget(catId, num);
    setEditingBudgetId(null);
    setBudgetVal('');
  };

  const categories = state.meta.categories.filter(c => !c.parent);

  return (
    <div className="modal-overlay" onClick={closeModal} role="dialog" aria-modal="true" aria-labelledby="categories-modal-title">
      <div className="modal-sheet" style={{ maxWidth: '640px' }} onClick={e => e.stopPropagation()}>
        <div className="modal-header">
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <Layers size={20} color="var(--accent)" />
            <div id="categories-modal-title" className="modal-title">{t('settings.categoriesTitle')}</div>
          </div>
          <button onClick={closeModal} className="nav-btn" aria-label={t('common.close')} title={t('common.close')}>
            <X size={20} />
          </button>
        </div>

        <div className="modal-body" style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
          {/* Add Category Form (FRM-003) */}
          <form
            id="form-add-category"
            onSubmit={handleAdd}
            className="card"
            style={{ padding: '16px', display: 'flex', flexDirection: 'column', gap: '10px' }}
          >
            <div style={{ fontWeight: 700, fontSize: '14px', color: 'var(--ink)' }}>
              {t('settings.addCategory')}
            </div>

            {errorMsg && (
              <div
                id="category-error-alert"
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

            <div style={{ display: 'flex', gap: '8px' }}>
              <input
                id="cat-title"
                name="cat-title"
                type="text"
                placeholder={t('settings.categoryNamePlaceholder')}
                value={name}
                onChange={e => {
                  setErrorMsg(null);
                  setName(e.target.value);
                }}
                style={{ flex: 2 }}
              />
              <select
                id="cat-type"
                name="cat-type"
                value={type}
                onChange={e => setType(e.target.value as 'expense' | 'income')}
                style={{ flex: 1 }}
              >
                <option value="expense">{t('settings.expense')}</option>
                <option value="income">{t('settings.income')}</option>
              </select>
            </div>

            {/* Color Palette */}
            <div style={{ display: 'flex', alignItems: 'center', gap: '6px', flexWrap: 'wrap', padding: '4px 0' }}>
              {colorPalette.map(c => (
                <button
                  key={c}
                  type="button"
                  data-cat-color={c}
                  aria-label={c}
                  onClick={() => setSelectedColor(c)}
                  style={{
                    width: '24px',
                    height: '24px',
                    borderRadius: '50%',
                    background: c,
                    border: selectedColor === c ? '2.5px solid var(--ink)' : 'none',
                    cursor: 'pointer',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                  }}
                >
                  {selectedColor === c && <Check size={12} color="#fff" />}
                </button>
              ))}
            </div>

            <button
              id="btn-submit-category"
              type="submit"
              className="btn-primary"
              style={{ padding: '0 16px', gap: '4px', alignSelf: 'flex-start' }}
            >
              <Plus size={16} />
              <span>{t('settings.saveCategory')}</span>
            </button>
          </form>

          {/* Categories List with Budget Control */}
          <div id="categories-list" style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
            {categories.map(cat => {
              const currentBudget = state.meta.budgets?.[cat.id] || 0;
              const isEditingBudget = editingBudgetId === cat.id;

              return (
                <div
                  key={cat.id}
                  className="card"
                  style={{
                    padding: '12px 16px',
                    display: 'flex',
                    flexDirection: 'column',
                    gap: '10px',
                  }}
                >
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                      <div style={{ width: '12px', height: '12px', borderRadius: '50%', background: cat.color }} />
                      <span style={{ fontWeight: 700, fontSize: '15px' }}>
                        {isFa ? (cat.fa || cat.name) : (cat.en || cat.name)}
                      </span>
                      <span
                        className={`badge ${cat.type === 'expense' ? 'badge-expense' : 'badge-income'}`}
                        style={{ fontSize: '10px' }}
                      >
                        {cat.type === 'expense' ? t('settings.expense') : t('settings.income')}
                      </span>
                    </div>

                    <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                      <button
                        type="button"
                        onClick={() => {
                          if (isEditingBudget) {
                            handleSaveBudget(cat.id);
                          } else {
                            setEditingBudgetId(cat.id);
                            setBudgetVal(currentBudget > 0 ? String(currentBudget) : '');
                          }
                        }}
                        className="chip"
                        style={{ fontSize: '11px', padding: '4px 8px' }}
                      >
                        {currentBudget > 0
                          ? `${t('settings.budget')}: ${formatCurrency(currentBudget, curCurrency, false, isFa)}`
                          : t('settings.setBudget')}
                      </button>

                      {(cat.isDefault || DEFAULT_CATEGORIES.some(d => d.id === cat.id)) ? (
                        <span
                          style={{ fontSize: '11px', color: 'var(--ink-3)', padding: '2px 6px', borderRadius: '4px', background: 'var(--surface)' }}
                          title={t('settings.cannotDeleteDefaultCategory')}
                        >
                          {t('common.default')}
                        </span>
                      ) : (
                        <button
                          type="button"
                          onClick={() => {
                            if (window.confirm(t('settings.confirmDeleteCategory'))) {
                              deleteCategory(cat.id);
                            }
                          }}
                          className="nav-btn"
                          aria-label={t('settings.deleteCategory')}
                          title={t('settings.deleteCategory')}
                          style={{ color: 'var(--expense-ink)' }}
                        >
                          <Trash2 size={16} />
                        </button>
                      )}
                    </div>
                  </div>

                  {/* Budget Edit Row */}
                  {isEditingBudget && (
                    <div style={{ display: 'flex', gap: '8px', alignItems: 'center', marginTop: '4px' }}>
                      <input
                        type="number"
                        dir="ltr"
                        placeholder={t('settings.budget')}
                        value={budgetVal}
                        onChange={e => setBudgetVal(e.target.value)}
                        style={{ flex: 1, padding: '6px 10px', fontSize: '13px' }}
                        autoFocus
                      />
                      <button
                        type="button"
                        onClick={() => handleSaveBudget(cat.id)}
                        className="btn-primary"
                        style={{ padding: '6px 12px', fontSize: '12px' }}
                      >
                        {t('common.save')}
                      </button>
                      <button
                        type="button"
                        onClick={() => setEditingBudgetId(null)}
                        className="chip"
                        style={{ padding: '6px 12px', fontSize: '12px' }}
                      >
                        {t('common.cancel')}
                      </button>
                    </div>
                  )}
                </div>
              );
            })}
          </div>
        </div>
      </div>
    </div>
  );
};
