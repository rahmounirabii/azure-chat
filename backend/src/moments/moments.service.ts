import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import * as sql from 'mssql';

/** Moment renvoyé à l'app. */
export interface MomentDto {
  id: string;
  authorId: string;
  authorName: string;
  text: string;
  imageUrl: string | null;
  createdAt: string;
  likesCount: number;
  commentsCount: number;
  likedByMe: boolean;
}

/** Commentaire renvoyé à l'app. */
export interface CommentDto {
  authorId: string;
  authorName: string;
  text: string;
  createdAt: string;
}

/**
 * Fil Moments persisté (Azure SQL — Cosmos DB prendra le relais à
 * l'échelle, cf. docs/ARCHITECTURE.md). Likes idempotents (toggle),
 * compteurs calculés, seed de contenu arabe au premier démarrage pour que
 * le fil ne soit jamais vide.
 */
@Injectable()
export class MomentsService implements OnModuleInit {
  private readonly logger = new Logger(MomentsService.name);
  private pool: sql.ConnectionPool | null = null;

  /** Vrai si la base est configurée. */
  get configured(): boolean {
    return Boolean(process.env.SQL_SERVER && process.env.SQL_PASSWORD);
  }

  async onModuleInit(): Promise<void> {
    if (!this.configured) {
      this.logger.warn('Moments désactivés : SQL_* non configurés.');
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
    await this.seedIfEmpty();
    this.logger.log('Moments connectés (Azure SQL).');
  }

  private async ensureSchema(): Promise<void> {
    await this.pool!.request().query(`
      IF OBJECT_ID('dbo.moments') IS NULL
        CREATE TABLE dbo.moments (
          id BIGINT IDENTITY(1,1) PRIMARY KEY,
          user_id NVARCHAR(64) NOT NULL,
          user_name NVARCHAR(64) NOT NULL,
          text NVARCHAR(1000) NOT NULL,
          image_url NVARCHAR(400) NULL,
          created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
        );
      IF OBJECT_ID('dbo.moment_likes') IS NULL
        CREATE TABLE dbo.moment_likes (
          moment_id BIGINT NOT NULL,
          user_id NVARCHAR(64) NOT NULL,
          PRIMARY KEY (moment_id, user_id)
        );
      IF OBJECT_ID('dbo.moment_comments') IS NULL
        CREATE TABLE dbo.moment_comments (
          id BIGINT IDENTITY(1,1) PRIMARY KEY,
          moment_id BIGINT NOT NULL,
          user_id NVARCHAR(64) NOT NULL,
          user_name NVARCHAR(64) NOT NULL,
          text NVARCHAR(500) NOT NULL,
          created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
        );
    `);
  }

  private async seedIfEmpty(): Promise<void> {
    const count = await this.pool!.request().query(
      'SELECT COUNT(*) AS n FROM dbo.moments',
    );
    if ((count.recordset[0].n as number) > 0) return;
    const seed: Array<[string, string, string, string | null]> = [
      ['u1', 'ساره', 'سهرة البارحة كانت أسطورية 🔥 شكراً لكل من حضر 🌹', 'https://picsum.photos/seed/azmoment0/600/360'],
      ['u4', 'محمد', 'من قال إن الليل طويل؟ تعالوا غرفتي ونسهر سوا 🌙✨', null],
      ['u7', 'عبدالله', 'وصلت المستوى ٣٠ في الثروة 💰 الحمد لله', 'https://picsum.photos/seed/azmoment2/600/360'],
      ['u10', 'ليلى', 'أجمل هدية وصلتني اليوم 🏎️ شكراً يا غالي 😍', null],
      ['u13', 'حسن', 'مين جاهز للودو الليلة؟ 🎲 التحدي مفتوح', 'https://picsum.photos/seed/azmoment4/600/360'],
      ['u16', 'دانة', 'صباح الخير من الرياض ☕ يومكم سعيد', null],
    ];
    for (const [userId, userName, text, imageUrl] of seed) {
      await this.pool!.request()
        .input('u', sql.NVarChar, userId)
        .input('n', sql.NVarChar, userName)
        .input('t', sql.NVarChar, text)
        .input('i', sql.NVarChar, imageUrl)
        .query(
          `INSERT INTO dbo.moments (user_id, user_name, text, image_url)
           VALUES (@u, @n, @t, @i)`,
        );
    }
    this.logger.log('Fil Moments seedé (6 publications).');
  }

  /** Fil (plus récent d'abord) avec compteurs et likedByMe du lecteur. */
  async feed(viewerId: string, limit = 30): Promise<MomentDto[]> {
    const result = await this.pool!.request()
      .input('v', sql.NVarChar, viewerId)
      .input('n', sql.Int, limit)
      .query(`
        SELECT TOP (@n)
          m.id, m.user_id AS authorId, m.user_name AS authorName,
          m.text, m.image_url AS imageUrl, m.created_at AS createdAt,
          (SELECT COUNT(*) FROM dbo.moment_likes l
            WHERE l.moment_id = m.id) AS likesCount,
          (SELECT COUNT(*) FROM dbo.moment_comments c
            WHERE c.moment_id = m.id) AS commentsCount,
          CASE WHEN EXISTS (SELECT 1 FROM dbo.moment_likes l
            WHERE l.moment_id = m.id AND l.user_id = @v)
            THEN 1 ELSE 0 END AS likedByMe
        FROM dbo.moments m
        ORDER BY m.id DESC`);
    return result.recordset.map((row) => ({
      ...row,
      id: String(row.id),
      createdAt: (row.createdAt as Date).toISOString(),
      likedByMe: row.likedByMe === 1,
    })) as MomentDto[];
  }

  /** Publie un moment. */
  async publish(
    userId: string,
    userName: string,
    text: string,
    withImage: boolean,
  ): Promise<MomentDto> {
    const result = await this.pool!.request()
      .input('u', sql.NVarChar, userId)
      .input('n', sql.NVarChar, userName)
      .input('t', sql.NVarChar, text)
      .input(
        'i',
        sql.NVarChar,
        withImage
          ? `https://picsum.photos/seed/azpub${Date.now()}/600/360`
          : null,
      )
      .query(
        `INSERT INTO dbo.moments (user_id, user_name, text, image_url)
         OUTPUT INSERTED.id, INSERTED.created_at
         VALUES (@u, @n, @t, @i)`,
      );
    const row = result.recordset[0];
    return {
      id: String(row.id),
      authorId: userId,
      authorName: userName,
      text,
      imageUrl: null,
      createdAt: (row.created_at as Date).toISOString(),
      likesCount: 0,
      commentsCount: 0,
      likedByMe: false,
    };
  }

  /** Toggle like idempotent ; renvoie l'état final. */
  async toggleLike(
    momentId: string,
    userId: string,
  ): Promise<{ liked: boolean; likesCount: number }> {
    const del = await this.pool!.request()
      .input('m', sql.BigInt, momentId)
      .input('u', sql.NVarChar, userId)
      .query(
        `DELETE FROM dbo.moment_likes
         WHERE moment_id=@m AND user_id=@u`,
      );
    let liked = false;
    if (del.rowsAffected[0] === 0) {
      await this.pool!.request()
        .input('m', sql.BigInt, momentId)
        .input('u', sql.NVarChar, userId)
        .query(
          `INSERT INTO dbo.moment_likes (moment_id, user_id)
           VALUES (@m, @u)`,
        );
      liked = true;
    }
    const count = await this.pool!.request()
      .input('m', sql.BigInt, momentId)
      .query(
        `SELECT COUNT(*) AS n FROM dbo.moment_likes WHERE moment_id=@m`,
      );
    return { liked, likesCount: count.recordset[0].n as number };
  }

  /** Commentaires (plus anciens d'abord). */
  async comments(momentId: string): Promise<CommentDto[]> {
    const result = await this.pool!.request()
      .input('m', sql.BigInt, momentId)
      .query(
        `SELECT user_id AS authorId, user_name AS authorName, text,
                created_at AS createdAt
         FROM dbo.moment_comments WHERE moment_id=@m ORDER BY id ASC`,
      );
    return result.recordset.map((row) => ({
      ...row,
      createdAt: (row.createdAt as Date).toISOString(),
    })) as CommentDto[];
  }

  /** Ajoute un commentaire. */
  async addComment(
    momentId: string,
    userId: string,
    userName: string,
    text: string,
  ): Promise<void> {
    await this.pool!.request()
      .input('m', sql.BigInt, momentId)
      .input('u', sql.NVarChar, userId)
      .input('n', sql.NVarChar, userName)
      .input('t', sql.NVarChar, text)
      .query(
        `INSERT INTO dbo.moment_comments (moment_id, user_id, user_name, text)
         VALUES (@m, @u, @n, @t)`,
      );
  }
}
