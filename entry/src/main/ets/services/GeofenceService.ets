/**
 * 地理围栏场景感知：抵达景区 / 车站时弹出元服务打卡提醒
 */
export interface GeofenceSpot {
  id: string;
  name: string;
  latitude: number;
  longitude: number;
  radiusMeter: number;
}

export class GeofenceService {
  private static instance: GeofenceService = new GeofenceService();
  private spots: GeofenceSpot[] = [];

  static getInstance(): GeofenceService {
    return GeofenceService.instance;
  }

  registerSpots(spots: GeofenceSpot[]): void {
    this.spots = spots;
    // TODO: geoLocationManager.geofence
    console.info('[Geofence] registered ' + spots.length.toString() + ' spots');
  }

  /** 模拟命中围栏后的提醒文案（供元服务 / 气泡使用） */
  buildCheckInHint(spotName: string): string {
    return '已抵达[' + spotName + ']，轻触卡片即可打卡留念';
  }
}
