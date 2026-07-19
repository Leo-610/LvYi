/** 与原站 diary_entries 对齐的日记模型 */
export interface DiaryEntry {
  id: string;
  title: string;
  content: string;
  /** 用户选择的日记日期 YYYY-MM-DD（对齐原站 date） */
  date: string;
  location: string;
  latitude?: number;
  longitude?: number;
  imageUris: string[];
  tags: string[];
  weather: string;
  mood: string;
  isPublic: boolean;
  favorite: boolean;
  createdAt: string;
  updatedAt: string;
  synced: boolean;
  cloudId?: string;
  /** 共享视图：他人昵称（云端公开日记） */
  ownerNickname?: string;
  /** 是否来自云端共享流 */
  fromShared?: boolean;
}

export enum StorageMode {
  LOCAL = 'local',
  CLOUD = 'cloud'
}

export enum MapFilter {
  ALL = 'all',
  RECENT = 'recent',
  FAVORITES = 'favorites'
}

export interface SyncResult {
  success: boolean;
  uploaded: number;
  failed: number;
  message: string;
}

export interface MapPin {
  id: string;
  title: string;
  location: string;
  latitude: number;
  longitude: number;
  /** 0~1 画布相对坐标 */
  xRatio: number;
  yRatio: number;
  isShared: boolean;
  favorite: boolean;
  date: string;
}

export function createEmptyDiary(): DiaryEntry {
  const now: Date = new Date();
  const iso: string = now.toISOString();
  const dateStr: string = iso.substring(0, 10);
  const entry: DiaryEntry = {
    id: 'diary_' + Date.now().toString(),
    title: '',
    content: '',
    date: dateStr,
    location: '',
    imageUris: [],
    tags: [],
    weather: '',
    mood: '',
    isPublic: true,
    favorite: false,
    createdAt: iso,
    updatedAt: iso,
    synced: false
  };
  return entry;
}

/** 将经纬度投影到中国大致范围的画布比例（用于足迹地图可视化） */
export function projectToMapRatio(lat: number, lng: number): [number, number] {
  const minLat: number = 18;
  const maxLat: number = 54;
  const minLng: number = 73;
  const maxLng: number = 135;
  let x: number = (lng - minLng) / (maxLng - minLng);
  let y: number = 1 - (lat - minLat) / (maxLat - minLat);
  if (x < 0.04) {
    x = 0.04;
  }
  if (x > 0.96) {
    x = 0.96;
  }
  if (y < 0.06) {
    y = 0.06;
  }
  if (y > 0.94) {
    y = 0.94;
  }
  return [x, y];
}
