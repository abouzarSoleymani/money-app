import React from 'react';
import { useApp } from '../context/AppContext';
import {
  Home,
  FileText,
  TrendingUp,
  Settings,
  Plus
} from 'lucide-react';
import { t, type SupportedLocale } from '../i18n';

export const Sidebar: React.FC = () => {
  const { activeTab, setActiveTab, openModal, state } = useApp();
  const lang = (state.meta.settings.lang as SupportedLocale) || 'fa';

  const navItems = [
    { id: 'home', labelKey: 'nav.home', icon: Home },
    { id: 'tx', labelKey: 'nav.transactions', icon: FileText },
    { id: 'reports', labelKey: 'nav.reports', icon: TrendingUp },
    { id: 'settings', labelKey: 'nav.settings', icon: Settings },
  ] as const;

  return (
    <aside className="desktop-sidebar">
      {/* Top Brand Logo */}
      <div className="sidebar-logo">
        {t('common.appName')}
      </div>

      {/* Nav List */}
      <nav style={{ display: 'flex', flexDirection: 'column', gap: '4px' }}>
        {navItems.map(item => {
          const Icon = item.icon;
          const isActive = activeTab === item.id;
          return (
            <button
              key={item.id}
              onClick={() => setActiveTab(item.id)}
              className={`sidebar-nav-item ${isActive ? 'active' : ''}`}
            >
              <Icon size={20} />
              <span>{t(item.labelKey, lang)}</span>
            </button>
          );
        })}
      </nav>

      {/* Primary Action Button */}
      <button
        id="btn-new-tx"
        data-action="new-tx"
        onClick={() => openModal('new_tx')}
        className="sidebar-new-tx-btn"
      >
        <Plus size={20} />
        <span>{t('nav.newTransaction', lang)}</span>
      </button>

      <div style={{ flex: 1 }} />

      {/* App Version Footer */}
      <div className="sidebar-version">
        {/* latin-only-style */}
        v1.24.0 (12400)
      </div>
    </aside>
  );
};
