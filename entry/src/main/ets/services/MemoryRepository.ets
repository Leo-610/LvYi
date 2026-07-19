import { MediaKind } from '../common/Constants';
import { MemoryAsset, Trip } from '../model/TravelModels';

/**
 * 本地旅行档案仓库（初赛用内存样例数据，后续替换为 RDB / preferences）
 */
export class MemoryRepository {
  private static instance: MemoryRepository = new MemoryRepository();
  private trips: Trip[] = [];
  private assets: MemoryAsset[] = [];

  static getInstance(): MemoryRepository {
    return MemoryRepository.instance;
  }

  seedDemoData(): void {
    if (this.trips.length > 0) {
      return;
    }
    const tripId = 'trip_yunnan_2025';
    this.trips = [
      {
        id: tripId,
        title: '云南大理慢旅行',
        destination: '云南 · 大理',
        startDate: '2025-04-12',
        endDate: '2025-04-18',
        isPrivate: false,
        summary: '洱海骑行、古城日落与手作扎染。'
      },
      {
        id: 'trip_seaside_2025',
        title: '青岛海边三日',
        destination: '山东 · 青岛',
        startDate: '2025-07-01',
        endDate: '2025-07-03',
        isPrivate: true,
        summary: '栈桥、金沙滩与海鲜小馆。'
      }
    ];
    this.assets = [
      {
        id: 'a1',
        tripId: tripId,
        kind: MediaKind.PHOTO,
        uri: 'file://demo/erhai.jpg',
        caption: '洱海边旅行',
        latitude: 25.69,
        longitude: 100.19,
        capturedAt: '2025-04-13T10:20:00',
        tags: []
      },
      {
        id: 'a2',
        tripId: tripId,
        kind: MediaKind.VOICE,
        uri: 'file://demo/voice1.m4a',
        caption: '古城夜色随笔',
        capturedAt: '2025-04-14T21:00:00',
        tags: [],
        transcript: ''
      },
      {
        id: 'a3',
        tripId: 'trip_seaside_2025',
        kind: MediaKind.TICKET,
        uri: 'file://demo/ticket.jpg',
        caption: '高铁票',
        capturedAt: '2025-07-01T08:00:00',
        tags: [],
        ocrText: ''
      }
    ];
  }

  listTrips(): Trip[] {
    return this.trips.slice();
  }

  getTrip(id: string): Trip | undefined {
    return this.trips.find((t: Trip) => t.id === id);
  }

  listAssets(tripId?: string): MemoryAsset[] {
    if (!tripId) {
      return this.assets.slice();
    }
    return this.assets.filter((a: MemoryAsset) => a.tripId === tripId);
  }

  addAsset(asset: MemoryAsset): void {
    this.assets.unshift(asset);
  }
}
