import { sendCardMessage, sendCardRouter } from '../common/CardActions';

/**
 * 元服务：年度足迹
 */
@Entry
@Component
struct YearFootprintCard {
  @LocalStorageProp('year') year: number = 2026;
  @LocalStorageProp('cityCount') cityCount: number = 8;
  @LocalStorageProp('tripCount') tripCount: number = 2;
  @LocalStorageProp('highlight') highlight: string = '让热爱被看见';

  build() {
    Column() {
      Text(`${this.year} 年度足迹`)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
      Row() {
        this.statBlock(`${this.cityCount}`, '城市')
        this.statBlock(`${this.tripCount}`, '行程')
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceEvenly)
      .margin({ top: 12 })

      Text(this.highlight)
        .fontSize(12)
        .fontColor($r('app.color.brand_primary'))
        .margin({ top: 10 })
      Text('轻触打开足迹地图')
        .fontSize(11)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 6 })
    }
    .width('100%')
    .height('100%')
    .padding(16)
    .backgroundColor($r('app.color.bg_glass'))
    .borderRadius(16)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      sendCardMessage(this, 'open_footprint');
      sendCardRouter(this, 'pages/FootprintMapPage');
    })
  }

  @Builder
  statBlock(value: string, label: string) {
    Column() {
      Text(value)
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
      Text(label)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 2 })
    }
  }
}
