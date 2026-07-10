import { Body, Controller, Delete, Get, Param, Patch, Post, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser, AuthenticatedUser } from '../common/decorators/current-user.decorator';
import { UsersService } from './users.service';
import { UpdatePreferencesDto } from './dto/update-preferences.dto';
import { UpdateNotificationsDto } from './dto/update-notifications.dto';
import { RegisterDeviceTokenDto } from './dto/register-device-token.dto';

@UseGuards(JwtAuthGuard)
@Controller('me')
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Get()
  getMe(@CurrentUser() user: AuthenticatedUser) {
    return this.usersService.getMe(user.userId);
  }

  @Patch('preferences')
  updatePreferences(@CurrentUser() user: AuthenticatedUser, @Body() dto: UpdatePreferencesDto) {
    return this.usersService.updatePreferences(user.userId, dto);
  }

  @Patch('notifications')
  updateNotifications(@CurrentUser() user: AuthenticatedUser, @Body() dto: UpdateNotificationsDto) {
    return this.usersService.updateNotifications(user.userId, dto);
  }

  @Get('saved')
  getSaved(@CurrentUser() user: AuthenticatedUser) {
    return this.usersService.getSaved(user.userId);
  }

  @Post('saved/:activityId')
  saveActivity(@CurrentUser() user: AuthenticatedUser, @Param('activityId') activityId: string) {
    return this.usersService.saveActivity(user.userId, activityId);
  }

  @Delete('saved/:activityId')
  unsaveActivity(@CurrentUser() user: AuthenticatedUser, @Param('activityId') activityId: string) {
    return this.usersService.unsaveActivity(user.userId, activityId);
  }

  @Get('history')
  getHistory(@CurrentUser() user: AuthenticatedUser) {
    return this.usersService.getHistory(user.userId);
  }

  @Post('device-tokens')
  registerDeviceToken(@CurrentUser() user: AuthenticatedUser, @Body() dto: RegisterDeviceTokenDto) {
    return this.usersService.registerDeviceToken(user.userId, dto);
  }

  @Delete('device-tokens/:token')
  removeDeviceToken(@CurrentUser() user: AuthenticatedUser, @Param('token') token: string) {
    return this.usersService.removeDeviceToken(user.userId, token);
  }
}
