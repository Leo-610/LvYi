import { router } from '@kit.ArkUI';
import { MemoryAsset } from '../model/TravelModels';
import { ClassifyResult, OnDeviceAIService } from '../services/OnDeviceAIService';
import { MemoryRepository } from '../services/MemoryRepository';

/**
 * 主演示 AI 能力：端侧离线图像智能分类
 */
@Entry
@Component
struct OnDeviceClassifyPage {
  @State assets: MemoryAsset[] = [];
  @State results: ClassifyResult[] = [];
  @State running: boolean = false;
  @State summary: string = '';

  aboutToAppear(): void {
    MemoryRepository.getInstance().seedDemoData();
    this.assets = MemoryRepository.getInstance().listAssets();
  }

  build() {
    Column() {
      Row() {
        Button('返回')
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.brand_primary'))
          .onClick(() => router.back())
        Text('端侧图像分类')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .margin({ left: 8 })
      }
      .width('100%')

      Text('全部推理在本地完成，素材不上云。真机可替换为 CoreVision NPU。')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 8, bottom: 12 })

      Button(this.running ? '分类中…' : '开始离线分类归档')
        .width('100%')
        .enabled(!this.running)
        .backgroundColor($r('app.color.brand_primary'))
        .onClick(async () => {
          this.running = true;
          this.results = await OnDeviceAIService.getInstance().classifyTripAssets(this.assets);
          const trip = MemoryRepository.getInstance().getTrip('trip_yunnan_2025');
          if (trip) {
            this.summary = await OnDeviceAIService.getInstance()
              .summarizeTrip(trip, MemoryRepository.getInstance().listAssets(trip.id));
          }
          this.assets = MemoryRepository.getInstance().listAssets();
          this.running = false;
        })

      if (this.summary.length > 0) {
        Text(this.summary)
          .fontSize(13)
          .padding(12)
          .margin({ top: 12 })
          .width('100%')
          .backgroundColor($r('app.color.bg_glass'))
          .borderRadius(12)
          .fontColor($r('app.color.text_primary'))
      }

      List({ space: 10 }) {
        ForEach(this.results.length > 0 ? this.results : this.placeholderResults(), (item: ClassifyResult) => {
          ListItem() {
            Column() {
              Text(this.titleOf(item.uri))
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
              Text(`标签：${this.tagsText(item)}`)
                .fontSize(13)
                .fontColor($r('app.color.brand_primary'))
                .margin({ top: 6 })
              Text(`置信度 ${this.confidenceText(item)} · ${item.offline ? '离线' : '在线'}`)
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 4 })
              Text(item.reason)
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 4 })
              Text(item.engine)
                .fontSize(11)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 6 })
            }
            .width('100%')
            .padding(14)
            .alignItems(HorizontalAlign.Start)
            .backgroundColor($r('app.color.bg_glass'))
            .borderRadius(12)
          }
        }, (item: ClassifyResult, index: number) => `${item.uri}_${index}`)
      }
      .margin({ top: 14 })
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .backgroundColor($r('app.color.bg_canvas'))
    .alignItems(HorizontalAlign.Start)
  }

  private placeholderResults(): ClassifyResult[] {
    const list: ClassifyResult[] = [];
    for (let i = 0; i < this.assets.length; i++) {
      const a: MemoryAsset = this.assets[i];
      const item: ClassifyResult = {
        uri: a.uri,
        tags: a.tags.length > 0 ? a.tags : [],
        confidence: 0,
        engine: '等待开始分类',
        reason: a.caption,
        offline: true
      };
      list.push(item);
    }
    return list;
  }

  private titleOf(uri: string): string {
    const hit = this.assets.find((a: MemoryAsset) => a.uri === uri);
    if (hit !== undefined) {
      return hit.caption;
    }
    return uri;
  }

  private tagsText(item: ClassifyResult): string {
    if (!item.tags || item.tags.length === 0) {
      return '未分类';
    }
    const parts: string[] = [];
    for (let i = 0; i < item.tags.length; i++) {
      parts.push('' + item.tags[i]);
    }
    return parts.join(' / ');
  }

  private confidenceText(item: ClassifyResult): string {
    return Math.round(item.confidence * 100).toString() + '%';
  }
}
