import { router } from '@kit.ArkUI';
import { DiaryEntry } from '../model/DiaryModels';
import { DiaryStorageService } from '../services/storage/DiaryStorageService';
import { PlaceHit, PlaceLookupService } from '../services/PlaceLookupService';
import { DiaryAiAssist, OnDeviceAIService } from '../services/OnDeviceAIService';

/**
 * 写/编辑日记 — 简洁表单（保存时走端侧 AI 打标 + 闯关推荐）
 */
@Entry
@Component
struct DiaryEditorPage {
  @State diaryId: string = '';
  @State title: string = '';
  @State dateText: string = '';
  @State content: string = '';
  @State location: string = '';
  @State tagsText: string = '';
  @State latitude: number = 0;
  @State longitude: number = 0;
  @State hasCoords: boolean = false;
  @State isPublic: boolean = true;
  @State favorite: boolean = false;
  @State status: string = '';
  @State isEdit: boolean = false;
  @State placeHits: PlaceHit[] = [];
  @State showManual: boolean = false;
  @State manualLat: string = '';
  @State manualLng: string = '';
  @State aiBusy: boolean = false;
  @State aiReason: string = '';
  @State memoirText: string = '';
  @State chapterTitle: string = '';
  @State canOpenPuzzle: boolean = false;

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>;
    if (params !== undefined && params['diaryId'] !== undefined) {
      this.diaryId = String(params['diaryId']);
    }
    const store: DiaryStorageService = DiaryStorageService.getInstance();
    if (this.diaryId.length > 0) {
      const found: DiaryEntry | undefined = store.getDiary(this.diaryId);
      if (found !== undefined) {
        this.isEdit = true;
        this.title = found.title;
        this.dateText = found.date.length > 0 ? found.date : found.createdAt.substring(0, 10);
        this.content = found.content;
        this.location = found.location;
        this.tagsText = found.tags.join(', ');
        if (found.latitude !== undefined && found.longitude !== undefined) {
          this.latitude = found.latitude;
          this.longitude = found.longitude;
          this.hasCoords = true;
        }
        this.isPublic = found.isPublic;
        this.favorite = found.favorite;
        return;
      }
    }
    const draft: DiaryEntry = store.createDraft();
    this.diaryId = draft.id;
    this.dateText = draft.date;
  }

  build() {
    Column() {
      Row() {
        Text('‹ 返回')
          .fontSize(16)
          .fontColor($r('app.color.brand_primary'))
          .onClick(() => router.back())
        Blank()
        Text(this.isEdit ? '编辑' : '新建')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
        Blank()
        Text('保存')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.brand_accent'))
          .onClick(async () => {
            await this.onSave();
          })
      }
      .width('100%')
      .padding({ left: 4, right: 4, bottom: 8 })

      Scroll() {
        Column() {
          TextInput({ placeholder: '旅行标题', text: this.title })
            .height(52)
            .fontSize(22)
            .fontWeight(FontWeight.Medium)
            .backgroundColor(Color.Transparent)
            .placeholderColor($r('app.color.text_muted_light'))
            .onChange((v: string) => {
              this.title = v;
            })

          TextInput({ placeholder: '日期 YYYY-MM-DD', text: this.dateText })
            .height(40)
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .backgroundColor(Color.Transparent)
            .margin({ top: 4 })
            .onChange((v: string) => {
              this.dateText = v;
            })

          Divider().color($r('app.color.divider')).margin({ top: 12, bottom: 16 })

          Text('地点')
            .fontSize(12)
            .fontColor($r('app.color.text_muted_light'))
          TextInput({ placeholder: '故宫、洱海、东方明珠…', text: this.location })
            .height(44)
            .margin({ top: 6 })
            .backgroundColor($r('app.color.bg_card'))
            .borderRadius(12)
            .padding({ left: 14, right: 14 })
            .onChange((v: string) => {
              this.location = v;
            })

          Row() {
            Button('搜索')
              .layoutWeight(1)
              .height(40)
              .borderRadius(20)
              .backgroundColor($r('app.color.brand_primary'))
              .fontColor($r('app.color.text_on_dark'))
              .onClick(() => {
                this.placeHits = PlaceLookupService.getInstance().search(this.location);
                this.status = this.placeHits.length === 0 ? '未找到，可手动填经纬度' : '';
              })
            Button(this.showManual ? '收起' : '经纬度')
              .layoutWeight(1)
              .height(40)
              .margin({ left: 10 })
              .borderRadius(20)
              .backgroundColor($r('app.color.chip_bg'))
              .fontColor($r('app.color.text_primary'))
              .onClick(() => {
                this.showManual = !this.showManual;
              })
          }
          .width('100%')
          .margin({ top: 10 })

          if (this.placeHits.length > 0) {
            Column() {
              ForEach(this.placeHits, (hit: PlaceHit) => {
                Row() {
                  Column() {
                    Text(hit.name)
                      .fontSize(15)
                      .fontColor($r('app.color.text_primary'))
                    Text(hit.type)
                      .fontSize(12)
                      .fontColor($r('app.color.text_secondary'))
                      .margin({ top: 2 })
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                  Text('选用')
                    .fontSize(13)
                    .fontColor($r('app.color.brand_accent'))
                    .fontWeight(FontWeight.Medium)
                    .onClick(() => {
                      this.location = hit.name;
                      this.latitude = hit.latitude;
                      this.longitude = hit.longitude;
                      this.hasCoords = true;
                      this.placeHits = [];
                      this.status = '';
                    })
                }
                .width('100%')
                .padding({ top: 12, bottom: 12 })
              }, (hit: PlaceHit) => hit.name + hit.latitude.toString())
            }
            .width('100%')
            .padding({ left: 14, right: 14 })
            .margin({ top: 10 })
            .backgroundColor($r('app.color.bg_card'))
            .borderRadius(12)
          }

          if (this.showManual) {
            Row() {
              TextInput({ placeholder: '纬度', text: this.manualLat })
                .layoutWeight(1)
                .height(40)
                .backgroundColor($r('app.color.bg_card'))
                .borderRadius(10)
                .onChange((v: string) => {
                  this.manualLat = v;
                })
              TextInput({ placeholder: '经度', text: this.manualLng })
                .layoutWeight(1)
                .height(40)
                .margin({ left: 8 })
                .backgroundColor($r('app.color.bg_card'))
                .borderRadius(10)
                .onChange((v: string) => {
                  this.manualLng = v;
                })
            }
            .width('100%')
            .margin({ top: 10 })
            Button('应用坐标')
              .width('100%')
              .height(40)
              .margin({ top: 8 })
              .borderRadius(20)
              .backgroundColor($r('app.color.chip_bg'))
              .fontColor($r('app.color.text_primary'))
              .onClick(() => {
                const lat: number = Number.parseFloat(this.manualLat);
                const lng: number = Number.parseFloat(this.manualLng);
                if (Number.isNaN(lat) || Number.isNaN(lng)) {
                  this.status = '经纬度格式不正确';
                  return;
                }
                this.latitude = lat;
                this.longitude = lng;
                this.hasCoords = true;
                this.status = '';
              })
          }

          if (this.hasCoords) {
            Text('已定位 · ' + this.latitude.toFixed(4) + ', ' + this.longitude.toFixed(4))
              .fontSize(12)
              .fontColor($r('app.color.brand_accent'))
              .margin({ top: 10 })
          }

          Text('标签')
            .fontSize(12)
            .fontColor($r('app.color.text_muted_light'))
            .margin({ top: 22 })
          TextInput({ placeholder: '可手动填；保存时端侧 AI 会自动补全', text: this.tagsText })
            .height(44)
            .margin({ top: 6 })
            .backgroundColor($r('app.color.bg_card'))
            .borderRadius(12)
            .padding({ left: 14, right: 14 })
            .onChange((v: string) => {
              this.tagsText = v;
            })

          Text('正文')
            .fontSize(12)
            .fontColor($r('app.color.text_muted_light'))
            .margin({ top: 22 })
          TextArea({ placeholder: '写下旅途故事…', text: this.content })
            .height(200)
            .margin({ top: 6 })
            .backgroundColor($r('app.color.bg_card'))
            .borderRadius(12)
            .padding(14)
            .onChange((v: string) => {
              this.content = v;
            })

          Row() {
            Button(this.aiBusy ? '分析中…' : '端侧 AI 分析')
              .layoutWeight(1)
              .height(40)
              .borderRadius(20)
              .backgroundColor($r('app.color.brand_accent'))
              .fontColor($r('app.color.text_on_dark'))
              .enabled(!this.aiBusy)
              .onClick(async () => {
                await this.runAiAssist();
              })
            Button('生成回忆')
              .layoutWeight(1)
              .height(40)
              .margin({ left: 10 })
              .borderRadius(20)
              .backgroundColor($r('app.color.chip_bg'))
              .fontColor($r('app.color.text_primary'))
              .enabled(!this.aiBusy)
              .onClick(async () => {
                await this.runMemoir();
              })
          }
          .width('100%')
          .margin({ top: 16 })

          if (this.aiReason.length > 0) {
            Text(this.aiReason)
              .fontSize(12)
              .fontColor($r('app.color.brand_accent'))
              .width('100%')
              .margin({ top: 10 })
          }
          if (this.chapterTitle.length > 0) {
            Text('推荐闯关 · ' + this.chapterTitle)
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.brand_primary'))
              .width('100%')
              .margin({ top: 6 })
          }
          if (this.memoirText.length > 0) {
            Text(this.memoirText)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .lineHeight(20)
              .width('100%')
              .padding(12)
              .margin({ top: 10 })
              .backgroundColor($r('app.color.bg_card'))
              .borderRadius(12)
          }
          if (this.canOpenPuzzle) {
            Button('去闯关')
              .width('100%')
              .height(44)
              .margin({ top: 12 })
              .borderRadius(22)
              .backgroundColor($r('app.color.brand_primary'))
              .fontColor($r('app.color.text_on_dark'))
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/GhostPuzzlePage',
                  params: { diaryId: this.diaryId }
                });
              })
          }

          Column() {
            Row() {
              Text('公开共享')
                .fontSize(15)
                .fontColor($r('app.color.text_primary'))
                .layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.isPublic })
                .selectedColor($r('app.color.brand_accent'))
                .onChange((isOn: boolean) => {
                  this.isPublic = isOn;
                })
            }
            .width('100%')
            .height(48)

            Divider().color($r('app.color.divider'))

            Row() {
              Text('加入收藏')
                .fontSize(15)
                .fontColor($r('app.color.text_primary'))
                .layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.favorite })
                .selectedColor($r('app.color.brand_accent'))
                .onChange((isOn: boolean) => {
                  this.favorite = isOn;
                })
            }
            .width('100%')
            .height(48)
          }
          .width('100%')
          .padding({ left: 14, right: 14 })
          .margin({ top: 22 })
          .backgroundColor($r('app.color.bg_card'))
          .borderRadius(12)

          if (this.isEdit) {
            Text('删除日记')
              .width('100%')
              .fontSize(15)
              .fontColor($r('app.color.danger'))
              .textAlign(TextAlign.Center)
              .margin({ top: 28, bottom: 8 })
              .onClick(async () => {
                this.status = await DiaryStorageService.getInstance().deleteDiary(this.diaryId);
                setTimeout(() => {
                  router.back();
                }, 400);
              })
          }

          if (this.status.length > 0) {
            Text(this.status)
              .fontSize(13)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 16 })
              .width('100%')
          }

          Blank().height(40)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .padding({ left: 22, right: 22, top: 12 })
    .backgroundColor($r('app.color.bg_canvas'))
  }

  private parseTags(raw: string): string[] {
    if (raw.trim().length === 0) {
      return [];
    }
    const parts: string[] = raw.split(',');
    const tags: string[] = [];
    for (let i = 0; i < parts.length; i++) {
      const t: string = parts[i].trim();
      if (t.length > 0) {
        tags.push(t);
      }
    }
    return tags;
  }

  private applyAssist(assist: DiaryAiAssist): void {
    this.tagsText = assist.tags.join(', ');
    this.aiReason = assist.reason + ' · ' + assist.engine;
    this.chapterTitle = assist.chapterTitle;
    this.canOpenPuzzle = assist.chapterId.length > 0;
    this.status = assist.chapterHint;
  }

  private async runAiAssist(): Promise<DiaryAiAssist | undefined> {
    if (this.content.trim().length === 0 && this.location.trim().length === 0) {
      this.status = '请先填写地点或正文，再分析';
      return undefined;
    }
    this.aiBusy = true;
    try {
      const assist: DiaryAiAssist = await OnDeviceAIService.getInstance().assistDiary(
        this.title.trim(),
        this.content.trim(),
        this.location.trim(),
        this.parseTags(this.tagsText)
      );
      this.applyAssist(assist);
      return assist;
    } finally {
      this.aiBusy = false;
    }
  }

  private async runMemoir(): Promise<void> {
    if (this.content.trim().length === 0) {
      this.status = '请先填写正文';
      return;
    }
    this.aiBusy = true;
    try {
      const draft: DiaryEntry = {
        id: this.diaryId,
        title: this.title.trim(),
        content: this.content.trim(),
        date: this.dateText,
        location: this.location.trim(),
        imageUris: [],
        tags: this.parseTags(this.tagsText),
        weather: '',
        mood: '',
        isPublic: this.isPublic,
        favorite: this.favorite,
        createdAt: '',
        updatedAt: '',
        synced: false
      };
      this.memoirText = await OnDeviceAIService.getInstance().summarizeDiary(draft);
      const assist: DiaryAiAssist = await OnDeviceAIService.getInstance().assistDiary(
        draft.title, draft.content, draft.location, draft.tags
      );
      this.applyAssist(assist);
    } finally {
      this.aiBusy = false;
    }
  }

  private async onSave(): Promise<void> {
    if (this.content.trim().length === 0) {
      this.status = '请填写日记内容';
      return;
    }
    if (this.location.trim().length === 0) {
      this.status = '请填写地点';
      return;
    }
    const assist: DiaryAiAssist | undefined = await this.runAiAssist();
    const store: DiaryStorageService = DiaryStorageService.getInstance();
    let entry: DiaryEntry | undefined = store.getDiary(this.diaryId);
    if (entry === undefined) {
      entry = store.createDraft();
      entry.id = this.diaryId;
    }
    entry.title = this.title.trim();
    entry.content = this.content.trim();
    entry.location = this.location.trim();
    entry.date = this.dateText.trim().length > 0 ? this.dateText.trim() : entry.createdAt.substring(0, 10);
    entry.tags = assist !== undefined ? assist.tags : this.parseTags(this.tagsText);
    this.tagsText = entry.tags.join(', ');
    if (this.hasCoords) {
      entry.latitude = this.latitude;
      entry.longitude = this.longitude;
    } else {
      entry.latitude = undefined;
      entry.longitude = undefined;
    }
    entry.isPublic = this.isPublic;
    entry.favorite = this.favorite;
    if (!this.hasCoords) {
      const autoHits: PlaceHit[] = PlaceLookupService.getInstance().search(entry.location);
      if (autoHits.length > 0) {
        entry.latitude = autoHits[0].latitude;
        entry.longitude = autoHits[0].longitude;
        this.latitude = entry.latitude as number;
        this.longitude = entry.longitude as number;
        this.hasCoords = true;
      }
    }
    const saveMsg: string = await store.saveDiary(entry);
    if (assist !== undefined && assist.chapterTitle.length > 0) {
      this.status = saveMsg + ' · AI 已打标并推荐「' + assist.chapterTitle + '」';
      this.canOpenPuzzle = true;
    } else {
      this.status = saveMsg + ' · 端侧 AI 已补全标签';
    }
    if (!this.canOpenPuzzle) {
      setTimeout(() => {
        router.back();
      }, 450);
    }
  }
}
