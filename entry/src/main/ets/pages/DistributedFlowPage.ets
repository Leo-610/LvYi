import { router } from '@kit.ArkUI';
import { TransferPayload, TransferStep } from '../model/TransferModels';
import { DistributedService } from '../services/DistributedService';

/**
 * 演示主链路：手机 → 平板 分布式流转
 */
@Entry
@Component
struct DistributedFlowPage {
  @State session: TransferPayload | undefined = undefined;
  @State running: boolean = false;
  @State currentStep: string = TransferStep.IDLE;
  @State logLines: string[] = [];

  aboutToAppear(): void {
    const created = DistributedService.getInstance().createPhoneToTabletSession('trip_yunnan_2025');
    this.session = created;
    this.currentStep = created.step;
    this.logLines = created.logs.slice();
  }

  build() {
    Column() {
      Row() {
        Button('返回')
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.brand_primary'))
          .onClick(() => router.back())
        Text('分布式流转')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .margin({ left: 8 })
      }
      .width('100%')

      Text('主演示链路：手机拍摄 → 软总线同步 → 平板排版')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 8, bottom: 16 })

      this.stepRail()

      if (this.session) {
        Column() {
          Text(`${this.session.fromDevice}  →  ${this.session.toDevice}`)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.brand_primary'))
          Text(`行程：${this.session.tripTitle}`)
            .fontSize(13)
            .fontColor($r('app.color.text_primary'))
            .margin({ top: 8 })
          Text(`素材：${this.session.assetCaption}`)
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
          Text(this.session.noteDraft)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 10 })
            .width('100%')
        }
        .width('100%')
        .padding(14)
        .backgroundColor($r('app.color.bg_glass'))
        .borderRadius(14)
        .alignItems(HorizontalAlign.Start)
      }

      Button(this.running ? '流转中…' : '开始手机→平板流转')
        .width('100%')
        .margin({ top: 16 })
        .enabled(!this.running)
        .backgroundColor($r('app.color.brand_primary'))
        .onClick(async () => {
          this.running = true;
          DistributedService.getInstance().createPhoneToTabletSession('trip_yunnan_2025');
          await DistributedService.getInstance().runPhoneToTabletFlow((payload: TransferPayload) => {
            this.session = payload;
            this.currentStep = payload.step;
            this.logLines = payload.logs.slice();
          });
          this.running = false;
        })

      Text('流转日志')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .margin({ top: 18, bottom: 8 })
        .width('100%')

      List({ space: 6 }) {
        ForEach(this.logLines, (line: string) => {
          ListItem() {
            Text(line)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .width('100%')
              .padding(10)
              .backgroundColor($r('app.color.bg_glass'))
              .borderRadius(8)
          }
        }, (line: string, index: number) => `${index}_${line}`)
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .backgroundColor($r('app.color.bg_canvas'))
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  stepRail() {
    Row({ space: 6 }) {
      this.stepChip('拍摄', TransferStep.CAPTURED)
      Text('→').fontColor($r('app.color.text_secondary'))
      this.stepChip('同步', TransferStep.SYNCING)
      Text('→').fontColor($r('app.color.text_secondary'))
      this.stepChip('到达', TransferStep.ARRIVED_TABLET)
      Text('→').fontColor($r('app.color.text_secondary'))
      this.stepChip('排版', TransferStep.EDITING)
      Text('→').fontColor($r('app.color.text_secondary'))
      this.stepChip('完成', TransferStep.DONE)
    }
    .width('100%')
    .margin({ bottom: 14 })
  }

  @Builder
  stepChip(label: string, step: TransferStep) {
    Text(label)
      .fontSize(11)
      .fontColor(this.currentStep === step || this.isAfter(step) ? Color.White : $r('app.color.text_secondary'))
      .padding({ left: 8, right: 8, top: 4, bottom: 4 })
      .borderRadius(999)
      .backgroundColor(this.currentStep === step || this.isAfter(step) ? $r('app.color.brand_primary') : '#E4EAF3')
  }

  private isAfter(step: TransferStep): boolean {
    const order: TransferStep[] = [
      TransferStep.CAPTURED,
      TransferStep.SYNCING,
      TransferStep.ARRIVED_TABLET,
      TransferStep.EDITING,
      TransferStep.DONE
    ];
    const cur = order.indexOf(this.currentStep as TransferStep);
    const target = order.indexOf(step);
    return cur > target && cur >= 0 && target >= 0;
  }
}
