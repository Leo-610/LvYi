import { sendCardMessage, sendCardRouter } from '../common/CardActions';

/**
 * 元服务：行程速览（2*2 / 2*4）
 */
@Entry
@Component
struct TripGlanceCard {
  @LocalStorageProp('tripTitle') tripTitle: string = '云南大理慢旅行';
  @LocalStorageProp('nextStop') nextStop: string = '云南 · 大理';
  @LocalStorageProp('dateRange') dateRange: string = '2025-04-12 ~ 04-18';

  build() {
    Column() {
      Text('行程速览')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
      Text(this.tripTitle)
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .margin({ top: 8 })
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Text(this.nextStop)
        .fontSize(14)
        .fontColor($r('app.color.brand_primary'))
        .margin({ top: 6 })
      Text(this.dateRange)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 4 })
      Text('轻触查看完整行程')
        .fontSize(11)
        .fontColor($r('app.color.brand_primary'))
        .margin({ top: 10 })
    }
    .width('100%')
    .height('100%')
    .padding(16)
    .backgroundColor($r('app.color.bg_glass'))
    .borderRadius(16)
    .justifyContent(FlexAlign.Start)
    .alignItems(HorizontalAlign.Start)
    .onClick(() => {
      sendCardMessage(this, 'open_trip');
      sendCardRouter(this, 'pages/Index');
    })
  }
}
