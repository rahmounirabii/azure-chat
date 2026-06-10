import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { WebPubSubServiceClient } from '@azure/web-pubsub';
import { SafetyService } from '../safety/safety.service';
import * as sql from 'mssql';

/** Message privé renvoyé à l'app (fromMe calculé pour le lecteur). */
export interface DmMessageDto {
  id: number;
  fromMe: boolean;
  type: string;
  text: string;
  giftEmoji: string | null;
  voiceSeconds: number | null;
  voiceUrl: string | null;
  imageUrl: string | null;
  createdAt: string;
}

/** Conversation (une par paire d'utilisateurs). */
export interface ConversationDto {
  peerId: string;
  peerName: string;
  lastMessage: string;
  updatedAt: string;
  isOnline: boolean;
}

/** Corps d'envoi accepté. */
export interface SendBody {
  type?: string;
  text?: string;
  giftEmoji?: string;
  voiceSeconds?: number;
  voiceUrl?: string;
  imageUrl?: string;
}

const TYPES = ['text', 'voice', 'image', 'gift'];

/**
 * Bots de démo : interlocuteurs seedés qui répondent ~1,5 s après chaque
 * message — la réponse est **persistée puis poussée par Web PubSub**,
 * exactement le chemin d'un vrai message d'un autre utilisateur.
 */
const BOTS: Record<string, string> = {
  u1: 'ساره',
  u4: 'محمد',
  u7: 'عبدالله',
  u10: 'ليلى',
  u13: 'حسن',
  u16: 'دانة',
};

const BOT_REPLIES = [
  'تمام 👌',
  'هههه 😂',
  'أكيد، متى ما تبغى',
  'تعال الغرفة الحين 🔥',
  'و الله فكرة حلوة ✨',
  '🌹🌹',
];

/**
 * Messagerie privée temps réel (8.2) : messages persistés sur Azure SQL,
 * livraison instantanée par **Azure Web PubSub** (hub `chat`, un canal
 * utilisateur par `userId`). Le client négocie une URL WebSocket signée
 * via `/chat/negotiate` — jamais de clé côté app (CLAUDE.md §8).
 */
@Injectable()
export class ChatService implements OnModuleInit {
  constructor(private readonly safety: SafetyService) {}

  private readonly logger = new Logger(ChatService.name);
  private pool: sql.ConnectionPool | null = null;
  private pubsub: WebPubSubServiceClient | null = null;

  /** Vrai si SQL est configuré. */
  get configured(): boolean {
    return Boolean(process.env.SQL_SERVER && process.env.SQL_PASSWORD);
  }

  async onModuleInit(): Promise<void> {
    if (!this.configured) {
      this.logger.warn('Chat désactivé : SQL_* non configurés.');
      return;
    }
    this.pool = await new sql.ConnectionPool({
      server: process.env.SQL_SERVER!,
      database: process.env.SQL_DATABASE ?? 'db-azurechat',
      user: process.env.SQL_USER ?? 'azadmin',
      password: process.env.SQL_PASSWORD!,
      options: { encrypt: true },
      pool: { max: 5, min: 0 },
    }).connect();
    await this.ensureSchema();
    const conn = process.env.WEBPUBSUB_CONNECTION;
    if (conn) {
      this.pubsub = new WebPubSubServiceClient(conn, 'chat');
      this.logger.log('Chat connecté (Azure SQL + Web PubSub).');
    } else {
      this.logger.warn('WEBPUBSUB_CONNECTION absent : pas de push.');
    }
  }

  private async ensureSchema(): Promise<void> {
    await this.pool!.request().query(`
      IF OBJECT_ID('dbo.dm_messages') IS NULL
      BEGIN
        CREATE TABLE dbo.dm_messages (
          id BIGINT IDENTITY(1,1) PRIMARY KEY,
          sender_id NVARCHAR(64) NOT NULL,
          sender_name NVARCHAR(64) NOT NULL,
          recipient_id NVARCHAR(64) NOT NULL,
          type NVARCHAR(8) NOT NULL,
          text NVARCHAR(1000) NOT NULL DEFAULT N'',
          gift_emoji NVARCHAR(8) NULL,
          voice_seconds INT NULL,
          voice_url NVARCHAR(400) NULL,
          image_url NVARCHAR(400) NULL,
          created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
        );
        CREATE INDEX ix_dm_recipient ON dbo.dm_messages (recipient_id, id);
        CREATE INDEX ix_dm_sender ON dbo.dm_messages (sender_id, id);
      END;
      IF COL_LENGTH('dbo.dm_messages','voice_url') IS NULL
        ALTER TABLE dbo.dm_messages ADD voice_url NVARCHAR(400) NULL;
      IF OBJECT_ID('dbo.presence') IS NULL
        CREATE TABLE dbo.presence (
          user_id NVARCHAR(64) PRIMARY KEY,
          connections INT NOT NULL DEFAULT 0,
          last_seen DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
        );
    `);
  }

