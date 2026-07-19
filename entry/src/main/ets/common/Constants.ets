/**
 * 旅忆全局常量 — 多端断点与业务枚举
 */
export class Constants {
  static readonly BUNDLE_NAME: string = 'com.lvyi.travelmemory';

  /** 多端自适应断点（vp） */
  static readonly BP_SM: number = 320;   // 手表 / 窄屏
  static readonly BP_MD: number = 600;   // 手机
  static readonly BP_LG: number = 840;   // 平板
  static readonly BP_XL: number = 1440;  // 智慧屏 / 2in1

  static readonly PREF_NAME: string = 'travel_memory_prefs';
}

export enum MediaKind {
  PHOTO = 'photo',
  TICKET = 'ticket',
  VOICE = 'voice',
  NOTE = 'note'
}

export enum DeviceRole {
  PHONE = 'phone',
  TABLET = 'tablet',
  WEARABLE = 'wearable',
  TV = 'tv'
}

export enum AiTag {
  SCENERY = '风景',
  FOOD = '美食',
  PERSON = '人物',
  TICKET = '车票门票'
}
