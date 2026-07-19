import { router } from '@kit.ArkUI';
import { StorageMode } from '../model/DiaryModels';
import { DiaryStorageService } from '../services/storage/DiaryStorageService';
import { CloudConfigDefaults } from '../services/storage/CloudConfigDefaults';
import { CloudDiaryStore } from '../services/storage/CloudDiaryStore';

/**
 * 存储设置：本地 / 云端说明 + Supabase 配置
 */
@Entry
@Component
struct StorageSettingsPage {
  @State mode: StorageMode = StorageMode.LOCAL;
  @State supabaseUrl: string = '';
  @State anonKey: string = '';
  @State token: string = '';
  @State message: string = '';
  @State configured: boolean = false;

  aboutToAppear(): void {
    const store: DiaryStorageService = DiaryStorageService.getInstance();
    const cloud: CloudDiaryStore = CloudDiaryStore.getInstance();
    this.mode = store.getMode();
    this.configured = store.cloudConfigured();
    this.supabaseUrl = cloud.getBaseUrl().length > 0 ?
      cloud.getBaseUrl() : CloudConfigDefaults.SUPABASE_URL;
    this.anonKey = cloud.getAnonKey().length > 0 ?
      cloud.getAnonKey() : CloudConfigDefaults.SUPABASE_ANON_KEY;
    this.message = this.configured ?
      '云端已就绪（travel-memory-museum）' :
      '尚未配置云端，可点「恢复默认云端配置」';
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Text('‹ 返回')
            .fontSize(16)
            .fontColor($r('app.color.brand_primary'))
            .onClick(() => router.back())
          Text('设置')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .margin({ left: 12 })
        }
        .width('100%')
        .margin({ bottom: 8 })

        Text('存储模式')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .margin({ top: 20 })
          .width('100%')

        Row() {
          Button('本地')
            .layoutWeight(1)
            .height(44)
            .borderRadius(22)
            .fontColor(this.mode === StorageMode.LOCAL ? $r('app.color.text_on_dark') : $r('app.color.text_primary'))
            .backgroundColor(this.mode === StorageMode.LOCAL ? $r('app.color.brand_primary') : $r('app.color.chip_bg'))
            .onClick(async () => {
              await DiaryStorageService.getInstance().setMode(StorageMode.LOCAL);
              this.mode = StorageMode.LOCAL;
              this.message = '已切换为本地模式';
            })
          Button('云端')
            .layoutWeight(1)
            .height(44)
            .margin({ left: 10 })
            .borderRadius(22)
            .fontColor(this.mode === StorageMode.CLOUD ? $r('app.color.text_on_dark') : $r('app.color.text_primary'))
            .backgroundColor(this.mode === StorageMode.CLOUD ? $r('app.color.brand_primary') : $r('app.color.chip_bg'))
            .onClick(async () => {
              const store: DiaryStorageService = DiaryStorageService.getInstance();
              if (!store.cloudConfigured()) {
                this.message = '请先保存云端配置';
                return;
              }
              await store.setMode(StorageMode.CLOUD);
              this.mode = StorageMode.CLOUD;
              this.message = '已切换为云端模式';
            })
        }
        .width('100%')
        .margin({ top: 12 })

        this.infoCard('本地模式',
          '日记保存在本机。无需登录，离线可用。')
        this.infoCard('云端模式',
          '登录后可同步与公开共享；保存仍先写本地。')

        Button('去登录 / 注册')
          .width('100%')
          .height(44)
          .borderRadius(22)
          .margin({ top: 16 })
          .backgroundColor($r('app.color.brand_primary'))
          .fontColor($r('app.color.text_on_dark'))
          .onClick(() => {
            router.pushUrl({ url: 'pages/AuthSignInPage' });
          })

        Text('云端配置')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .margin({ top: 28 })
          .width('100%')

        Text('默认已绑定 travel-memory-museum，一般无需修改。')
          .fontSize(13)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 6, bottom: 12 })

        TextInput({ placeholder: 'Supabase URL', text: this.supabaseUrl })
          .height(44)
          .backgroundColor(Color.White)
          .onChange((v: string) => {
            this.supabaseUrl = v;
          })

        TextInput({ placeholder: 'Anon Key', text: this.anonKey })
          .margin({ top: 10 })
          .height(44)
          .backgroundColor(Color.White)
          .onChange((v: string) => {
            this.anonKey = v;
          })

        TextInput({ placeholder: 'Access Token（登录后可选填）', text: this.token })
          .margin({ top: 10 })
          .height(44)
          .backgroundColor(Color.White)
          .onChange((v: string) => {
            this.token = v;
          })

        Button('保存云端配置')
          .width('100%')
          .height(44)
          .borderRadius(22)
          .margin({ top: 16 })
          .backgroundColor($r('app.color.brand_primary'))
          .fontColor($r('app.color.text_on_dark'))
          .onClick(async () => {
            const store: DiaryStorageService = DiaryStorageService.getInstance();
            await store.saveCloudConfig(this.supabaseUrl, this.anonKey);
            if (this.token.trim().length > 0) {
              await store.saveCloudToken(this.token.trim());
            }
            this.configured = store.cloudConfigured();
            this.message = '云端配置已保存';
          })

        Button('恢复默认云端配置')
          .width('100%')
          .height(44)
          .borderRadius(22)
          .margin({ top: 10 })
          .backgroundColor($r('app.color.chip_bg'))
          .fontColor($r('app.color.text_primary'))
          .onClick(async () => {
            this.supabaseUrl = CloudConfigDefaults.SUPABASE_URL;
            this.anonKey = CloudConfigDefaults.SUPABASE_ANON_KEY;
            const store: DiaryStorageService = DiaryStorageService.getInstance();
            await store.saveCloudConfig(this.supabaseUrl, this.anonKey);
            this.configured = true;
            this.message = '已恢复默认配置';
          })

        Text(this.message)
          .fontSize(13)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 16, bottom: 30 })
          .width('100%')
      }
      .width('100%')
      .padding(20)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_canvas'))
  }

  @Builder
  infoCard(title: string, desc: string) {
    Column() {
      Text(title)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
      Text(desc)
        .fontSize(13)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 6 })
        .lineHeight(20)
    }
    .width('100%')
    .padding(16)
    .margin({ top: 10 })
    .backgroundColor($r('app.color.bg_card'))
    .borderRadius(14)
    .alignItems(HorizontalAlign.Start)
  }
}
