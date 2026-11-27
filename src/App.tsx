import React from 'react';
import { AppProvider, useApp } from './context/AppContext';
import { t } from './i18n';
import { Header } from './components/Header';
import { Sidebar } from './components/Sidebar';
import { BottomNav } from './components/BottomNav';
import { LockScreen } from './components/LockScreen';
import { Onboarding } from './components/Onboarding';
import { HomeView } from './components/views/HomeView';
import { TransactionsView } from './components/views/TransactionsView';
import { ReportsView } from './components/views/ReportsView';
import { SettingsView } from './components/views/SettingsView';
import { TransactionModal } from './components/modals/TransactionModal';
import { DebtPlannerModal } from './components/modals/DebtPlannerModal';
import { AssetsModal } from './components/modals/AssetsModal';
import { BillsModal } from './components/modals/BillsModal';
import { CategoriesModal } from './components/modals/CategoriesModal';
import { AccountsModal } from './components/modals/AccountsModal';
import { LoansModal } from './components/modals/LoansModal';
import { GoalsModal } from './components/modals/GoalsModal';
import { NewAssetPanel } from './components/modals/NewAssetPanel';
import { NewAccountPanel } from './components/modals/NewAccountPanel';
import { CurrencyDrawer } from './components/modals/CurrencyDrawer';
import { DateRangePanel } from './components/modals/DateRangePanel';
import { BackupModal } from './components/modals/BackupModal';

const AppContent: React.FC = () => {
  const {
    activeTab,
    activeModal,
    closeModal,
    isLocked,
    needsOnboarding,
    state,
    updateSettings,
  } = useApp();

  // Security Lock Screen (Flow 4)
  if (isLocked) {
    return <LockScreen />;
  }

  // Welcome Onboarding Screen (Flow 1)
  if (needsOnboarding) {
    return <Onboarding />;
  }

  const renderPanelContent = () => {
    switch (activeModal) {
      case 'new_asset':
        return <NewAssetPanel />;
      case 'new_account':
        return <NewAccountPanel />;
      case 'date_range':
        return <DateRangePanel />;
      case 'currency_picker':
        return (
          <CurrencyDrawer
            selectedCurrency={state.meta.settings.currency}
            onSelect={code => updateSettings({ currency: code })}
            onClose={closeModal}
          />
        );
      case 'new_tx':
      case 'edit_tx':
        return <TransactionModal />;
      case 'debt_planner':
        return <DebtPlannerModal />;
      case 'assets':
        return <AssetsModal />;
      case 'bills':
        return <BillsModal />;
      case 'categories':
        return <CategoriesModal />;
      case 'accounts':
        return <AccountsModal />;
      case 'loans':
        return <LoansModal />;
      case 'goals':
        return <GoalsModal />;
      case 'backup':
        return <BackupModal />;
      default:
        return (
          <div className="panel-empty-box">
            {t('common.emptyPanelHint')}
          </div>
        );
    }
  };

  return (
    <div className="app-container">
      {/* Column 1: Desktop Sidebar */}
      <Sidebar />

      {/* Column 2: Center Main Content */}
      <main className="main-content">
        {activeTab !== 'home' && activeTab !== 'settings' && activeTab !== 'tx' && activeTab !== 'reports' && <Header />}

        <div style={{ flex: 1 }}>
          {activeTab === 'home' && <HomeView />}
          {activeTab === 'tx' && <TransactionsView />}
          {activeTab === 'reports' && <ReportsView />}
          {activeTab === 'settings' && <SettingsView />}
        </div>
      </main>

      {/* Column 3: Desktop Docked Right Panel (#panel) */}
      <aside
        id="panel"
        className={`desktop-panel ${activeModal ? 'mobile-active' : ''}`}
        onClick={e => {
          // Close on backdrop click for mobile
          if (e.target === e.currentTarget && window.innerWidth < 1024) {
            closeModal();
          }
        }}
      >
        {renderPanelContent()}
      </aside>

      {/* Mobile Bottom Tab Bar */}
      <BottomNav />
    </div>
  );
};

export const App: React.FC = () => {
  return (
    <AppProvider>
      <AppContent />
    </AppProvider>
  );
};

export default App;
