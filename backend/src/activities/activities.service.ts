import { Injectable, NotFoundException } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { QueryActivitiesDto } from './dto/query-activities.dto';
import { CreateActivityDto } from './dto/create-activity.dto';
import { UpdateActivityDto } from './dto/update-activity.dto';
import { serializeActivity } from '../common/utils/activity.util';
import { matchesBudget } from '../common/utils/budget.util';
import { NotificationsService } from '../notifications/notifications.service';

@Injectable()
export class ActivitiesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notifications: NotificationsService,
  ) {}

  async findAll(query: QueryActivitiesDto, userId?: string) {
    let category = query.category;

    if (!category && query.useMyInterests && userId) {
      const interests = await this.prisma.userInterest.findMany({ where: { userId } });
      if (interests.length > 0) {
        const activities = await this.prisma.activity.findMany({
          where: { category: { in: interests.map((i) => i.category) } },
          orderBy: { distanceKm: 'asc' },
        });
        return this.applyInMemoryFilters(activities, query);
      }
    }

    const where: Prisma.ActivityWhereInput = {};
    if (category) where.category = category;
    if (query.maxDistanceKm !== undefined) where.distanceKm = { lte: query.maxDistanceKm };
    if (query.day !== undefined) where.days = { has: query.day };
    if (query.q) {
      where.OR = [
        { title: { contains: query.q, mode: 'insensitive' } },
        { location: { contains: query.q, mode: 'insensitive' } },
      ];
    }

    const activities = await this.prisma.activity.findMany({
      where,
      orderBy: { distanceKm: 'asc' },
    });

    return activities.filter((a) => matchesBudget(a.price, query.budget)).map(serializeActivity);
  }

  private applyInMemoryFilters(
    activities: Awaited<ReturnType<typeof this.prisma.activity.findMany>>,
    query: QueryActivitiesDto,
  ) {
    return activities
      .filter((a) => matchesBudget(a.price, query.budget))
      .filter((a) => query.maxDistanceKm === undefined || a.distanceKm.toNumber() <= query.maxDistanceKm)
      .filter((a) => query.day === undefined || a.days.includes(query.day))
      .filter(
        (a) =>
          !query.q ||
          a.title.toLowerCase().includes(query.q!.toLowerCase()) ||
          a.location.toLowerCase().includes(query.q!.toLowerCase()),
      )
      .map(serializeActivity);
  }

  async findOne(id: string) {
    const activity = await this.prisma.activity.findUnique({ where: { id } });
    if (!activity) throw new NotFoundException('Sortie introuvable.');
    return serializeActivity(activity);
  }

  async create(dto: CreateActivityDto) {
    const activity = await this.prisma.activity.create({ data: dto });
    void this.notifications.notifyNewActivity(activity.id, activity.category, activity.title);
    return serializeActivity(activity);
  }

  async update(id: string, dto: UpdateActivityDto) {
    await this.findOne(id);
    const activity = await this.prisma.activity.update({ where: { id }, data: dto });
    return serializeActivity(activity);
  }

  async remove(id: string) {
    await this.findOne(id);
    await this.prisma.activity.delete({ where: { id } });
  }
}
