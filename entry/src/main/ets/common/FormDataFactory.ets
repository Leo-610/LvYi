import { MemoryRepository } from '../services/MemoryRepository';
import { GeofenceService } from '../services/GeofenceService';
import { Trip } from '../model/TravelModels';

/**
 * 三张元服务卡片统一数据源
 */
export class FormDataFactory {
  static buildAll(): Record<string, Object> {
    MemoryRepository.getInstance().seedDemoData();
    const trips: Trip[] = MemoryRepository.getInstance().listTrips();
    const current: Trip | undefined = trips.length > 0 ? trips[0] : undefined;
    const placeName: string = '洱海景区';
    const data: Record<string, Object> = {};
    data['tripTitle'] = current !== undefined ? current.title : '暂无行程';
    data['nextStop'] = current !== undefined ? current.destination : '添加一次旅行';
    data['dateRange'] = current !== undefined ? (current.startDate + ' ~ ' + current.endDate) : '--';
    data['placeName'] = placeName;
    data['hint'] = GeofenceService.getInstance().buildCheckInHint(placeName);
    data['year'] = 2026;
    data['cityCount'] = 8;
    data['tripCount'] = trips.length;
    data['highlight'] = '让热爱被看见';
    data['checkInReady'] = true;
    return data;
  }
}
