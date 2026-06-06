"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.generateToken04 = generateToken04;
const crypto_1 = require("crypto");
/**
 * Génère un jeton **token04** ZEGOCLOUD (portage du
 * `zego_server_assistant` officiel) :
 *
 * 1. payload JSON `{ app_id, user_id, nonce, ctime, expire, payload }` ;
 * 2. chiffrement AES-CBC avec le ServerSecret (16/24/32 octets), IV 16 ;
 * 3. binaire : expire (int64 BE) + len(iv) + iv + len(cipher) + cipher ;
 * 4. `'04' + base64(binaire)`.
 */
function generateToken04(appId, userId, secret, effectiveTimeInSeconds, payload) {
    const createTime = Math.floor(Date.now() / 1000);
    const tokenInfo = {
        app_id: appId,
        user_id: userId,
        nonce: (0, crypto_1.randomInt)(-2147483648, 2147483647),
        ctime: createTime,
        expire: createTime + effectiveTimeInSeconds,
        payload,
    };
    const plaintext = JSON.stringify(tokenInfo);
    const iv = (0, crypto_1.randomBytes)(16);
    const algorithm = { 16: 'aes-128-cbc', 24: 'aes-192-cbc', 32: 'aes-256-cbc' }[secret.length];
    if (!algorithm) {
        throw new Error('ZEGO_SERVER_SECRET doit faire 16, 24 ou 32 caractères.');
    }
    const cipher = (0, crypto_1.createCipheriv)(algorithm, Buffer.from(secret), iv);
    const encrypted = Buffer.concat([
        cipher.update(plaintext, 'utf8'),
        cipher.final(),
    ]);
    const pack = Buffer.alloc(8 + 2 + iv.length + 2 + encrypted.length);
    let offset = 0;
    pack.writeBigInt64BE(BigInt(tokenInfo.expire), offset);
    offset += 8;
    pack.writeUInt16BE(iv.length, offset);
    offset += 2;
    iv.copy(pack, offset);
    offset += iv.length;
    pack.writeUInt16BE(encrypted.length, offset);
    offset += 2;
    encrypted.copy(pack, offset);
    return '04' + pack.toString('base64');
}
