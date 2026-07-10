import { Activity } from '@prisma/client';
import { decimalToNumber } from './serialize.util';

export function serializeActivity(activity: Activity) {
  return {
    id: activity.id,
    title: activity.title,
    category: activity.category,
    location: activity.location,
    distanceKm: decimalToNumber(activity.distanceKm),
    price: decimalToNumber(activity.price),
    duration: activity.duration,
    description: activity.description,
    days: activity.days,
  };
}
