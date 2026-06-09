import { randomUUID } from 'node:crypto';
import { Injectable, Logger } from '@nestjs/common';
import { BlobServiceClient } from '@azure/storage-blob';

/**
 * Stockage des médias de chat (images, vocaux) sur **Azure Blob**
 * (Phase chat complète). L'upload passe TOUJOURS par le serveur — la
 * clé du compte n'est jamais distribuée à l'app (principe CLAUDE.md §8).
 * Les blobs ont un nom GUID non devinable ; la lecture est publique
 * (URL = capacité, comme WhatsApp/Telegram). Durcissement SAS-on-read
 * possible plus tard.
 */
@Injectable()
export class MediaService {
  private readonly logger = new Logger(MediaService.name);
  private client: BlobServiceClient | null = null;

  /** Vrai si le stockage est configuré. */
  get configured(): boolean {
    return Boolean(process.env.MEDIA_STORAGE_CONNECTION);
  }

  private container() {
    this.client ??= BlobServiceClient.fromConnectionString(
      process.env.MEDIA_STORAGE_CONNECTION!,
    );
    return this.client.getContainerClient('media');
  }

  /**
   * Téléverse [buffer] et renvoie l'URL publique. [folder] range par
   * type (`images`/`voice`), [ext] donne l'extension du blob.
   */
  async upload(
    buffer: Buffer,
    contentType: string,
    folder: string,
    ext: string,
  ): Promise<string> {
    const blobName = `${folder}/${randomUUID()}.${ext}`;
    const block = this.container().getBlockBlobClient(blobName);
    await block.uploadData(buffer, {
      blobHTTPHeaders: {
        blobContentType: contentType,
        // Médias immuables (nom unique) → cache agressif.
        blobCacheControl: 'public, max-age=31536000, immutable',
      },
    });
    this.logger.log(`upload ${blobName} (${buffer.length} o)`);
    return block.url;
  }
}
