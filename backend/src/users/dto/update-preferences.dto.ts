import { ArrayUnique, IsArray, IsBoolean, IsEnum, IsIn, IsInt, IsOptional, IsString, Min } from 'class-validator';
import { ActivityCategory, BudgetTier, HomeStyle } from '@prisma/client';

export class UpdatePreferencesDto {
  @IsOptional()
  @IsArray()
  @ArrayUnique()
  @IsEnum(ActivityCategory, { each: true })
  interests?: ActivityCategory[];

  @IsOptional()
  @IsString()
  city?: string;

  @IsOptional()
  @IsInt()
  @Min(1)
  radiusKm?: number;

  @IsOptional()
  @IsEnum(BudgetTier)
  budget?: BudgetTier;

  @IsOptional()
  @IsEnum(HomeStyle)
  homeStyle?: HomeStyle;

  @IsOptional()
  @IsBoolean()
  onboardingCompleted?: boolean;
}
