import React from 'react';
import { useApp } from '../context/AppContext';
import { Home, FileText, TrendingUp, Settings, Plus } from 'lucide-react';
import { t, type SupportedLocale } from '../i18n';

export const BottomNav: React.FC = () => {
  const { activeTab, setActiveTab, openModal, state } = useApp();
  const lang = (state.meta.settings.lang as SupportedLocale) || 'fa';

  return (
    <nav className="bottom-nav">
      <button
        onClick={() => setActiveTab('home')}
        className={`bottom-nav-item ${activeTab === 'home' ? 'active' : ''}`}
      >
        <Home size={22} />
        <span>{t('nav.home', lang)}</span>
      </button>

      <button
        onClick={() => setActiveTab('tx')}
        className={`bottom-nav-item ${activeTab === 'tx' ? 'active' : ''}`}
      >
        <FileText size={22} />
        <span>{t('nav.transactions', lang)}</span>
      </button>

      {/* Quick Add Button */}
      <button
        id="btn-quick-new-tx"
        data-action="new-tx"
        onClick={() => openModal('new_tx')}
        style={{
          width: '46px',
          height: '46px',
          borderRadius: '50%',
          background: 'var(--accent)',
          color: 'var(--accent-ink)',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          boxShadow: '0 4px 12px rgba(52, 183, 143, 0.35)',
        }}
        title={t('nav.newTransaction')}
        aria-label={t('nav.newTransaction')}
      >
        <Plus size={24} strokeWidth={2.5} />
      </button>

      <button
        onClick={() => setActiveTab('reports')}
        className={`bottom-nav-item ${activeTab === 'reports' ? 'active' : ''}`}
      >
        <TrendingUp size={22} />
        <span>{t('nav.reports')}</span>
      </button>

      <button
        onClick={() => setActiveTab('settings')}
        className={`bottom-nav-item ${activeTab === 'settings' ? 'active' : ''}`}
      >
        <Settings size={22} />
        <span>{t('nav.settings')}</span>
      </button>
    </nav>
  );
};
