const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

function decodeBase32(secret) {
  let buffer = 0;
  let bits = 0;
  const bytes = [];

  for (const character of secret.replace(/=/g, '').replace(/\s/g, '').toUpperCase()) {
    const value = alphabet.indexOf(character);
    if (value < 0) {
      throw new Error('Invalid Base32 TOTP secret');
    }
    buffer = (buffer << 5) | value;
    bits += 5;
    if (bits >= 8) {
      bits -= 8;
      bytes.push((buffer >> bits) & 255);
    }
  }
  return bytes;
}

function rotateLeft(value, shift) {
  return (value << shift) | (value >>> (32 - shift));
}

function sha1(message) {
  const bytes = message.slice();
  const bitLength = bytes.length * 8;
  bytes.push(0x80);
  while (bytes.length % 64 !== 56) {
    bytes.push(0);
  }
  const high = Math.floor(bitLength / 0x100000000);
  const low = bitLength >>> 0;
  for (const word of [high, low]) {
    bytes.push((word >>> 24) & 255, (word >>> 16) & 255, (word >>> 8) & 255, word & 255);
  }

  let h0 = 0x67452301;
  let h1 = 0xefcdab89;
  let h2 = 0x98badcfe;
  let h3 = 0x10325476;
  let h4 = 0xc3d2e1f0;

  for (let block = 0; block < bytes.length; block += 64) {
    const words = new Array(80);
    for (let index = 0; index < 16; index += 1) {
      const start = block + index * 4;
      words[index] = ((bytes[start] << 24) | (bytes[start + 1] << 16)
        | (bytes[start + 2] << 8) | bytes[start + 3]) >>> 0;
    }
    for (let index = 16; index < 80; index += 1) {
      words[index] = rotateLeft(words[index - 3] ^ words[index - 8]
        ^ words[index - 14] ^ words[index - 16], 1) >>> 0;
    }

    let a = h0;
    let b = h1;
    let c = h2;
    let d = h3;
    let e = h4;
    for (let index = 0; index < 80; index += 1) {
      let fn;
      let constant;
      if (index < 20) {
        fn = (b & c) | (~b & d);
        constant = 0x5a827999;
      } else if (index < 40) {
        fn = b ^ c ^ d;
        constant = 0x6ed9eba1;
      } else if (index < 60) {
        fn = (b & c) | (b & d) | (c & d);
        constant = 0x8f1bbcdc;
      } else {
        fn = b ^ c ^ d;
        constant = 0xca62c1d6;
      }
      const temp = (rotateLeft(a, 5) + fn + e + constant + words[index]) >>> 0;
      e = d;
      d = c;
      c = rotateLeft(b, 30) >>> 0;
      b = a;
      a = temp;
    }

    h0 = (h0 + a) >>> 0;
    h1 = (h1 + b) >>> 0;
    h2 = (h2 + c) >>> 0;
    h3 = (h3 + d) >>> 0;
    h4 = (h4 + e) >>> 0;
  }

  const digest = [];
  for (const word of [h0, h1, h2, h3, h4]) {
    digest.push((word >>> 24) & 255, (word >>> 16) & 255, (word >>> 8) & 255, word & 255);
  }
  return digest;
}

function hmacSha1(key, message) {
  const normalizedKey = key.length > 64 ? sha1(key) : key;
  const inner = [];
  const outer = [];
  for (let index = 0; index < 64; index += 1) {
    const byte = normalizedKey[index] || 0;
    inner.push(byte ^ 0x36);
    outer.push(byte ^ 0x5c);
  }
  return sha1(outer.concat(sha1(inner.concat(message))));
}

const counter = Math.floor(Date.now() / 30000);
const high = Math.floor(counter / 0x100000000);
const low = counter >>> 0;
const message = [
  (high >>> 24) & 255, (high >>> 16) & 255, (high >>> 8) & 255, high & 255,
  (low >>> 24) & 255, (low >>> 16) & 255, (low >>> 8) & 255, low & 255,
];
const digest = hmacSha1(decodeBase32(secret), message);
const offset = digest[digest.length - 1] & 15;
const binary = ((digest[offset] & 127) << 24) | ((digest[offset + 1] & 255) << 16)
  | ((digest[offset + 2] & 255) << 8) | (digest[offset + 3] & 255);
output.totp = String(binary % 1000000).padStart(6, '0');
