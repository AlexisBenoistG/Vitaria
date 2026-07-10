import { ArrayMaxSize, IsEnum, IsInt, IsNumber, IsString, Max, Min, MinLength } from 'class-validator';
import { ActivityCategory } from '@prisma/client';

export class CreateActivityDto {
  @IsString()
  @MinLength(1)
  title!: string;

  @IsEnum(ActivityCategory)
  category!: ActivityCategory;

  @IsString()
  @MinLength(1)
  location!: string;

  @IsNumber()
  @Min(0)
  distanceKm!: number;

  @IsNumber()
  @Min(0)
  price!: number;

  @IsString()
  @MinLength(1)
  duration!: string;

  @IsString()
  @MinLength(1)
  description!: string;

  @IsInt({ each: true })
  @Min(0, { each: true })
  @Max(6, { each: true })
  @ArrayMaxSize(7)
  days!: number[];
}
