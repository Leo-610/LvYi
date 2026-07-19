import { router } from '@kit.ArkUI';
import { DiaryEntry, StorageMode } from '../model/DiaryModels';
import { DiaryStorageService } from '../services/storage/DiaryStorageService';
import { AuthService } from '../services/auth/AuthService';
import { FootprintMapPanel } from '../components/FootprintMapPanel';
import { OnDeviceAIService } from '../services/OnDeviceAIService';
import { PuzzleChapterRegistry } from '../services/puzzle/PuzzleChapterRegistry';

class DiaryRouteParams {
  diaryId: string = '';
}

/**
 * 首页：画廊 / 收藏 / 广场(云端点赞评论) / 地图
 */
@Entry
@Component
struct Index {
  @State diaries: DiaryEntry[] = [];
  @State sharedDiaries: DiaryEntry[] = [];
  @State mode: StorageMode = StorageMode.LOCAL;
  @State statusMessage: string = '';
  @State storageReady: boolean = false;
  @State loggedIn: boolean = false;
  @State userLabel: string = '';
  /** 0 画廊 1 收藏 2 广场 3 地图 */
  @State tab: number = 0;
  @State mapRefreshTick: number = 0;

  aboutToAppear(): void {
    this.refresh();
  }

  onPageShow(): void {
    this.refresh();
    if (this.tab === 3) {
      this.mapRefreshTick = Date.now();
    }
  }

  private refresh(): void {
    const store: DiaryStorageService = DiaryStorageService.getInstance();
    const auth: AuthService = AuthService.getInstance();
    this.storageReady = store.isReady();
    this.loggedIn = auth.isLoggedIn();
    this.userLabel = this.loggedIn ? auth.getNickname() : '';
    if (!this.storageReady) {
      this.statusMessage = '正在准备…';
      setTimeout(() => {
        this.refresh();
      }, 400);
      return;
    }
    this.mode = store.getMode();
    if (this.tab === 2) {
      this.loadPlaza();
      return;
    }
    const all: DiaryEntry[] = store.listDiaries();
    this.diaries = this.tab === 1 ? all.filter((d: DiaryEntry) => d.favorite) : all;
    this.statusMessage = '';
  }

  private async loadPlaza(): Promise<void> {
    this.statusMessage = '加载云端广场…';
    const list: DiaryEntry[] = await DiaryStorageService.getInstance().loadSharedPublic();
    this.sharedDiaries = list;
    this.statusMessage = list.length === 0 ?
      '暂无公开日记（写日记并公开共享后同步可见）' :
      list.length.toString() + ' 篇公开日记 · 可点赞评论';
  }

  private openSocial(item: DiaryEntry): void {
    const cloudId: string = item.cloudId !== undefined ? item.cloudId : '';
    if (cloudId.length === 0) {
      this.statusMessage = '该日记尚无云端 ID';
      return;
    }
    router.pushUrl({
      url: 'pages/DiarySocialPage',
      params: {
        cloudId: cloudId,
        title: item.title,
        content: item.content,
        location: item.location,
        date: item.date,
        owner: item.ownerNickname !== undefined ? item.ownerNickname : '旅友'
      }
    });
  }

  build() {
    Column() {
      this.header()
      this.navTabs()

      if (this.tab === 3) {
        FootprintMapPanel({ refreshTick: this.mapRefreshTick })
          .layoutWeight(1)
          .width('100%')
          .margin({ top: 12 })
      } else if (this.tab === 2) {
        if (this.sharedDiaries.length === 0) {
          Column() {
            Text('云端广场')
              .fontSize(20)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
            Text('公开日记会出现在这里，支持点赞与评论')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 10 })
              .textAlign(TextAlign.Center)
            Button('刷新广场')
              .height(44)
              .margin({ top: 28 })
              .padding({ left: 28, right: 28 })
              .borderRadius(22)
              .backgroundColor($r('app.color.brand_accent'))
              .fontColor(Color.White)
              .onClick(() => {
                this.loadPlaza();
              })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          List({ space: 14 }) {
            ForEach(this.sharedDiaries, (item: DiaryEntry) => {
              ListItem() {
                this.sharedCard(item)
              }
            }, (item: DiaryEntry) => item.id)
          }
          .width('100%')
          .layoutWeight(1)
          .margin({ top: 12 })
          .scrollBar(BarState.Off)
        }
      } else if (this.diaries.length === 0) {
        Column() {
          Text(this.tab === 1 ? '暂无收藏' : '开始写下第一篇')
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
          Text(this.tab === 1 ? '在日记中点收藏即可出现在这里' : '地点、故事与足迹，都会留在这里')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 10 })
            .textAlign(TextAlign.Center)
          if (this.tab === 0) {
            Button('写日记')
              .height(44)
              .padding({ left: 28, right: 28 })
              .margin({ top: 28 })
              .borderRadius(22)
              .backgroundColor($r('app.color.brand_primary'))
              .fontColor($r('app.color.text_on_dark'))
              .onClick(() => {
                router.pushUrl({ url: 'pages/DiaryEditorPage' });
              })
          }
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .padding({ left: 24, right: 24 })
      } else {
        List({ space: 14 }) {
          ForEach(this.diaries, (item: DiaryEntry) => {
            ListItem() {
              this.diaryCard(item)
            }
          }, (item: DiaryEntry) => item.id)
        }
        .width('100%')
        .layoutWeight(1)
        .margin({ top: 12 })
        .scrollBar(BarState.Off)
      }

