import { router } from '@kit.ArkUI';
import { MemoryAsset } from '../model/TravelModels';
import { MemoryRepository } from '../services/MemoryRepository';

/**
 * 离线沉浸式时光轴（视觉对齐原站暗色画廊）
 */
@Entry
@Component
struct TimelinePage {
  @State assets: MemoryAsset[] = [];

  aboutToAppear(): void {
    this.assets = MemoryRepository.getInstance().listAssets();
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [[0xFF2A5298, 0.0], [0xFF1E3C72, 0.45], [0xFF0F0F23, 1.0]]
        })

      Column() {
        Row() {
          Button('返回')
            .backgroundColor('#33FFFFFF')
            .fontColor(Color.White)
            .borderRadius(16)
            .height(32)
            .onClick(() => router.back())
          Text('离线时光轴')
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.White)
            .margin({ left: 10 })
        }
        .width('100%')
        .margin({ bottom: 12 })

        Text('无网络环境下完整浏览旅行档案，可同步回放旅途环境音。')
          .fontSize(12)
          .fontColor($r('app.color.text_muted_light'))
          .margin({ bottom: 16 })

        List({ space: 12 }) {
          ForEach(this.assets, (asset: MemoryAsset) => {
            ListItem() {
              Row() {
                Column() {
                  Circle({ width: 10, height: 10 })
                    .fill($r('app.color.brand_accent'))
                  Divider()
                    .vertical(true)
                    .height(42)
                    .color('#66FFFFFF')
                }
                .margin({ right: 12 })

                Column() {
                  Text(asset.caption)
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor($r('app.color.text_primary'))
                  Text(asset.kind + ' · ' + asset.capturedAt)
                    .fontSize(12)
                    .fontColor($r('app.color.text_secondary'))
                    .margin({ top: 4 })
                  if (asset.transcript !== undefined && asset.transcript.length > 0) {
                    Text(asset.transcript)
                      .fontSize(12)
                      .fontColor($r('app.color.text_secondary'))
                      .margin({ top: 4 })
                  }
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')
              .padding(14)
              .backgroundColor($r('app.color.bg_card'))
              .borderRadius(16)
            }
          }, (asset: MemoryAsset) => asset.id)
        }
        .layoutWeight(1)
        .width('100%')
      }
      .width('100%')
      .height('100%')
      .padding(20)
    }
    .width('100%')
    .height('100%')
  }
}
