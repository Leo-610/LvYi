import { router } from '@kit.ArkUI';
import { FootprintMapPanel } from '../components/FootprintMapPanel';

/**
 * 足迹地图独立页（桌面卡片等入口）
 */
@Entry
@Component
struct FootprintMapPage {
  @State refreshTick: number = 0;

  aboutToAppear(): void {
    this.refreshTick = Date.now();
  }

  onPageShow(): void {
    this.refreshTick = Date.now();
  }

  build() {
    Column() {
      Row() {
        Button('返回')
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.brand_primary'))
          .onClick(() => router.back())
        Text('足迹地图')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .margin({ left: 8 })
      }
      .width('100%')
      .margin({ bottom: 8 })

      FootprintMapPanel({ refreshTick: this.refreshTick })
        .layoutWeight(1)
        .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .backgroundColor($r('app.color.bg_canvas'))
  }
}
