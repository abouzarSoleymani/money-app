function uint8ToBase64(bytes: Uint8Array): string {
  let binary = '';
  const len = bytes.byteLength;
  const chunkSize = 8192;
  for (let i = 0; i < len; i += chunkSize) {
    const chunk = bytes.subarray(i, Math.min(i + chunkSize, len));
    binary += String.fromCharCode.apply(null, Array.from(chunk));
  }
  return btoa(binary);
}

function base64ToUint8(b64: string): Uint8Array {
  const binary = atob(b64);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) {
    bytes[i] = binary.charCodeAt(i);
  }
  return bytes;
}

function getCrypto(): Crypto {
  if (typeof window !== 'undefined' && window.crypto) {
    return window.crypto;
  }
  if (typeof globalThis !== 'undefined' && globalThis.crypto) {
    return globalThis.crypto as unknown as Crypto;
  }
  throw new Error('Web Crypto API not supported');
}

/**
 * BR-005: Local PIN Security & SHA-256 Key Derivation
 */
export async function hashPin(pin: string, salt: string = 'rizkharj_pin_salt'): Promise<string> {
  const enc = new TextEncoder();
  const subtle = getCrypto().subtle;
  const hash = await subtle.digest('SHA-256', enc.encode(salt + pin));
  return Array.from(new Uint8Array(hash))
    .map(b => b.toString(16).padStart(2, '0'))
    .join('');
}

/**
 * Section 4.2: Backup Encryption with AES-256-GCM + PBKDF2 (150,000 iterations)
 */
export async function encryptBackup(text: string, pass: string): Promise<string> {
  const cryptoObj = getCrypto();
  const subtle = cryptoObj.subtle;

  const enc = new TextEncoder();
  const salt = cryptoObj.getRandomValues(new Uint8Array(16));
  const iv = cryptoObj.getRandomValues(new Uint8Array(12));

  const baseKey = await subtle.importKey(
    'raw',
    enc.encode(pass),
    'PBKDF2',
    false,
    ['deriveKey']
  );

  const aesKey = await subtle.deriveKey(
    {
      name: 'PBKDF2',
      salt: salt as BufferSource,
      iterations: 150000,
      hash: 'SHA-256'
    },
    baseKey,
    { name: 'AES-GCM', length: 256 },
    false,
    ['encrypt']
  );

  const ciphertext = await subtle.encrypt(
    { name: 'AES-GCM', iv: iv as BufferSource },
    aesKey,
    enc.encode(text)
  );

  return JSON.stringify({
    app: 'rizkharj',
    enc: 'aes-256-gcm',
    kdf: 'pbkdf2-sha256',
    iter: 150000,
    salt: uint8ToBase64(salt),
    iv: uint8ToBase64(iv),
    data: uint8ToBase64(new Uint8Array(ciphertext))
  });
}

/**
 * Section 4.2: Backup Decryption
 */
export async function decryptBackup(jsonStr: string, pass: string): Promise<string> {
  const cryptoObj = getCrypto();
  const subtle = cryptoObj.subtle;

  const payload = JSON.parse(jsonStr);
  if (payload.enc !== 'aes-256-gcm' || !payload.salt || !payload.iv || !payload.data) {
    throw new Error('INVALID_BACKUP_PAYLOAD');
  }

  const salt = base64ToUint8(payload.salt);
  const iv = base64ToUint8(payload.iv);
  const data = base64ToUint8(payload.data);

  const enc = new TextEncoder();
  const baseKey = await subtle.importKey(
    'raw',
    enc.encode(pass),
    'PBKDF2',
    false,
    ['deriveKey']
  );

  const aesKey = await subtle.deriveKey(
    {
      name: 'PBKDF2',
      salt: salt as BufferSource,
      iterations: payload.iter || 150000,
      hash: 'SHA-256'
    },
    baseKey,
    { name: 'AES-GCM', length: 256 },
    false,
    ['decrypt']
  );

  const decryptedBuf = await subtle.decrypt(
    { name: 'AES-GCM', iv: iv as BufferSource },
    aesKey,
    data as BufferSource
  );

  return new TextDecoder().decode(decryptedBuf);
}
