import { Type } from 'class-transformer';
import { IsBoolean, IsEnum, IsInt, IsOptional, IsString, Max, Min } from 'class-validator';
import { ActivityCategory, BudgetTier } from '@prisma/client';

export class QueryActivitiesDto {
  @IsOptional()
  @IsEnum(ActivityCategory)
  category?: ActivityCategory;

  @IsOptional()
  @IsEnum(BudgetTier)
  budget?: BudgetTier;

  @IsOptional()
  @IsInt()
  @Min(1)
  @Type(() => Number)
  maxDistanceKm?: number;

  @IsOptional()
  @IsString()
  q?: string;

  @IsOptional()
  @IsInt()
  @Min(0)
  @Max(6)
  @Type(() => Number)
  day?: number;

  @IsOptional()
  @IsBoolean()
  @Type(() => Boolean)
  useMyInterests?: boolean;
}
