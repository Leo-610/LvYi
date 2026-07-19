import { router } from '@kit.ArkUI';
import { MediaKind } from '../common/Constants';
import { MemoryAsset } from '../model/TravelModels';
import { GeofenceService } from '../services/GeofenceService';
import { MemoryRepository } from '../services/MemoryRepository';

/**
 * 一键打卡 / 穿戴设备联动轻交互承接页
 */
@Entry
@Component
struct CheckInPage {
  @State placeName: string = '洱海景区';
  @State hint: string = '';
  @State saved: boolean = false;

  aboutToAppear(): void {
    this.hint = GeofenceService.getInstance().buildCheckInHint(this.placeName);
  }

  build() {
    Column() {
      Row() {
        Button('返回')
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.brand_primary'))
          .onClick(() => router.back())
        Text('旅行打卡')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .margin({ left: 8 })
      }
      .width('100%')

      Text(this.hint)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 24 })

      Button('拍照 + 录音留存')
        .width('80%')
        .margin({ top: 32 })
        .backgroundColor($r('app.color.brand_primary'))
        .onClick(() => {
          const asset: MemoryAsset = {
            id: `checkin_${Date.now()}`,
            tripId: 'trip_yunnan_2025',
            kind: MediaKind.PHOTO,
            uri: `file://demo/checkin_${Date.now()}.jpg`,
            caption: `${this.placeName} 打卡`,
            latitude: 25.69,
            longitude: 100.19,
            capturedAt: new Date().toISOString(),
            tags: []
          };
          MemoryRepository.getInstance().addAsset(asset);
          this.saved = true;
        })

      if (this.saved) {
        Text('已写入本地记忆馆，可同步至平板 / 智慧屏')
          .fontSize(12)
          .fontColor($r('app.color.brand_primary'))
          .margin({ top: 16 })
      }
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .backgroundColor($r('app.color.bg_canvas'))
    .alignItems(HorizontalAlign.Center)
  }
}
