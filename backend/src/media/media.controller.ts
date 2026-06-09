import {
  Controller,
  HttpException,
  HttpStatus,
  Post,
  UploadedFile,
  UseGuards,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { BearerGuard } from '../auth/bearer.guard';
import { MediaService } from './media.service';

/** Type de média uploadé (image de chat ou note vocale). */
interface UploadedMedia {
  buffer: Buffer;
  mimetype: string;
  size: number;
}

/** Extensions autorisées par préfixe MIME. */
const ALLOWED: Record<string, { folder: string; ext: string }> = {
  'image/jpeg': { folder: 'images', ext: 'jpg' },
  'image/png': { folder: 'images', ext: 'png' },
  'image/webp': { folder: 'images', ext: 'webp' },
  'audio/aac': { folder: 'voice', ext: 'aac' },
  'audio/mp4': { folder: 'voice', ext: 'm4a' },
  'audio/mpeg': { folder: 'voice', ext: 'mp3' },
};

/** Taille max d'un média (8 Mo) — couvre image compressée + vocal court. */
const MAX_BYTES = 8 * 1024 * 1024;

/**
 * Upload de média de chat (Phase chat complète). Bearer-gardé ;
 * l'app reçoit une URL publique à mettre dans le message
 * (`imageUrl` ou `voiceUrl`).
 */
@Controller('media')
@UseGuards(BearerGuard)
export class MediaController {
  constructor(private readonly media: MediaService) {}

  @Post()
  @UseInterceptors(FileInterceptor('file', { limits: { fileSize: MAX_BYTES } }))
  async upload(
    @UploadedFile() file?: UploadedMedia,
  ): Promise<{ url: string }> {
    if (!this.media.configured) {
      throw new HttpException(
        'Stockage média non configuré (MEDIA_STORAGE_CONNECTION).',
        HttpStatus.NOT_IMPLEMENTED,
      );
    }
    if (!file) {
      throw new HttpException('Fichier requis.', HttpStatus.BAD_REQUEST);
    }
    if (file.size > MAX_BYTES) {
      throw new HttpException('Fichier trop volumineux.', HttpStatus.BAD_REQUEST);
    }
    const kind = ALLOWED[file.mimetype];
    if (!kind) {
      throw new HttpException(
        `Type non supporté : ${file.mimetype}`,
        HttpStatus.UNSUPPORTED_MEDIA_TYPE,
      );
    }
    const url = await this.media.upload(
      file.buffer,
      file.mimetype,
      kind.folder,
      kind.ext,
    );
    return { url };
  }
}