      if (this.tab === 0 || this.tab === 1) {
        this.bottomBar()
      } else if (this.tab === 2) {
        Button('刷新广场')
          .width('100%')
          .height(44)
          .margin({ top: 10 })
          .borderRadius(22)
          .backgroundColor($r('app.color.brand_primary'))
          .fontColor(Color.White)
          .onClick(() => {
            this.loadPlaza();
          })
      }

      if (this.statusMessage.length > 0) {
        Text(this.statusMessage)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 8, bottom: 8 })
          .width('100%')
          .textAlign(TextAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .padding({ left: 22, right: 22, top: 12, bottom: 10 })
    .linearGradient({
      angle: 180,
      colors: [['#E8F0F0', 0.0], ['#F4F6F8', 0.28], ['#F4F6F8', 1.0]]
    })
  }

  @Builder
  header() {
    Column() {
      Row() {
        Column() {
          Text('旅忆')
            .fontSize(32)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.brand_primary'))
            .letterSpacing(2)
          Text('数字旅行记忆馆')
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Row() {
          if (this.loggedIn) {
            Text(this.userLabel.length > 0 ? this.userLabel : '已登录')
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .margin({ right: 10 })
              .maxLines(1)
              .constraintSize({ maxWidth: 72 })
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          } else {
            Text('登录')
              .fontSize(13)
              .fontColor($r('app.color.brand_primary'))
              .fontWeight(FontWeight.Medium)
              .margin({ right: 12 })
              .onClick(() => {
                router.pushUrl({ url: 'pages/AuthSignInPage' });
              })
          }
          Text('设置')
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
            .onClick(() => {
              router.pushUrl({ url: 'pages/StorageSettingsPage' });
            })
        }
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')

      Row() {
        Text(this.mode === StorageMode.LOCAL ? '本地' : '云端')
          .fontSize(11)
          .fontColor($r('app.color.brand_accent'))
          .fontWeight(FontWeight.Medium)
        Text(' · ')
          .fontSize(11)
          .fontColor($r('app.color.text_muted_light'))
        Text(this.mode === StorageMode.LOCAL ? '数据仅保存在本机' : (this.loggedIn ? '已连接云端' : '登录后可同步'))
          .fontSize(11)
          .fontColor($r('app.color.text_muted_light'))
        Blank()
        if (this.loggedIn) {
          Text('退出')
            .fontSize(11)
            .fontColor($r('app.color.text_muted_light'))
            .onClick(async () => {
              await AuthService.getInstance().signOut();
              this.refresh();
            })
        }
      }
      .width('100%')
      .margin({ top: 14 })
    }
    .width('100%')
    .margin({ bottom: 18 })
  }

  @Builder
  navTabs() {
    Row() {
      this.navItem('画廊', 0)
      this.navItem('收藏', 1)
      this.navItem('广场', 2)
      this.navItem('地图', 3)
    }
    .width('100%')
  }

  @Builder
  navItem(label: string, index: number) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontWeight(this.tab === index ? FontWeight.Medium : FontWeight.Regular)
        .fontColor(this.tab === index ? $r('app.color.brand_primary') : $r('app.color.text_secondary'))
      Column()
        .width(22)
        .height(3)
        .margin({ top: 8 })
        .borderRadius(2)
        .backgroundColor(this.tab === index ? $r('app.color.brand_accent') : Color.Transparent)
    }
    .layoutWeight(1)
    .padding({ top: 4, bottom: 4 })
    .onClick(() => {
      this.tab = index;
      if (index === 3) {
        this.mapRefreshTick = Date.now();
      }
      this.refresh();
    })
  }

  @Builder
  sharedCard(item: DiaryEntry) {
    Column() {
      Text(item.title.length > 0 ? item.title : '无标题日记')
        .fontSize(17)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      if (item.location.length > 0) {
        Text(item.location)
          .fontSize(13)
          .fontColor($r('app.color.brand_accent'))
          .margin({ top: 6 })
          .width('100%')
      }
      Text(item.content)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 8 })
        .maxLines(3)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .lineHeight(22)
        .width('100%')
      Row() {
        Text(item.date.length > 0 ? item.date : '')
          .fontSize(12)
          .fontColor($r('app.color.text_muted_light'))
        Blank()
        Text('点赞 · 评论')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.brand_accent'))
      }
      .width('100%')
      .margin({ top: 12 })
    }
    .width('100%')
    .padding({ left: 18, right: 18, top: 18, bottom: 16 })
    .backgroundColor($r('app.color.bg_card'))
    .borderRadius(16)
    .onClick(() => {
      this.openSocial(item);
    })
  }

  @Builder
  diaryCard(item: DiaryEntry) {
    Column() {
      Row() {
        Text(item.title.length > 0 ? item.title : '无标题日记')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        if (item.favorite) {
          Text('收藏')
            .fontSize(11)
            .fontColor($r('app.color.favorite'))
        }
      }
      .width('100%')

      if (item.location.length > 0) {
        Text(item.location)
          .fontSize(13)
          .fontColor($r('app.color.brand_accent'))
          .margin({ top: 8 })
      }

      Text(item.content)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 10 })
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .lineHeight(22)

      Row() {
        Text(item.date.length > 0 ? item.date : item.updatedAt.substring(0, 10))
          .fontSize(12)
          .fontColor($r('app.color.text_muted_light'))
        if (item.tags.length > 0) {
          Text('  ·  ' + item.tags.slice(0, 3).join(' · '))
            .fontSize(12)
            .fontColor($r('app.color.text_muted_light'))
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        } else {
          Blank()
        }
        Text(item.synced ? '已同步' : '本地')
          .fontSize(11)
          .fontColor($r('app.color.text_muted_light'))
      }
      .width('100%')
      .margin({ top: 14 })

      Row() {
        Text('生成回忆')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.brand_accent'))
          .padding({ right: 16, top: 8, bottom: 4 })
          .onClick(async () => {
            this.statusMessage = '端侧 AI 生成中…';
            this.statusMessage = await OnDeviceAIService.getInstance().summarizeDiary(item);
          })
        if (PuzzleChapterRegistry.resolveForDiary(item) !== undefined) {
          Text('闯关')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.brand_primary'))
            .padding({ top: 8, bottom: 4 })
            .onClick(() => {
              router.pushUrl({
                url: 'pages/GhostPuzzlePage',
                params: { diaryId: item.id }
              });
            })
        }
        Blank()
        Text('编辑')
          .fontSize(12)
          .fontColor($r('app.color.text_muted_light'))
          .padding({ top: 8, bottom: 4 })
          .onClick(() => {
            const params: DiaryRouteParams = new DiaryRouteParams();
            params.diaryId = item.id;
            router.pushUrl({
              url: 'pages/DiaryEditorPage',
              params: params
            });
          })
        if (item.cloudId !== undefined && item.cloudId.length > 0 && item.isPublic) {
          Text('互动')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.brand_accent'))
            .padding({ left: 14, top: 8, bottom: 4 })
            .onClick(() => {
              this.openSocial(item);
            })
        }
      }
      .width('100%')
      .margin({ top: 4 })
    }
    .width('100%')
    .padding({ left: 18, right: 18, top: 18, bottom: 16 })
    .backgroundColor($r('app.color.bg_card'))
    .borderRadius(16)
    .shadow({
      radius: 16,
      color: '#14000000',
      offsetX: 0,
      offsetY: 4
    })
  }

  @Builder
  bottomBar() {
    Row() {
      Button('写日记')
        .layoutWeight(1)
        .height(48)
        .borderRadius(24)
        .backgroundColor($r('app.color.brand_primary'))
        .fontColor($r('app.color.text_on_dark'))
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .onClick(() => {
          router.pushUrl({ url: 'pages/DiaryEditorPage' });
        })
      if (this.mode === StorageMode.CLOUD) {
        Button('同步')
          .width(88)
          .height(48)
          .margin({ left: 10 })
          .borderRadius(24)
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.brand_primary'))
          .border({ width: 1.5, color: $r('app.color.brand_primary') })
          .onClick(async () => {
            if (!AuthService.getInstance().isLoggedIn()) {
              this.statusMessage = '请先登录';
              router.pushUrl({ url: 'pages/AuthSignInPage' });
              return;
            }
            const store: DiaryStorageService = DiaryStorageService.getInstance();
            if (!store.isReady()) {
              return;
            }
            const result = await store.syncToCloud();
            this.statusMessage = result.message;
            this.refresh();
          })
      }
    }
    .width('100%')
    .margin({ top: 14, bottom: 4 })
  }
}
