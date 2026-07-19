import { router } from '@kit.ArkUI';
import { DiaryEntry } from '../model/DiaryModels';
import { PuzzleChapter, PuzzleLevel } from '../model/PuzzleModels';
import { DiaryStorageService } from '../services/storage/DiaryStorageService';
import { PuzzleChapterRegistry } from '../services/puzzle/PuzzleChapterRegistry';
import { PuzzleProgressStore } from '../services/puzzle/PuzzleProgressStore';

const LOG_BLOCK: string =
  '[2024-10-26 01:15:23] 192.168.1.1 GET /index.html\n' +
  '[2024-10-26 01:16:45] 88.14.23.101 POST /login\n' +
  '[2024-10-26 01:18:02] 192.168.1.1 GET /style.css\n' +
  '[2024-10-26 02:44:11] 10.0.0.5 GET /api/ping\n' +
  '[2024-10-26 03:00:00] 207.46.13.13 GET /admin.php\n' +
  '[2024-10-26 03:01:02] 192.168.1.1 GET /favicon.ico';

/**
 * 幽灵日记闯关页（原生 CRT 风，避免 WebView loadData 空白）
 */
@Entry
@Component
struct GhostPuzzlePage {
  @State diaryId: string = '';
  @State pageTitle: string = '幽灵日记';
  @State status: string = '加载中…';
  @State diaryLabel: string = '';
  @State currentLevel: number = 0;
  @State answerInput: string = '';
  @State feedback: string = '';
  @State feedbackOk: boolean = false;
  @State showHint: boolean = false;
  @State showLearn: boolean = false;
  @State chapterDone: boolean = false;
  @State ready: boolean = false;
  private chapter: PuzzleChapter | undefined = undefined;

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>;
    if (params !== undefined && params['diaryId'] !== undefined) {
      this.diaryId = String(params['diaryId']);
    }
    this.bootstrap();
  }

  private async bootstrap(): Promise<void> {
    const store: DiaryStorageService = DiaryStorageService.getInstance();
    const entry: DiaryEntry | undefined = store.getDiary(this.diaryId);
    if (entry === undefined) {
      this.status = '找不到对应日记';
      return;
    }
    this.chapter = PuzzleChapterRegistry.resolveForDiary(entry);
    if (this.chapter === undefined) {
      this.status = '该地点暂无幽灵章节（试试大理/故宫/西安/丽江/楚汉/西湖/敦煌/上海/潮汕/深圳）';
      return;
    }
    this.pageTitle = this.chapter.title;
    this.diaryLabel = entry.title.length > 0 ? entry.title : entry.location;
    const progressStore: PuzzleProgressStore = PuzzleProgressStore.getInstance();
    const startLevel: number = (await progressStore.getProgress(this.chapter.id)).currentLevel;
    this.currentLevel = startLevel >= this.chapter.levels.length ? this.chapter.levels.length : startLevel;
    this.chapterDone = startLevel >= this.chapter.levels.length;
    this.ready = true;
    this.status = '';
    this.resetInput();
  }

  private resetInput(): void {
    this.answerInput = '';
    this.feedback = '';
    this.feedbackOk = false;
    this.showHint = false;
    this.showLearn = false;
  }

  private norm(s: string): string {
    return s.trim().toLowerCase().replace(/\s+/g, '');
  }

  private activeLevel(): PuzzleLevel | undefined {
    if (this.chapter === undefined || this.chapterDone) {
      return undefined;
    }
    if (this.currentLevel < 0 || this.currentLevel >= this.chapter.levels.length) {
      return undefined;
    }
    return this.chapter.levels[this.currentLevel];
  }

  private submitAnswer(): void {
    const lv: PuzzleLevel | undefined = this.activeLevel();
    if (lv === undefined || this.chapter === undefined) {
      return;
    }
    const val: string = this.norm(this.answerInput);
    if (val.length === 0) {
      this.feedbackOk = false;
      this.feedback = '请输入答案。';
      return;
    }
    let ok: boolean = false;
    for (let i = 0; i < lv.answers.length; i++) {
      if (this.norm(lv.answers[i]) === val) {
        ok = true;
        break;
      }
    }
    if (!ok) {
      this.feedbackOk = false;
      this.feedback = '不对。重读上方百科与故事，或点「线索」。';
      this.showLearn = false;
      return;
    }
    this.feedbackOk = true;
    this.feedback = '正确。记忆层已解锁。';
    this.showLearn = true;
    PuzzleProgressStore.getInstance().markLevelDone(
      this.chapter.id,
      this.currentLevel,
      this.chapter.levels.length
    ).then((p) => {
      if (p.completed) {
        this.chapterDone = true;
        this.status = '章节已完成';
      }
    });
    setTimeout(() => {
      this.currentLevel = this.currentLevel + 1;
      if (this.chapter !== undefined && this.currentLevel >= this.chapter.levels.length) {
        this.chapterDone = true;
      }
      this.resetInput();
    }, 900);
  }

  private showLevelHint(): void {
    const lv: PuzzleLevel | undefined = this.activeLevel();
    if (lv === undefined) {
      return;
    }
    this.showHint = true;
    this.feedbackOk = false;
    this.feedback = '线索：' + lv.hint;
  }

  /** 通关后返回记忆馆首页（replace，避免栈异常卡住） */
  private leavePuzzle(): void {
    router.replaceUrl({ url: 'pages/Index' });
  }

  @Builder
  doneLevelCard(lv: PuzzleLevel) {
    Column() {
      Text(lv.title + ' · 已通过')
        .fontSize(13)
        .fontColor('#6A6A6A')
        .width('100%')
    }
    .width('100%')
    .padding(14)
    .margin({ bottom: 10 })
    .backgroundColor('#111111')
    .borderRadius(8)
    .border({ width: 1, color: '#333333' })
  }

  @Builder
  activeLevelCard(lv: PuzzleLevel) {
    Column() {
      Text(lv.title)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFF66')
        .width('100%')
        .margin({ bottom: 8 })

      if (lv.story.length > 0) {
        Text(lv.story)
          .fontSize(12)
          .fontColor('#C8FFC8')
          .fontStyle(FontStyle.Italic)
          .lineHeight(20)
          .width('100%')
          .padding({ left: 8 })
          .border({ width: { left: 2 }, color: '#3A7A3A' })
          .margin({ bottom: 10 })
      }

      if (lv.lore.length > 0) {
        Text(lv.lore)
          .fontSize(11)
          .fontColor('#7EC8E8')
          .lineHeight(18)
          .width('100%')
          .padding(10)
          .backgroundColor('#0A2535')
          .borderRadius(6)
          .border({ width: 1, color: '#1A4A6A' })
          .margin({ bottom: 10 })
      }

      Text(lv.prompt)
        .fontSize(13)
        .fontColor('#B8FFB8')
        .width('100%')
        .margin({ bottom: 10 })

      if (lv.type === 'log') {
        Text(LOG_BLOCK)
          .fontSize(11)
          .fontColor('#88FF88')
          .fontFamily('monospace')
          .width('100%')
          .padding(10)
          .backgroundColor('#050505')
          .borderRadius(4)
          .border({ width: 1, color: '#1A3A1A' })
          .margin({ bottom: 10 })
      }

      TextInput({ placeholder: '输入答案…', text: this.answerInput })
        .width('100%')
        .height(44)
        .fontColor('#00FF41')
        .placeholderColor('#3A6A3A')
        .backgroundColor('#000000')
        .borderRadius(4)
        .border({ width: 1, color: '#00FF41' })
        .onChange((v: string) => {
          this.answerInput = v;
        })

      Row() {
        Button('确认')
          .fontSize(14)
          .fontColor('#00FF41')
          .backgroundColor('#001A00')
          .border({ width: 1, color: '#00FF41' })
          .borderRadius(4)
          .height(36)
          .margin({ right: 8, top: 10 })
          .onClick(() => {
            this.submitAnswer();
          })
        Button('线索')
          .fontSize(14)
          .fontColor('#AAAAAA')
          .backgroundColor('#111111')
          .border({ width: 1, color: '#555555' })
          .borderRadius(4)
          .height(36)
          .margin({ top: 10 })
          .onClick(() => {
            this.showLevelHint();
          })
      }

      if (this.feedback.length > 0) {
        Text(this.feedback)
          .fontSize(12)
          .fontColor(this.feedbackOk ? '#7FFF7F' : '#FF5555')
          .width('100%')
          .margin({ top: 8 })
      }

      if (this.showLearn && lv.learnFact.length > 0) {
        Text('✦ 知识解锁：' + lv.learnFact)
          .fontSize(11)
          .fontColor('#E8D878')
          .width('100%')
          .padding(8)
          .margin({ top: 8 })
          .backgroundColor('#2A2208')
          .borderRadius(4)
          .border({ width: 1, color: '#6A5A1A' })
      }
    }
    .width('100%')
    .padding(14)
    .margin({ bottom: 14 })
    .backgroundColor('#0A1A0A')
    .borderRadius(8)
    .border({ width: 1, color: '#1A5C1A' })
  }

  build() {
    Column() {
      Row() {
        Text('‹ 返回')
          .fontSize(16)
          .fontColor('#2A9D8F')
          .padding({ left: 8, right: 12, top: 10, bottom: 10 })
          .onClick(() => {
            this.leavePuzzle();
          })
        Text(this.pageTitle)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#15202B')
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .width('100%')
      .padding({ left: 4, right: 4, bottom: 8 })

      if (!this.ready) {
        Text(this.status)
          .fontSize(14)
          .fontColor('#5B6B76')
          .margin({ top: 40 })
          .width('100%')
          .textAlign(TextAlign.Center)
          .layoutWeight(1)
      } else if (this.chapter !== undefined) {
        Scroll() {
          Column() {
            Text('GHOST_IN_THE_BLOG.EXE · 记忆迷宫 · 玩中学模式')
              .fontSize(11)
              .fontColor('#66FF66')
              .width('100%')
              .margin({ bottom: 4 })
            Text('绑定日记：' + this.diaryLabel)
              .fontSize(11)
              .fontColor('#66FF66')
              .width('100%')
              .margin({ bottom: 10 })

            Text(this.chapter.title)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#00FF41')
              .width('100%')
              .margin({ bottom: 4 })
            Text(this.chapter.subtitle + ' · 共 ' + this.chapter.levels.length.toString() + ' 关')
              .fontSize(12)
              .fontColor('#7CFC7C')
              .width('100%')
              .margin({ bottom: 10 })

            Text('进度：' + Math.min(this.currentLevel, this.chapter.levels.length).toString() +
              '/' + this.chapter.levels.length.toString())
              .fontSize(11)
              .fontColor('#5A8A5A')
              .width('100%')
              .margin({ bottom: 12 })

            if (!this.chapterDone && this.chapter.prologue.length > 0) {
              Text(this.chapter.prologue)
                .fontSize(12)
                .fontColor('#9FDF9F')
                .lineHeight(20)
                .width('100%')
                .padding(12)
                .backgroundColor('#0A280A')
                .borderRadius(8)
                .border({ width: 1, color: '#2A6A2A', style: BorderStyle.Dashed })
                .margin({ bottom: 16 })
            }

            if (this.chapterDone) {
              Text('章节回响已确认')
                .fontSize(16)
                .fontColor('#FFFF66')
                .width('100%')
                .margin({ bottom: 12 })
              if (this.chapter.epilogue.length > 0) {
                Text(this.chapter.epilogue)
                  .fontSize(12)
                  .fontColor('#9FDF9F')
                  .lineHeight(20)
                  .width('100%')
                  .padding(14)
                  .backgroundColor('#0A280A')
                  .borderRadius(8)
                  .border({ width: 1, color: '#2A6A2A' })
                  .margin({ bottom: 12 })
              }
              Text('UNLOCKED · ' + this.chapter.title)
                .fontSize(11)
                .fontColor('#FFFF66')
                .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                .border({ width: 1, color: '#FFFF66' })
                .margin({ top: 8, bottom: 20 })

              Button('返回记忆馆')
                .width('100%')
                .height(48)
                .borderRadius(24)
                .backgroundColor('#2A9D8F')
                .fontColor(Color.White)
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .onClick(() => {
                  this.leavePuzzle();
                })
            } else {
              ForEach(this.chapter.levels, (lv: PuzzleLevel, idx: number) => {
                if (idx < this.currentLevel) {
                  this.doneLevelCard(lv);
                } else if (idx === this.currentLevel) {
                  this.activeLevelCard(lv);
                }
              }, (lv: PuzzleLevel) => lv.id)
            }
          }
          .width('100%')
          .padding({ left: 4, right: 4, top: 8, bottom: 32 })
        }
        .layoutWeight(1)
        .width('100%')
        .backgroundColor('#0A0A0A')
        .borderRadius(12)
        .scrollBar(BarState.Off)
      }

      if (this.chapterDone && this.ready) {
        Button('章节已完成 · 点此返回')
          .width('100%')
          .height(44)
          .margin({ top: 8, bottom: 8 })
          .borderRadius(22)
          .backgroundColor('#2A9D8F')
          .fontColor(Color.White)
          .fontSize(14)
          .onClick(() => {
            this.leavePuzzle();
          })
      } else if (this.status.length > 0 && this.ready) {
        Text(this.status)
          .fontSize(12)
          .fontColor('#2A9D8F')
          .width('100%')
          .textAlign(TextAlign.Center)
          .margin({ top: 6, bottom: 8 })
      }
    }
    .width('100%')
    .height('100%')
    .padding({ left: 12, right: 12, top: 12 })
    .backgroundColor('#F4F6F8')
  }
}
