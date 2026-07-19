import { sendCardMessage, sendCardRouter } from '../common/CardActions';

/**
 * 元服务：一键打卡
 */
@Entry
@Component
struct CheckInCard {
  @LocalStorageProp('placeName') placeName: string = '洱海景区';
  @LocalStorageProp('hint') hint: string = '已抵达，轻触即可打卡留念';

  build() {
    Column() {
      Text('一键打卡')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
      Text(this.placeName)
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .margin({ top: 8 })
      Text(this.hint)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 6 })
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Button('打卡')
        .type(ButtonType.Capsule)
        .backgroundColor($r('app.color.brand_primary'))
        .fontColor(Color.White)
        .height(32)
        .margin({ top: 12 })
        .onClick(() => {
          sendCardMessage(this, 'check_in');
          sendCardRouter(this, 'pages/CheckInPage');
        })
    }
    .width('100%')
    .height('100%')
    .padding(16)
    .backgroundColor($r('app.color.bg_glass'))
    .borderRadius(16)
    .justifyContent(FlexAlign.Start)
    .alignItems(HorizontalAlign.Start)
  }
}
