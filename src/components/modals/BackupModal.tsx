import React, { useState, useRef } from 'react';
import { useApp } from '../../context/AppContext';
import { t } from '../../i18n';
import { encryptBackup, decryptBackup } from '../../utils/crypto';
import { toPersianDigits } from '../../utils/jalali';
import { X, HardDrive, Download, Upload, Shield, FileText, AlertCircle, CheckCircle } from 'lucide-react';
import type { RizKharjRootState } from '../../types';

interface PendingRestoreInfo {
  state: RizKharjRootState;
  accCount: number;
  catCount: number;
  txCount: number;
}

export const BackupModal: React.FC = () => {
  const { state, closeModal, restoreState } = useApp();
  const fileInputRef = useRef<HTMLInputElement>(null);

  const [password, setPassword] = useState('');
  const [showPasswordInput, setShowPasswordInput] = useState(false);
  const [statusMessage, setStatusMessage] = useState<{ type: 'error' | 'success'; text: string } | null>(null);
  const [pendingRestore, setPendingRestore] = useState<PendingRestoreInfo | null>(null);
  const [isExporting, setIsExporting] = useState(false);

  // 1. Export unencrypted JSON
  const handleExportJson = () => {
    try {
      setStatusMessage(null);
      const jsonStr = JSON.stringify(state, null, 2);
      const blob = new Blob([jsonStr], { type: 'application/json' });
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = `rizkharj_backup_${Date.now()}.json`;
      document.body.appendChild(a);
      a.click();
      a.remove();
      URL.revokeObjectURL(url);
      setStatusMessage({ type: 'success', text: t('settings.exportJsonDesc') });
    } catch (err: unknown) {
      const msg = err instanceof Error ? err.message : t('settings.errorInvalidBackup');
      setStatusMessage({ type: 'error', text: msg });
    }
  };

  // 2. Export encrypted .rkz (AES-GCM + PBKDF2 per DEC-002)
  const handleExportEncrypted = async () => {
    if (!password.trim()) {
      setStatusMessage({ type: 'error', text: t('settings.errorEmptyPassword') });
      setShowPasswordInput(true);
      return;
    }
    try {
      setIsExporting(true);
      setStatusMessage(null);
      const jsonStr = JSON.stringify(state);
      const encryptedStr = await encryptBackup(jsonStr, password.trim());
      const blob = new Blob([encryptedStr], { type: 'application/octet-stream' });
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = `rizkharj_backup_${Date.now()}.rkz`;
      document.body.appendChild(a);
      a.click();
      a.remove();
      URL.revokeObjectURL(url);
      setStatusMessage({ type: 'success', text: t('settings.exportEncryptedDesc') });
      setPassword('');
      setShowPasswordInput(false);
    } catch (err: unknown) {
      const msg = err instanceof Error ? err.message : t('settings.errorInvalidBackup');
      setStatusMessage({ type: 'error', text: msg });
    } finally {
      setIsExporting(false);
    }
  };

  // 3. File upload handler (.json or .rkz)
  const handleFileChange = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;

    setStatusMessage(null);
    const fileName = file.name.toLowerCase();
    const isRkz = fileName.endsWith('.rkz');

    try {
      const fileText = await file.text();
      let restored: RizKharjRootState;

      if (isRkz) {
        if (!password.trim()) {
          setStatusMessage({ type: 'error', text: t('settings.errorEmptyPassword') });
          setShowPasswordInput(true);
          return;
        }
        const decryptedJson = await decryptBackup(fileText, password.trim());
        restored = JSON.parse(decryptedJson);
      } else {
        restored = JSON.parse(fileText);
      }

      // Schema check: must have meta and valid version
      if (!restored.meta || typeof restored.meta.v !== 'number') {
        throw new Error(t('settings.errorInvalidBackup'));
      }

      // Prepare confirmation preview
      const accCount = restored.meta.accounts?.length || 0;
      const catCount = restored.meta.categories?.length || 0;
      let txCount = 0;
      if (restored.tx) {
        for (const bucket of Object.values(restored.tx)) {
          if (bucket && typeof bucket === 'object' && 'items' in bucket && Array.isArray((bucket as { items: unknown[] }).items)) {
            txCount += (bucket as { items: unknown[] }).items.length;
          }
        }
      }

      setPendingRestore({
        state: restored,
        accCount,
        catCount,
        txCount,
      });
    } catch {
      setStatusMessage({
        type: 'error',
        text: isRkz ? t('settings.errorDecryptionFailed') : t('settings.errorInvalidBackup'),
      });
    } finally {
      if (fileInputRef.current) fileInputRef.current.value = '';
    }
  };

  // 4. Confirm restoration
  const handleConfirmRestore = () => {
    if (!pendingRestore) return;
    restoreState(pendingRestore.state);
    setPendingRestore(null);
    setStatusMessage({ type: 'success', text: t('settings.restoreSuccess') });
    setTimeout(() => {
      closeModal();
    }, 1200);
  };

  return (
    <div className="modal-overlay" onClick={closeModal} role="dialog" aria-modal="true" aria-labelledby="backup-modal-title">
      <div className="modal-sheet" style={{ maxWidth: '580px' }} onClick={e => e.stopPropagation()}>
        <div className="modal-header">
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <HardDrive size={20} color="var(--accent)" />
            <div id="backup-modal-title" className="modal-title">{t('settings.backupTitle')}</div>
          </div>
          <button onClick={closeModal} className="nav-btn" aria-label={t('common.close')} title={t('common.close')}>
            <X size={20} />
          </button>
        </div>

        <div className="modal-body" style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
          <div style={{ fontSize: '13px', color: 'var(--ink-2)', lineHeight: 1.5 }}>
            {t('settings.backupSubtitle')}
          </div>

          {statusMessage && (
            <div
              id="backup-status-alert"
              role="alert"
              style={{
                display: 'flex',
                alignItems: 'center',
                gap: '8px',
                padding: '10px 14px',
                borderRadius: '10px',
                background: statusMessage.type === 'error' ? 'var(--expense-soft)' : 'var(--income-soft)',
                color: statusMessage.type === 'error' ? 'var(--expense-ink)' : 'var(--income-ink)',
                fontSize: '13px',
                fontWeight: 600,
              }}
            >
              {statusMessage.type === 'error' ? <AlertCircle size={18} /> : <CheckCircle size={18} />}
              <span>{statusMessage.text}</span>
            </div>
          )}

          {/* Pending Restore Confirmation Dialog */}
          {pendingRestore && (
            <div
              id="backup-confirm-box"
              className="card"
              style={{
                padding: '14px',
                display: 'flex',
                flexDirection: 'column',
                gap: '10px',
                border: '1.5px solid var(--accent)',
              }}
            >
              <div style={{ fontWeight: 700, fontSize: '14px', color: 'var(--ink)' }}>
                {t('settings.confirmRestoreTitle')}
              </div>
              <div style={{ fontSize: '12.5px', color: 'var(--ink-2)', lineHeight: 1.5 }}>
                {t('settings.confirmRestoreWarning')}
              </div>
              <div style={{ fontSize: '12px', fontWeight: 600, color: 'var(--accent)' }}>
                {t('settings.restoreSummary', {
                  accounts: state.meta.settings.lang === 'fa' ? toPersianDigits(pendingRestore.accCount) : String(pendingRestore.accCount),
                  categories: state.meta.settings.lang === 'fa' ? toPersianDigits(pendingRestore.catCount) : String(pendingRestore.catCount),
                  transactions: state.meta.settings.lang === 'fa' ? toPersianDigits(pendingRestore.txCount) : String(pendingRestore.txCount),
                })}
              </div>
              <div style={{ display: 'flex', gap: '8px', marginTop: '4px' }}>
                <button
                  id="btn-confirm-restore"
                  type="button"
                  className="btn-primary"
                  onClick={handleConfirmRestore}
                  style={{ flex: 1 }}
                >
                  {t('common.save')}
                </button>
                <button
                  type="button"
                  className="chip"
                  onClick={() => setPendingRestore(null)}
                  style={{ flex: 1 }}
                >
                  {t('common.cancel')}
                </button>
              </div>
            </div>
          )}

          {/* Password Input for Encryption/Decryption */}
          {(showPasswordInput || password) && (
            <div style={{ display: 'flex', flexDirection: 'column', gap: '6px' }}>
              <label htmlFor="backup-password" style={{ fontSize: '13px', fontWeight: 600, color: 'var(--ink-2)' }}>
                {t('settings.backupPassphrase')}
              </label>
              <input
                id="backup-password"
                type="password"
                dir="ltr"
                placeholder={t('settings.backupPassphrasePlaceholder')}
                value={password}
                onChange={e => setPassword(e.target.value)}
                style={{ padding: '8px 12px' }}
              />
            </div>
          )}

          {/* Export Options */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
            {/* 1. Unencrypted JSON */}
            <button
              id="btn-export-json"
              type="button"
              className="card-clickable card"
              onClick={handleExportJson}
              style={{
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                padding: '12px 14px',
                textAlign: 'start',
              }}
            >
              <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                <div style={{ width: '32px', height: '32px', borderRadius: '8px', background: '#3b82f6', color: '#fff', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <FileText size={18} />
                </div>
                <div>
                  <div style={{ fontSize: '13.5px', fontWeight: 600, color: 'var(--ink)' }}>{t('settings.exportJson')}</div>
                  <div style={{ fontSize: '11.5px', color: 'var(--ink-3)', marginTop: '2px' }}>{t('settings.exportJsonDesc')}</div>
                </div>
              </div>
              <Download size={18} color="var(--ink-2)" />
            </button>

            {/* 2. Encrypted .rkz */}
            <button
              id="btn-export-rkz"
              type="button"
              className="card-clickable card"
              onClick={() => {
                if (!showPasswordInput && !password) {
                  setShowPasswordInput(true);
                } else {
                  handleExportEncrypted();
                }
              }}
              disabled={isExporting}
              style={{
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                padding: '12px 14px',
                textAlign: 'start',
              }}
            >
              <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                <div style={{ width: '32px', height: '32px', borderRadius: '8px', background: '#8b5cf6', color: '#fff', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <Shield size={18} />
                </div>
                <div>
                  <div style={{ fontSize: '13.5px', fontWeight: 600, color: 'var(--ink)' }}>{t('settings.exportEncrypted')}</div>
                  <div style={{ fontSize: '11.5px', color: 'var(--ink-3)', marginTop: '2px' }}>{t('settings.exportEncryptedDesc')}</div>
                </div>
              </div>
              <Download size={18} color="var(--ink-2)" />
            </button>
          </div>

          {/* Import / Restore Option */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: '8px', marginTop: '4px' }}>
            <input
              id="backup-file-input"
              ref={fileInputRef}
              type="file"
              accept=".json,.rkz"
              style={{ display: 'none' }}
              onChange={handleFileChange}
            />
            <button
              id="btn-import-file"
              type="button"
              className="card-clickable card"
              onClick={() => fileInputRef.current?.click()}
              style={{
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                padding: '12px 14px',
                textAlign: 'start',
              }}
            >
              <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                <div style={{ width: '32px', height: '32px', borderRadius: '8px', background: '#10b981', color: '#fff', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <Upload size={18} />
                </div>
                <div>
                  <div style={{ fontSize: '13.5px', fontWeight: 600, color: 'var(--ink)' }}>{t('settings.importFile')}</div>
                  <div style={{ fontSize: '11.5px', color: 'var(--ink-3)', marginTop: '2px' }}>{t('settings.importFileDesc')}</div>
                </div>
              </div>
              <Upload size={18} color="var(--ink-2)" />
            </button>
          </div>
        </div>
      </div>
    </div>
  );
};
