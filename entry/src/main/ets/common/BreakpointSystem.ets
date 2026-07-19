import { Constants, DeviceRole } from './Constants';

/**
 * 多端自适应断点（vp）
 * watch < 320 < phone < 840 < tablet < 1440 < tv
 */
export type LayoutMode = 'watch' | 'phone' | 'tablet' | 'tv';

export function resolveLayoutMode(widthVp: number): LayoutMode {
  if (widthVp < Constants.BP_SM) {
    return 'watch';
  }
  if (widthVp < Constants.BP_LG) {
    return 'phone';
  }
  if (widthVp < Constants.BP_XL) {
    return 'tablet';
  }
  return 'tv';
}

export function layoutModeToRole(mode: LayoutMode): DeviceRole {
  switch (mode) {
    case 'watch':
      return DeviceRole.WEARABLE;
    case 'tablet':
      return DeviceRole.TABLET;
    case 'tv':
      return DeviceRole.TV;
    default:
      return DeviceRole.PHONE;
  }
}
