import { router } from '@kit.ArkUI';
import { MediaKind } from '../common/Constants';
import { MemoryAsset, Trip } from '../model/TravelModels';
import { MemoryRepository } from '../services/MemoryRepository';
import { OnDeviceAIService } from '../services/OnDeviceAIService';
import { SecureArchiveService } from '../services/SecureArchiveService';

@Entry
@Component
struct MemoryDetailPage {
  @State trip: Trip | undefined = undefined;
  @State assets: MemoryAsset[] = [];
  @State summary: string = '';
  @State titleText: string = '旅行详情';
  @State isPrivate: boolean = false;

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>;
    let tripId: string = '';
    if (params !== undefined && params['tripId'] !== undefined) {
      tripId = String(params['tripId']);
    }
    this.trip = MemoryRepository.getInstance().getTrip(tripId);
    this.assets = MemoryRepository.getInstance().listAssets(tripId);
    if (this.trip !== undefined) {
      this.titleText = this.trip.title;
      this.isPrivate = this.trip.isPrivate;
    }
  }

  build() {
    Column() {
      Row() {
        Button('返回')
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.brand_primary'))
          .onClick(() => router.back())
        Text(this.titleText)
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .margin({ left: 8 })
      }
      .width('100%')

      if (this.isPrivate) {
        Button('指纹 / 人脸解锁私密档案')
          .margin({ top: 12 })
          .onClick(async () => {
            await SecureArchiveService.getInstance().unlockPrivateArchive();
          })
      }

      Button('生成旅程回忆录（端侧 AI）')
        .margin({ top: 12 })
        .backgroundColor($r('app.color.brand_primary'))
        .onClick(async () => {
          if (this.trip !== undefined) {
            this.summary = await OnDeviceAIService.getInstance().summarizeTrip(this.trip, this.assets);
          }
        })

      if (this.summary.length > 0) {
        Text(this.summary)
          .fontSize(13)
          .padding(12)
          .margin({ top: 12 })
          .backgroundColor($r('app.color.bg_glass'))
          .borderRadius(12)
          .width('100%')
      }

      List({ space: 10 }) {
        ForEach(this.assets, (asset: MemoryAsset) => {
          ListItem() {
            Column() {
              Text(asset.caption)
                .fontSize(15)
                .fontColor($r('app.color.text_primary'))
              Text(this.kindLabel(asset.kind))
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 4 })
            }
            .width('100%')
            .padding(14)
            .alignItems(HorizontalAlign.Start)
            .backgroundColor($r('app.color.bg_glass'))
            .borderRadius(12)
          }
        }, (asset: MemoryAsset) => asset.id)
      }
      .margin({ top: 16 })
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .backgroundColor($r('app.color.bg_canvas'))
  }

  private kindLabel(kind: MediaKind): string {
    switch (kind) {
      case MediaKind.PHOTO:
        return '照片';
      case MediaKind.TICKET:
        return '票据';
      case MediaKind.VOICE:
        return '语音随笔';
      default:
        return '文案';
    }
  }
}
