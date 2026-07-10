import { IsBoolean, IsOptional } from 'class-validator';

export class UpdateNotificationsDto {
  @IsOptional()
  @IsBoolean()
  notifPush?: boolean;

  @IsOptional()
  @IsBoolean()
  notifReminders?: boolean;

  @IsOptional()
  @IsBoolean()
  notifEmails?: boolean;
}