  /**
   * Présence (8.2b) : Web PubSub notifie chaque connexion/déconnexion via
   * le webhook d'événements système ; on compte les connexions par
   * utilisateur (multi-appareils) et on **diffuse** le changement à tous
   * les clients connectés.
   */
  async handleConnection(userId: string, connected: boolean): Promise<void> {
    await this.pool!.request()
      .input('u', sql.NVarChar, userId)
      .input('d', sql.Int, connected ? 1 : -1).query(`
        MERGE dbo.presence AS t
        USING (SELECT @u AS user_id) AS s ON t.user_id = s.user_id
        WHEN MATCHED THEN UPDATE SET
          connections = IIF(t.connections + @d < 0, 0, t.connections + @d),
          last_seen = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
          INSERT (user_id, connections) VALUES (@u, IIF(@d > 0, 1, 0));`);
    const online = await this.isOnline(userId);
    try {
      await this.pubsub?.sendToAll({ type: 'presence', userId, online });
    } catch (error) {
      this.logger.warn(`presence broadcast : ${String(error)}`);
    }
  }

  /** En ligne = au moins une connexion (les bots de démo le sont toujours). */
  async isOnline(userId: string): Promise<boolean> {
    if (BOTS[userId]) return true;
    const result = await this.pool!.request()
      .input('u', sql.NVarChar, userId)
      .query(
        `SELECT connections FROM dbo.presence WHERE user_id = @u`,
      );
    return ((result.recordset[0]?.connections as number) ?? 0) > 0;
  }

  /** URL WebSocket signée pour l'utilisateur (validité 2 h). */
  async negotiate(userId: string): Promise<{ url: string }> {
    if (!this.pubsub) {
      throw new Error('Web PubSub non configuré.');
    }
    const token = await this.pubsub.getClientAccessToken({
      userId,
      expirationTimeInMinutes: 120,
    });
    return { url: token.url };
  }

  /**
   * Conversations de l'utilisateur (dernière activité d'abord). Au premier
   * passage, des bots de bienvenue écrivent — la liste n'est jamais vide.
   */
  async conversations(userId: string): Promise<ConversationDto[]> {
    await this.seedWelcome(userId);
    const result = await this.pool!.request()
      .input('u', sql.NVarChar, userId).query(`
        WITH mine AS (
          SELECT *,
            CASE WHEN sender_id = @u THEN recipient_id
                 ELSE sender_id END AS peer_id
          FROM dbo.dm_messages
          WHERE sender_id = @u OR recipient_id = @u
        ),
        latest AS (
          SELECT peer_id, MAX(id) AS last_id FROM mine GROUP BY peer_id
        )
        SELECT m.peer_id AS peerId, m.type, m.text,
               m.created_at AS updatedAt,
               (SELECT TOP 1 sender_name FROM dbo.dm_messages p
                 WHERE p.sender_id = m.peer_id ORDER BY p.id DESC)
                 AS peerName
        FROM mine m
        JOIN latest l ON m.id = l.last_id
        ORDER BY m.id DESC`);
    // Présence du moment pour tous les interlocuteurs (une requête).
    const online = await this.pool!.request().query(
      `SELECT user_id FROM dbo.presence WHERE connections > 0`,
    );
    const onlineIds = new Set(
      online.recordset.map((row) => row.user_id as string),
    );
    return result.recordset.map((row) => ({
      peerId: row.peerId as string,
      peerName:
        (row.peerName as string | null) ?? BOTS[row.peerId] ?? 'مستخدم',
      lastMessage: this.preview(row.type as string, row.text as string),
      updatedAt: (row.updatedAt as Date).toISOString(),
      isOnline:
        Boolean(BOTS[row.peerId]) || onlineIds.has(row.peerId as string),
    }));
  }

  /** Historique avec un interlocuteur (plus ancien d'abord). */
  async messages(userId: string, peerId: string): Promise<DmMessageDto[]> {
    const result = await this.pool!.request()
      .input('u', sql.NVarChar, userId)
      .input('p', sql.NVarChar, peerId).query(`
        SELECT id, sender_id, type, text, gift_emoji AS giftEmoji,
               voice_seconds AS voiceSeconds, voice_url AS voiceUrl,
               image_url AS imageUrl,
               created_at AS createdAt
        FROM dbo.dm_messages
        WHERE (sender_id = @u AND recipient_id = @p)
           OR (sender_id = @p AND recipient_id = @u)
        ORDER BY id ASC`);
    return result.recordset.map((row) => this.toDto(row, userId));
  }

