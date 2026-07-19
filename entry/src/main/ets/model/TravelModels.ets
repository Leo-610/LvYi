import { AiTag, MediaKind } from '../common/Constants';

/** 单次旅行行程 */
export interface Trip {
  id: string;
  title: string;
  destination: string;
  startDate: string;
  endDate: string;
  coverUri?: string;
  isPrivate: boolean;
  summary?: string;
}

/** 旅途素材（照片 / 票据 / 语音 / 文案） */
export interface MemoryAsset {
  id: string;
  tripId: string;
  kind: MediaKind;
  uri: string;
  caption: string;
  latitude?: number;
  longitude?: number;
  capturedAt: string;
  tags: AiTag[];
  ocrText?: string;
  transcript?: string;
}

/** 足迹点位 */
export interface FootprintPoint {
  id: string;
  tripId: string;
  name: string;
  latitude: number;
  longitude: number;
  visitedAt: string;
  assetIds: string[];
}

/** 结伴合并档案 */
export interface CompanionArchive {
  id: string;
  tripTitle: string;
  memberDeviceIds: string[];
  mergedAssetCount: number;
  createdAt: string;
}

/** 元服务卡片绑定数据 */
export interface TripGlanceFormData {
  tripTitle: string;
  nextStop: string;
  dateRange: string;
}

export interface CheckInFormData {
  placeName: string;
  hint: string;
}

export interface YearFootprintFormData {
  year: number;
  cityCount: number;
  tripCount: number;
  highlight: string;
}
