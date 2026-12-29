import { router } from '@kit.ArkUI';
import { webview } from '@kit.ArkWeb';
import { geoLocationManager } from '@kit.LocationKit';
import { DiaryEntry, MapFilter, MapPin, projectToMapRatio } from '../model/DiaryModels';
import { DiaryStorageService } from '../services/storage/DiaryStorageService';
import { AmapHtmlBuilder } from '../services/amap/AmapHtmlBuilder';
import { PuzzleChapterRegistry } from '../services/puzzle/PuzzleChapterRegistry';

class MapPinDataSource implements IDataSource {
  private listeners: DataChangeListener[] = [];
  pins: MapPin[] = [];

  totalCount(): number {
    return this.pins.length;
  }

  getData(index: number): MapPin {
    return this.pins[index];
  }

  registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) < 0) {
      this.listeners.push(listener);
    }
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    const index: number = this.listeners.indexOf(listener);
    if (index >= 0) {
      this.listeners.splice(index, 1);
    }
  }

  replaceAll(pins: MapPin[]): void {
    this.pins = pins;
    this.listeners.forEach((listener: DataChangeListener) => listener.onDataReloaded());
  }
}

/**
 * 足迹地图：高德卫星实景 + 本地/云端公开点位 + 红旗进幽灵闯关
 */
@Component
export struct FootprintMapPanel {
  @State filter: MapFilter = MapFilter.ALL;
  private pinSource: MapPinDataSource = new MapPinDataSource();
  @State selectedId: string = '';
  @State status: string = '';
  @State sharedCount: number = 0;
  @State mapReady: boolean = false;
  @Prop @Watch('onRefreshTick') refreshTick: number = 0;
  private webController: webview.WebviewController = new webview.WebviewController();

  aboutToAppear(): void {
    this.reload();
  }

  onRefreshTick(): void {
    this.reload();
  }

  private openPuzzle(diaryId: string): void {
    router.pushUrl({
      url: 'pages/GhostPuzzlePage',
      params: { diaryId: diaryId }
    });
  }

  private hasPuzzle(diaryId: string): boolean {
    const entry: DiaryEntry | undefined = DiaryStorageService.getInstance().getDiary(diaryId);
    if (entry === undefined) {
      return false;
    }
    return PuzzleChapterRegistry.resolveForDiary(entry) !== undefined;
  }

  private handleMapUrl(url: string): boolean {
    if (url.indexOf('puzzle://open/') !== 0) {
      return false;
    }
    const id: string = decodeURIComponent(url.replace('puzzle://open/', ''));
    if (id.length > 0) {
      this.selectedId = id;
      this.openPuzzle(id);
    }
    return true;
  }

  private async reload(): Promise<void> {
    const store: DiaryStorageService = DiaryStorageService.getInstance();
    if (!store.isReady()) {
      this.status = '正在准备…';
      return;
    }
    const local: DiaryEntry[] = store.listDiaries();
    let shared: DiaryEntry[] = [];
    if (store.cloudConfigured()) {
      shared = await store.loadSharedPublic();
      this.sharedCount = shared.length;
    } else {
      this.sharedCount = 0;
    }
    const pins: MapPin[] = this.buildPins(local, shared, this.filter);
    this.pinSource.replaceAll(pins);
    if (pins.length === 0) {
      this.status = '暂无足迹点，写日记并绑定地点后会出现在这里';
    } else {
      this.status = pins.length.toString() + ' 处足迹 · 红旗进闯关 · 日记保存时端侧 AI 会推荐章节';
    }
    this.refreshMapPage();
  }

  private refreshMapPage(): void {
    const html: string = AmapHtmlBuilder.build(this.pinSource.pins, this.selectedId);
    try {
      this.webController.loadData(html, 'text/html', 'UTF-8', 'https://webapi.amap.com');
    } catch (_e) {
    }
  }

  private pushPinsToMap(): void {
    if (!this.mapReady) {
      return;
    }
    const js: string = 'window.setFootprints && window.setFootprints(' +
      AmapHtmlBuilder.pinsJsArray(this.pinSource.pins) + ');';
    try {
      this.webController.runJavaScript(js);
    } catch (_e) {
    }
  }

  private focusOnMap(id: string): void {
    this.selectedId = id;
    if (!this.mapReady) {
      this.refreshMapPage();
      return;
    }
    try {
      this.webController.runJavaScript('window.focusPin && window.focusPin(' + JSON.stringify(id) + ');');
    } catch (_e) {
    }
  }

  private async locateMe(): Promise<void> {
    this.status = '定位中…';
    try {
      const result = await geoLocationManager.getCurrentLocation({
        priority: geoLocationManager.LocationRequestPriority.FIRST_FIX,
        scenario: geoLocationManager.LocationRequestScenario.UNSET,
        maxAccuracy: 100
      });
      if (this.mapReady) {
        this.webController.runJavaScript(
          'window.locateTo && window.locateTo(' + result.longitude.toString() + ',' +
          result.latitude.toString() + ');');
      }
      this.status = '已定位';
    } catch (_e) {
      this.status = '定位失败，请允许位置权限';
    }
  }

