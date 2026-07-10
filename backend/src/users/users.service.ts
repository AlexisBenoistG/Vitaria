import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { UpdatePreferencesDto } from './dto/update-preferences.dto';
import { UpdateNotificationsDto } from './dto/update-notifications.dto';
import { RegisterDeviceTokenDto } from './dto/register-device-token.dto';
import { serializeActivity } from '../common/utils/activity.util';

@Injectable()
export class UsersService {
  constructor(private readonly prisma: PrismaService) {}

  async getMe(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      include: { preferences: true, interests: true },
    });
    if (!user) throw new NotFoundException('Utilisateur introuvable.');

    return {
      id: user.id,
      email: user.email,
      name: user.name,
      preferences: {
        city: user.preferences?.city,
        radiusKm: user.preferences?.radiusKm,
        budget: user.preferences?.budget,
        homeStyle: user.preferences?.homeStyle,
        onboardingCompleted: user.preferences?.onboardingCompleted ?? false,
        interests: user.interests.map((i) => i.category),
      },
      notifications: {
        notifPush: user.preferences?.notifPush ?? true,
        notifReminders: user.preferences?.notifReminders ?? true,
        notifEmails: user.preferences?.notifEmails ?? false,
      },
    };
  }

  async updatePreferences(userId: string, dto: UpdatePreferencesDto) {
    const { interests, ...rest } = dto;

    await this.prisma.userPreferences.upsert({
      where: { userId },
      create: { userId, ...rest },
      update: rest,
    });

    if (interests) {
      await this.prisma.$transaction([
        this.prisma.userInterest.deleteMany({ where: { userId } }),
        this.prisma.userInterest.createMany({
          data: interests.map((category) => ({ userId, category })),
          skipDuplicates: true,
        }),
      ]);
    }

    return this.getMe(userId);
  }

  async updateNotifications(userId: string, dto: UpdateNotificationsDto) {
    await this.prisma.userPreferences.upsert({
      where: { userId },
      create: { userId, ...dto },
      update: dto,
    });
    return this.getMe(userId);
  }

  async getSaved(userId: string) {
    const saved = await this.prisma.savedActivity.findMany({
      where: { userId },
      include: { activity: true },
      orderBy: { createdAt: 'desc' },
    });
    return saved.map((s) => serializeActivity(s.activity));
  }

  async saveActivity(userId: string, activityId: string) {
    const activity = await this.prisma.activity.findUnique({ where: { id: activityId } });
    if (!activity) throw new NotFoundException('Sortie introuvable.');

    await this.prisma.savedActivity.upsert({
      where: { userId_activityId: { userId, activityId } },
      create: { userId, activityId },
      update: {},
    });
    return this.getSaved(userId);
  }

  async unsaveActivity(userId: string, activityId: string) {
    await this.prisma.savedActivity.deleteMany({ where: { userId, activityId } });
    return this.getSaved(userId);
  }

  async getHistory(userId: string) {
    const history = await this.prisma.historyEntry.findMany({
      where: { userId },
      include: { activity: true },
      orderBy: { visitedAt: 'desc' },
    });
    return history.map((h) => ({
      id: h.id,
      visitedAt: h.visitedAt,
      activity: serializeActivity(h.activity),
    }));
  }

  async registerDeviceToken(userId: string, dto: RegisterDeviceTokenDto) {
    return this.prisma.deviceToken.upsert({
      where: { token: dto.token },
      create: { userId, token: dto.token, platform: dto.platform },
      update: { userId, platform: dto.platform },
    });
  }

  async removeDeviceToken(userId: string, token: string) {
    await this.prisma.deviceToken.deleteMany({ where: { userId, token } });
  }
}
