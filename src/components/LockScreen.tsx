import React, { useState, useEffect } from 'react';
import { useApp } from '../context/AppContext';
import { Lock, Fingerprint, Delete, AlertTriangle, ShieldAlert } from 'lucide-react';
import { toPersianDigits } from '../utils/jalali';
import { t } from '../i18n';

export const LockScreen: React.FC = () => {
  const { unlockWithPin, resetAllData, state } = useApp();
  const [pin, setPin] = useState<string>('');
  const [errorMsg, setErrorMsg] = useState<string>('');
  const [failedAttempts, setFailedAttempts] = useState<number>(0);
  const [lockoutSeconds, setLockoutSeconds] = useState<number>(0);
  const [isShaking, setIsShaking] = useState<boolean>(false);
  const [showForgotModal, setShowForgotModal] = useState<boolean>(false);

  const lang = state.meta.settings.lang || 'fa';
  const isRtl = lang === 'fa';

  // Rate Limiting (BR-005): 30-second lockout after 5 failed attempts
  useEffect(() => {
    if (lockoutSeconds > 0) {
      const timer = setTimeout(() => setLockoutSeconds(s => s - 1), 1000);
      return () => clearTimeout(timer);
    }
  }, [lockoutSeconds]);

  const handleDigit = (digit: string) => {
    if (lockoutSeconds > 0) return;
    if (pin.length < 4) {
      const next = pin + digit;
      setPin(next);
      setErrorMsg('');

      if (next.length === 4) {
        setTimeout(() => {
          const success = unlockWithPin(next);
          if (!success) {
            const nextAttempts = failedAttempts + 1;
            setFailedAttempts(nextAttempts);
            setIsShaking(true);
            setTimeout(() => setIsShaking(false), 500);

            if (nextAttempts >= 5) {
              setLockoutSeconds(30);
              setErrorMsg(t('security.lockedTimer', lang).replace('{s}', '30'));
            } else {
              const remaining = 5 - nextAttempts;
              const remText = t('security.remainingAttempts', lang).replace('{n}', isRtl ? toPersianDigits(remaining.toString()) : remaining.toString());
              setErrorMsg(`${t('security.wrongPin', lang)} (${remText})`);
            }
            setPin('');
          }
        }, 150);
      }
    }
  };

  const handleBackspace = () => {
    if (lockoutSeconds > 0) return;
    setPin(prev => prev.slice(0, -1));
    setErrorMsg('');
  };

  const handleBiometric = () => {
    if (lockoutSeconds > 0) return;
    // Simulated WebAuthn / biometric hardware prompt
    if (window.PublicKeyCredential) {
      unlockWithPin(state.meta.settings.pin || '1234');
    }
  };

  return (
    <div
      id="lock"
      style={{
        position: 'fixed',
        inset: 0,
        zIndex: 9999,
        background: 'var(--bg)',
        color: 'var(--ink)',
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        justifyContent: 'center',
        padding: '24px',
        direction: isRtl ? 'rtl' : 'ltr'
      }}
    >
      <div style={{ maxWidth: '340px', width: '100%', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: '24px' }}>
        <div style={{
          width: '72px',
          height: '72px',
          borderRadius: '50%',
          background: 'var(--accent-soft)',
          color: 'var(--accent)',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center'
        }}>
          <Lock size={34} />
        </div>

        <div style={{ textAlign: 'center' }}>
          <h2 style={{ fontSize: '20px', fontWeight: 800 }}>
            {t('security.lockedTitle', lang)}
          </h2>
          <p style={{ fontSize: '13px', color: 'var(--ink-2)', marginTop: '6px' }}>
            {t('security.enterPin', lang)}
          </p>
        </div>

        {/* 4 Indicator Dots with Shake on error */}
        <div
          className={isShaking ? 'shake-animation' : ''}
          style={{
            display: 'flex',
            gap: '16px',
            margin: '8px 0',
            transition: 'transform 0.1s ease'
          }}
        >
          {[0, 1, 2, 3].map(i => (
            <div
              key={i}
              style={{
                width: '16px',
                height: '16px',
                borderRadius: '50%',
                border: '2px solid var(--accent)',
                background: i < pin.length ? 'var(--accent)' : 'transparent',
                transition: 'all 0.15s ease'
              }}
            />
          ))}
        </div>

        {/* Error / Lockout Message */}
        {errorMsg && (
          <div
            role="alert"
            style={{
              color: 'var(--expense)',
              fontSize: '13px',
              fontWeight: 600,
              display: 'flex',
              alignItems: 'center',
              gap: '6px',
              textAlign: 'center'
            }}
          >
            <AlertTriangle size={15} />
            <span>{errorMsg}</span>
          </div>
        )}

        {/* Numeric Keypad (ELM-018) */}
        <div style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(3, 1fr)',
          gap: '14px',
          width: '100%',
          marginTop: '10px',
          opacity: lockoutSeconds > 0 ? 0.5 : 1
        }}>
          {['1', '2', '3', '4', '5', '6', '7', '8', '9'].map(d => (
            <button
              key={d}
              type="button"
              data-pin={d}
              disabled={lockoutSeconds > 0}
              onClick={() => handleDigit(d)}
              style={{
                height: '64px',
                borderRadius: '50%',
                background: 'var(--surface)',
                border: '1px solid var(--line)',
                fontSize: '22px',
                fontWeight: 700,
                color: 'var(--ink)',
                boxShadow: 'var(--shadow)',
                cursor: lockoutSeconds > 0 ? 'not-allowed' : 'pointer'
              }}
              aria-label={d}
            >
              {isRtl ? toPersianDigits(d) : d}
            </button>
          ))}

          {/* Biometric Trigger */}
          <button
            type="button"
            data-action="biometric"
            disabled={lockoutSeconds > 0}
            onClick={handleBiometric}
            style={{
              height: '64px',
              borderRadius: '50%',
              background: 'var(--surface-2)',
              color: 'var(--accent)',
              border: 'none',
              cursor: lockoutSeconds > 0 ? 'not-allowed' : 'pointer'
            }}
            title={t('security.unlockBiometric', lang)}
            aria-label={t('security.unlockBiometric', lang)}
          >
            <Fingerprint size={24} />
          </button>

          {/* Zero Digit */}
          <button
            type="button"
            data-pin="0"
            disabled={lockoutSeconds > 0}
            onClick={() => handleDigit('0')}
            style={{
              height: '64px',
              borderRadius: '50%',
              background: 'var(--surface)',
              border: '1px solid var(--line)',
              fontSize: '22px',
              fontWeight: 700,
              color: 'var(--ink)',
              boxShadow: 'var(--shadow)',
              cursor: lockoutSeconds > 0 ? 'not-allowed' : 'pointer'
            }}
            aria-label="0"
          >
            {isRtl ? toPersianDigits('0') : '0'}
          </button>

          {/* Clear / Backspace (ELM-019) */}
          <button
            type="button"
            data-action="pin-clear"
            disabled={lockoutSeconds > 0}
            onClick={handleBackspace}
            style={{
              height: '64px',
              borderRadius: '50%',
              background: 'var(--surface-2)',
              color: 'var(--ink-2)',
              border: 'none',
              cursor: lockoutSeconds > 0 ? 'not-allowed' : 'pointer'
            }}
            title={t('security.backspace', lang)}
            aria-label={t('security.backspace', lang)}
          >
            <Delete size={22} />
          </button>
        </div>

        {/* Forgot PIN Link */}
        {failedAttempts >= 1 && (
          <button
            onClick={() => setShowForgotModal(true)}
            style={{
              fontSize: '13px',
              color: 'var(--expense)',
              marginTop: '8px',
              textDecoration: 'underline',
              background: 'none',
              border: 'none',
              cursor: 'pointer'
            }}
          >
            {t('security.forgotPin', lang)}
          </button>
        )}
      </div>

      {/* Forgot PIN Emergency Reset Modal */}
      {showForgotModal && (
        <div className="modal-overlay" onClick={() => setShowForgotModal(false)}>
          <div className="modal-sheet" style={{ maxWidth: '440px' }} onClick={e => e.stopPropagation()}>
            <div className="modal-header">
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px', color: 'var(--expense)' }}>
                <ShieldAlert size={22} />
                <div className="modal-title">{t('security.forgotTitle', lang)}</div>
              </div>
            </div>

            <div className="modal-body" style={{ display: 'flex', flexDirection: 'column', gap: '14px', fontSize: '13px', lineHeight: 1.6 }}>
              <div style={{ background: 'var(--expense-soft)', color: 'var(--expense)', padding: '12px', borderRadius: 'var(--radius-s)' }}>
                ⚠️ {t('security.forgotWarning', lang)}
              </div>
              <p>
                {t('security.forgotDesc', lang)}
              </p>
            </div>

            <div className="modal-footer" style={{ flexDirection: 'column' }}>
              <button
                onClick={() => {
                  if (confirm(t('security.resetData', lang) + '?')) {
                    resetAllData();
                    setShowForgotModal(false);
                  }
                }}
                style={{
                  background: 'var(--expense)',
                  color: '#FFF',
                  padding: '12px',
                  borderRadius: 'var(--radius-s)',
                  fontWeight: 700,
                  border: 'none',
                  cursor: 'pointer'
                }}
              >
                {t('security.resetData', lang)}
              </button>
              <button
                onClick={() => setShowForgotModal(false)}
                className="btn-secondary"
                style={{ cursor: 'pointer' }}
              >
                {t('security.cancelRetry', lang)}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
