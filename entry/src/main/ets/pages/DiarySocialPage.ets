import { router } from '@kit.ArkUI';
import { DiaryComment } from '../model/SocialModels';
import { DiaryStorageService } from '../services/storage/DiaryStorageService';
import { AuthService } from '../services/auth/AuthService';

/**
 * 云端日记详情：点赞 + 评论（增删查）
 */
@Entry
@Component
struct DiarySocialPage {
  @State cloudId: string = '';
  @State title: string = '';
  @State content: string = '';
  @State location: string = '';
  @State dateText: string = '';
  @State owner: string = '旅友';
  @State likeCount: number = 0;
  @State likedByMe: boolean = false;
  @State comments: DiaryComment[] = [];
  @State commentInput: string = '';
  @State status: string = '';
  @State busy: boolean = false;
  @State myUserId: string = '';

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>;
    if (params !== undefined) {
      if (params['cloudId'] !== undefined) {
        this.cloudId = String(params['cloudId']);
      }
      if (params['title'] !== undefined) {
        this.title = String(params['title']);
      }
      if (params['content'] !== undefined) {
        this.content = String(params['content']);
      }
      if (params['location'] !== undefined) {
        this.location = String(params['location']);
      }
      if (params['date'] !== undefined) {
        this.dateText = String(params['date']);
      }
      if (params['owner'] !== undefined) {
        this.owner = String(params['owner']);
      }
    }
    this.myUserId = AuthService.getInstance().getUserId();
    this.reloadSocial();
  }

  private async reloadSocial(): Promise<void> {
    if (this.cloudId.length === 0) {
      this.status = '缺少云端日记 ID';
      return;
    }
    const store: DiaryStorageService = DiaryStorageService.getInstance();
    const like = await store.getLikeState(this.cloudId);
    this.likeCount = like.likeCount;
    this.likedByMe = like.likedByMe;
    this.comments = await store.listComments(this.cloudId);
  }

  private async onToggleLike(): Promise<void> {
    if (!AuthService.getInstance().isLoggedIn()) {
      this.status = '请先登录再点赞';
      router.pushUrl({ url: 'pages/AuthSignInPage' });
      return;
    }
    this.busy = true;
    const ok: boolean = await DiaryStorageService.getInstance()
      .toggleCloudLike(this.cloudId, this.likedByMe);
    this.busy = false;
    if (!ok) {
      this.status = '点赞失败，请检查网络与登录';
      return;
    }
    await this.reloadSocial();
    this.status = this.likedByMe ? '已点赞' : '已取消点赞';
  }

  private async onSendComment(): Promise<void> {
    if (!AuthService.getInstance().isLoggedIn()) {
      this.status = '请先登录再评论';
      router.pushUrl({ url: 'pages/AuthSignInPage' });
      return;
    }
    if (this.commentInput.trim().length === 0) {
      this.status = '请输入评论内容';
      return;
    }
    this.busy = true;
    const ok: boolean = await DiaryStorageService.getInstance()
      .addComment(this.cloudId, this.commentInput);
    this.busy = false;
    if (!ok) {
      this.status = '评论失败';
      return;
    }
    this.commentInput = '';
    this.status = '评论已发布';
    await this.reloadSocial();
  }

  private async onDeleteComment(id: string): Promise<void> {
    this.busy = true;
    const ok: boolean = await DiaryStorageService.getInstance().deleteComment(id);
    this.busy = false;
    this.status = ok ? '评论已删除' : '删除失败';
    await this.reloadSocial();
  }

  build() {
    Column() {
      Row() {
        Text('‹ 返回')
          .fontSize(16)
          .fontColor('#2A9D8F')
          .padding({ left: 4, right: 12, top: 8, bottom: 8 })
          .onClick(() => router.back())
        Text('云端日记')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#15202B')
          .layoutWeight(1)
      }
      .width('100%')

      Scroll() {
        Column() {
          Text(this.title.length > 0 ? this.title : '无标题')
            .fontSize(22)
            .fontWeight(FontWeight.Medium)
            .fontColor('#15202B')
            .width('100%')
          Text((this.location.length > 0 ? this.location + '  ·  ' : '') +
            (this.dateText.length > 0 ? this.dateText : '') + '  ·  ' + this.owner)
            .fontSize(13)
            .fontColor('#2A9D8F')
            .margin({ top: 8 })
            .width('100%')
          Text(this.content)
            .fontSize(15)
            .fontColor('#5B6B76')
            .lineHeight(24)
            .margin({ top: 16 })
            .width('100%')

          Row() {
            Button(this.likedByMe ? '已赞 · ' + this.likeCount.toString() :
              '点赞 · ' + this.likeCount.toString())
              .height(40)
              .borderRadius(20)
              .backgroundColor(this.likedByMe ? '#2A9D8F' : '#E0F2F1')
              .fontColor(this.likedByMe ? Color.White : '#1B3A4B')
              .enabled(!this.busy)
              .onClick(() => {
                this.onToggleLike();
              })
            Blank()
            Text('刷新')
              .fontSize(13)
              .fontColor('#2A9D8F')
              .onClick(() => {
                this.reloadSocial();
              })
          }
          .width('100%')
          .margin({ top: 22 })

          Text('评论 · ' + this.comments.length.toString())
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#15202B')
            .margin({ top: 28 })
            .width('100%')

          TextInput({ placeholder: '说点什么…', text: this.commentInput })
            .height(44)
            .margin({ top: 12 })
            .backgroundColor(Color.White)
            .borderRadius(12)
            .padding({ left: 14, right: 14 })
            .onChange((v: string) => {
              this.commentInput = v;
            })
          Button(this.busy ? '提交中…' : '发布评论')
            .width('100%')
            .height(44)
            .margin({ top: 10 })
            .borderRadius(22)
            .backgroundColor('#1B3A4B')
            .fontColor(Color.White)
            .enabled(!this.busy)
            .onClick(() => {
              this.onSendComment();
            })

          ForEach(this.comments, (c: DiaryComment) => {
            Column() {
              Row() {
                Text(c.nickname)
                  .fontSize(13)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#1B3A4B')
                Blank()
                Text(c.createdAt.length >= 16 ? c.createdAt.substring(0, 16).replace('T', ' ') : c.createdAt)
                  .fontSize(11)
                  .fontColor('#8A9AA6')
              }
              .width('100%')
              Text(c.content)
                .fontSize(14)
                .fontColor('#5B6B76')
                .margin({ top: 6 })
                .width('100%')
              if (c.userId === this.myUserId && this.myUserId.length > 0) {
                Text('删除')
                  .fontSize(12)
                  .fontColor('#C45C5C')
                  .margin({ top: 8 })
                  .onClick(() => {
                    this.onDeleteComment(c.id);
                  })
              }
            }
            .width('100%')
            .padding(14)
            .margin({ top: 10 })
            .backgroundColor(Color.White)
            .borderRadius(12)
          }, (c: DiaryComment) => c.id)

          if (this.status.length > 0) {
            Text(this.status)
              .fontSize(12)
              .fontColor('#2A9D8F')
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
    }
    .width('100%')
    .height('100%')
    .padding({ left: 22, right: 22, top: 12 })
    .backgroundColor('#F4F6F8')
  }
}
