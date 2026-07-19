import { router } from '@kit.ArkUI';
import { DistributedService } from '../services/DistributedService';

/**
 * 游记编辑页：支持任务流转到平板大屏手写排版
 */
@Entry
@Component
struct TripEditorPage {
  @State title: string = '';
  @State body: string = '';
  @State status: string = '';

  build() {
    Column() {
      Row() {
        Button('返回')
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.brand_primary'))
          .onClick(() => router.back())
        Text('编辑游记')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .margin({ left: 8 })
      }
      .width('100%')

      TextInput({ placeholder: '行程标题', text: this.title })
        .margin({ top: 20 })
        .onChange((v: string) => {
          this.title = v;
        })

      TextArea({ placeholder: '写下旅途故事…', text: this.body })
        .height(180)
        .margin({ top: 12 })
        .onChange((v: string) => {
          this.body = v;
        })

      Button('流转至平板排版')
        .margin({ top: 16 })
        .backgroundColor($r('app.color.brand_primary'))
        .onClick(async () => {
          await DistributedService.getInstance().migrateEditTask('trip_editor_draft', 'tablet-demo');
          this.status = '已发起分布式任务流转（缩放粒子流转动效待接入系统动效）';
        })

      Button('流转至智慧屏展示')
        .margin({ top: 8 })
        .onClick(async () => {
          await DistributedService.getInstance().migrateEditTask('trip_gallery', 'tv-demo');
          this.status = '相册展示任务已流转至智慧屏';
        })

      Text(this.status)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 12 })
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .backgroundColor($r('app.color.bg_canvas'))
    .alignItems(HorizontalAlign.Start)
  }
}
