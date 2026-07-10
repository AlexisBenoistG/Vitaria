import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { App, cert, initializeApp } from 'firebase-admin/app';
import { getMessaging } from 'firebase-admin/messaging';
import * as nodemailer from 'nodemailer';
import { PrismaService } from '../prisma/prisma.service';
import { ActivityCategory } from '@prisma/client';

@Injectable()
export class NotificationsService implements OnModuleInit {
  private readonly logger = new Logger(NotificationsService.name);
  private firebaseApp: App | null = null;
  private mailer: nodemailer.Transporter | null = null;

  constructor(
    private readonly config: ConfigService,
    private readonly prisma: PrismaService,
  ) {}

  onModuleInit() {
    const serviceAccountJson = this.config.get<string>('FCM_SERVICE_ACCOUNT_JSON');
    if (serviceAccountJson) {
      try {
        const credentials = JSON.parse(serviceAccountJson);
        this.firebaseApp = initializeApp({ credential: cert(credentials) });
      } catch (err) {
        this.logger.warn(`FCM_SERVICE_ACCOUNT_JSON is invalid, push notifications are disabled: ${err}`);
      }
    } else {
      this.logger.log('FCM_SERVICE_ACCOUNT_JSON not set — push notifications will be logged, not delivered.');
    }

    const host = this.config.get<string>('SMTP_HOST');
    if (host) {
      this.mailer = nodemailer.createTransport({
        host,
        port: Number(this.config.get<string>('SMTP_PORT') ?? '587'),
        auth: {
          user: this.config.get<string>('SMTP_USER'),
          pass: this.config.get<string>('SMTP_PASS'),
        },
      });
    } else {
      this.logger.log('SMTP_HOST not set — emails will be logged, not delivered.');
    }
  }

  /** Push a notification to every device the user has registered, if they opted in. */
  async notifyUser(userId: string, title: string, body: string) {
    const prefs = await this.prisma.userPreferences.findUnique({ where: { userId } });
    if (prefs && !prefs.notifPush) return;

    const tokens = await this.prisma.deviceToken.findMany({ where: { userId } });
    if (tokens.length === 0) return;

    await this.sendPush(
      tokens.map((t) => t.token),
      title,
      body,
    );
  }

  /** Notify every user interested in `category` that a new activity was published. */
  async notifyNewActivity(activityId: string, category: ActivityCategory, title: string) {
    const interested = await this.prisma.userInterest.findMany({
      where: { category },
      select: { userId: true },
    });
    for (const { userId } of interested) {
      await this.notifyUser(userId, 'Nouvelle sortie près de toi', title);
    }
  }

  private async sendPush(tokens: string[], title: string, body: string) {
    if (!this.firebaseApp) {
      this.logger.log(`[push:noop] "${title}" — ${body} -> ${tokens.length} device(s)`);
      return;
    }
    try {
      await getMessaging(this.firebaseApp).sendEachForMulticast({
        tokens,
        notification: { title, body },
      });
    } catch (err) {
      this.logger.error(`Failed to send push notification: ${err}`);
    }
  }

  async sendEmail(to: string, subject: string, html: string) {
    if (!this.mailer) {
      this.logger.log(`[email:noop] to=${to} subject="${subject}"`);
      return;
    }
    try {
      await this.mailer.sendMail({
        from: this.config.get<string>('SMTP_FROM'),
        to,
        subject,
        html,
      });
    } catch (err) {
      this.logger.error(`Failed to send email: ${err}`);
    }
  }
}