  private buildPins(local: DiaryEntry[], shared: DiaryEntry[], filter: MapFilter): MapPin[] {
    const merged: DiaryEntry[] = [];
    for (let i = 0; i < local.length; i++) {
      merged.push(local[i]);
    }
    const localCloudIds: Set<string> = new Set<string>();
    for (let i = 0; i < local.length; i++) {
      if (local[i].cloudId !== undefined && local[i].cloudId!.length > 0) {
        localCloudIds.add(local[i].cloudId!);
      }
    }
    for (let i = 0; i < shared.length; i++) {
      const s: DiaryEntry = shared[i];
      if (s.cloudId !== undefined && localCloudIds.has(s.cloudId)) {
        continue;
      }
      merged.push(s);
    }

    const now: number = Date.now();
    const pins: MapPin[] = [];
    for (let i = 0; i < merged.length; i++) {
      const d: DiaryEntry = merged[i];
      if (d.latitude === undefined || d.longitude === undefined) {
        continue;
      }
      if (filter === MapFilter.FAVORITES && !d.favorite) {
        continue;
      }
      if (filter === MapFilter.RECENT) {
        const t: number = Date.parse(d.date.length > 0 ? d.date : d.createdAt);
        if (Number.isNaN(t) || now - t > 30 * 24 * 3600 * 1000) {
          continue;
        }
      }
      const ratio = projectToMapRatio(d.latitude, d.longitude);
      const pin: MapPin = {
        id: d.id,
        title: d.title.length > 0 ? d.title : '无标题',
        location: d.location,
        latitude: d.latitude,
        longitude: d.longitude,
        xRatio: ratio[0],
        yRatio: ratio[1],
        isShared: d.fromShared === true,
        favorite: d.favorite,
        date: d.date
      };
      pins.push(pin);
    }
    return pins;
  }

  build() {
    Column() {
      Row() {
        this.filterChip('全部', MapFilter.ALL)
        this.filterChip('最近', MapFilter.RECENT)
        this.filterChip('收藏', MapFilter.FAVORITES)
        Blank()
        Text('刷新')
          .fontSize(13)
          .fontColor($r('app.color.brand_accent'))
          .margin({ right: 14 })
          .onClick(async () => {
            await this.reload();
          })
        Text('定位')
          .fontSize(13)
          .fontColor($r('app.color.brand_primary'))
          .onClick(() => {
            this.locateMe();
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Web({ src: 'about:blank', controller: this.webController })
        .width('100%')
        .layoutWeight(1)
        .constraintSize({ minHeight: 280 })
        .margin({ top: 12 })
        .borderRadius(18)
        .clip(true)
        .javaScriptAccess(true)
        .domStorageAccess(true)
        .mixedMode(MixedMode.All)
        .onlineImageAccess(true)
        .onControllerAttached(() => {
          this.refreshMapPage();
        })
        .onPageEnd(() => {
          this.mapReady = true;
          this.pushPinsToMap();
        })
        .onLoadIntercept((event) => {
          return this.handleMapUrl(event.data.getRequestUrl());
        })
        .onErrorReceive(() => {
          this.status = '地图加载失败，请检查网络';
        })

      if (this.status.length > 0) {
        Text(this.status)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 10 })
          .width('100%')
      }

      List({ space: 10 }) {
        LazyForEach(this.pinSource, (pin: MapPin) => {
          ListItem() {
            Row() {
              Column() {
                Text(pin.title)
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                Text(pin.location + (pin.date.length > 0 ? '  ·  ' + pin.date : ''))
                  .fontSize(12)
                  .fontColor($r('app.color.text_secondary'))
                  .margin({ top: 4 })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              .onClick(() => {
                this.focusOnMap(pin.id);
                this.status = pin.title;
              })

              if (this.hasPuzzle(pin.id)) {
                Text('闯关')
                  .fontSize(13)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.brand_accent'))
                  .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                  .borderRadius(14)
                  .backgroundColor('#E0F2F1')
                  .onClick(() => {
                    this.openPuzzle(pin.id);
                  })
              } else if (pin.isShared) {
                Text('共享')
                  .fontSize(11)
                  .fontColor($r('app.color.brand_accent'))
              }
            }
            .width('100%')
            .padding({ left: 14, right: 14, top: 14, bottom: 14 })
            .backgroundColor($r('app.color.bg_card'))
            .borderRadius(14)
            .opacity(this.selectedId === pin.id ? 1 : 0.92)
          }
        }, (pin: MapPin) => pin.id + '_list')
      }
      .height(160)
      .width('100%')
      .margin({ top: 10 })
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  filterChip(label: string, f: MapFilter) {
    Text(label)
      .fontSize(14)
      .fontWeight(this.filter === f ? FontWeight.Medium : FontWeight.Regular)
      .fontColor(this.filter === f ? $r('app.color.brand_primary') : $r('app.color.text_secondary'))
      .margin({ right: 18 })
      .onClick(async () => {
        this.filter = f;
        await this.reload();
      })
  }
}