  /**
   * Persiste mon message, le pousse au destinataire, et déclenche la
   * réponse du bot si l'interlocuteur est un bot de démo.
   */
  async send(
    userId: string,
    userName: string,
    peerId: string,
    body: SendBody,
  ): Promise<DmMessageDto> {
    const type = TYPES.includes(body.type ?? '') ? body.type! : 'text';
    const message = await this.insert(userId, userName, peerId, {
      ...body,
      type,
    });
    // Blocage (Phase 9.1) : si le destinataire m'a bloqué, le message
    // est persisté chez MOI mais jamais livré ni notifié — silence
    // total (le bloqué ne sait pas qu'il l'est, standard du marché).
    const blocked = await this.safety.isBlocked(peerId, userId);
    if (!blocked) {
      // Push au destinataire (s'il est connecté).
      await this.push(peerId, userId, message);
    }
    // Bot de démo : réponse persistée + poussée ~1,5 s plus tard.
    const botName = BOTS[peerId];
    if (botName) {
      setTimeout(() => {
        void this.botReply(peerId, botName, userId);
      }, 1500);
    }
    return this.toDto(message, userId);
  }

  private async botReply(
    botId: string,
    botName: string,
    userId: string,
  ): Promise<void> {
    try {
      const text =
        BOT_REPLIES[Math.floor(Math.random() * BOT_REPLIES.length)];
      const reply = await this.insert(botId, botName, userId, {
        type: 'text',
        text,
      });
      await this.push(userId, botId, reply);
    } catch (error) {
      this.logger.error(`botReply: ${String(error)}`);
    }
  }

  private async insert(
    senderId: string,
    senderName: string,
    recipientId: string,
    body: SendBody,
  ): Promise<Record<string, unknown>> {
    const result = await this.pool!.request()
      .input('s', sql.NVarChar, senderId)
      .input('n', sql.NVarChar, senderName.slice(0, 64))
      .input('r', sql.NVarChar, recipientId)
      .input('t', sql.NVarChar, body.type)
      .input('x', sql.NVarChar, (body.text ?? '').slice(0, 1000))
      .input('g', sql.NVarChar, body.giftEmoji?.slice(0, 8) ?? null)
      .input('v', sql.Int, body.voiceSeconds ?? null)
      .input('vu', sql.NVarChar, body.voiceUrl?.slice(0, 400) ?? null)
      .input('i', sql.NVarChar, body.imageUrl?.slice(0, 400) ?? null)
      .query(`
        INSERT INTO dbo.dm_messages
          (sender_id, sender_name, recipient_id, type, text,
           gift_emoji, voice_seconds, voice_url, image_url)
        OUTPUT INSERTED.id, INSERTED.sender_id, INSERTED.type,
               INSERTED.text, INSERTED.gift_emoji AS giftEmoji,
               INSERTED.voice_seconds AS voiceSeconds,
               INSERTED.voice_url AS voiceUrl,
               INSERTED.image_url AS imageUrl,
               INSERTED.created_at AS createdAt
        VALUES (@s, @n, @r, @t, @x, @g, @v, @vu, @i)`);
    return result.recordset[0] as Record<string, unknown>;
  }

  /** Pousse [message] sur le canal de [toUserId] (conversation [peerId]). */
  private async push(
    toUserId: string,
    peerId: string,
    message: Record<string, unknown>,
  ): Promise<void> {
    if (!this.pubsub) return;
    try {
      await this.pubsub.sendToUser(toUserId, {
        type: 'dm',
        peerId,
        message: this.toDto(message, toUserId),
      });
    } catch (error) {
      // Push best-effort : le message est déjà persisté.
      this.logger.warn(`push → ${toUserId} : ${String(error)}`);
    }
  }

  /** Bienvenue au premier passage : deux bots écrivent à l'utilisateur. */
  private async seedWelcome(userId: string): Promise<void> {
    const count = await this.pool!.request()
      .input('u', sql.NVarChar, userId)
      .query(`SELECT COUNT(*) AS n FROM dbo.dm_messages
              WHERE sender_id = @u OR recipient_id = @u`);
    if ((count.recordset[0].n as number) > 0) return;
    await this.insert('u1', BOTS.u1, userId, {
      type: 'text',
      text: 'أهلاً بك في أزور شات 👋 أرسل لي رسالة وسأرد عليك فوراً ✨',
    });
    await this.insert('u13', BOTS.u13, userId, {
      type: 'text',
      text: 'جاهز للودو؟ 🎲 تعال نلعب',
    });
  }

  private toDto(
    row: Record<string, unknown>,
    viewerId: string,
  ): DmMessageDto {
    return {
      id: Number(row.id),
      fromMe: row.sender_id === viewerId,
      type: row.type as string,
      text: (row.text as string) ?? '',
      giftEmoji: (row.giftEmoji as string | null) ?? null,
      voiceSeconds: (row.voiceSeconds as number | null) ?? null,
      voiceUrl: (row.voiceUrl as string | null) ?? null,
      imageUrl: (row.imageUrl as string | null) ?? null,
      createdAt: (row.createdAt as Date).toISOString(),
    };
  }

  private preview(type: string, text: string): string {
    switch (type) {
      case 'voice':
        return '🎤 رسالة صوتية';
      case 'image':
        return '🖼️ صورة';
      case 'gift':
        return '🎁 هدية';
      default:
        return text;
    }
  }
}
