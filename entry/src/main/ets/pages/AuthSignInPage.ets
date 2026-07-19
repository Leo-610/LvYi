import { router } from '@kit.ArkUI';
import { AuthResult } from '../model/AuthModels';
import { AuthService } from '../services/auth/AuthService';

class VerifyRouteParams {
  email: string = '';
}

/**
 * 登录页（参考 shiji.ink）
 * Tab：验证码登录 | 密码登录 | 注册
 */
@Entry
@Component
struct AuthSignInPage {
  @State tab: number = 0; // 0 otp 1 password 2 register
  @State email: string = '';
  @State password: string = '';
  @State nickname: string = '';
  @State message: string = '';
  @State pending: boolean = false;

  build() {
    Scroll() {
      Column() {
        Text('‹ 返回')
          .fontSize(16)
          .fontColor($r('app.color.brand_primary'))
          .width('100%')
          .onClick(() => router.back())

        Text('旅忆')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.brand_primary'))
          .margin({ top: 20 })
          .width('100%')
          .textAlign(TextAlign.Center)
          .letterSpacing(2)

        Text('登录后可同步与共享足迹')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 8, bottom: 24 })
          .width('100%')
          .textAlign(TextAlign.Center)

        Column() {
          Row() {
            this.tabBtn('验证码登录', 0)
            this.tabBtn('密码登录', 1)
            this.tabBtn('注册', 2)
          }
          .width('100%')
          .margin({ bottom: 16 })

          TextInput({ placeholder: '邮箱', text: this.email })
            .height(44)
            .backgroundColor($r('app.color.chip_bg'))
            .onChange((v: string) => {
              this.email = v;
            })

          if (this.tab === 0) {
            Text('我们将向邮箱发送 6 位验证码（约 10 分钟有效），在下一页输入即可登录，无需点击邮件链接。首次验证即完成注册。')
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 10 })
              .width('100%')

            Button(this.pending ? '发送中…' : '发送验证码')
              .width('100%')
              .height(44)
              .margin({ top: 16 })
              .enabled(!this.pending)
              .backgroundColor($r('app.color.brand_primary'))
              .onClick(async () => {
                await this.onSendOtp();
              })
          }

          if (this.tab === 1) {
            TextInput({ placeholder: '密码', text: this.password })
              .height(44)
              .margin({ top: 10 })
              .type(InputType.Password)
              .backgroundColor($r('app.color.chip_bg'))
              .onChange((v: string) => {
                this.password = v;
              })
            Button(this.pending ? '登录中…' : '登录')
              .width('100%')
              .height(44)
              .margin({ top: 16 })
              .enabled(!this.pending)
              .backgroundColor($r('app.color.brand_primary'))
              .onClick(async () => {
                await this.onPasswordLogin();
              })
          }

          if (this.tab === 2) {
            TextInput({ placeholder: '昵称（可选）', text: this.nickname })
              .height(44)
              .margin({ top: 10 })
              .backgroundColor($r('app.color.chip_bg'))
              .onChange((v: string) => {
                this.nickname = v;
              })
            TextInput({ placeholder: '密码（至少 6 位）', text: this.password })
              .height(44)
              .margin({ top: 10 })
              .type(InputType.Password)
              .backgroundColor($r('app.color.chip_bg'))
              .onChange((v: string) => {
                this.password = v;
              })
            Button(this.pending ? '提交中…' : '注册')
              .width('100%')
              .height(44)
              .margin({ top: 16 })
              .enabled(!this.pending)
              .backgroundColor($r('app.color.brand_primary'))
              .onClick(async () => {
                await this.onRegister();
              })
          }

          Text(this.message)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 14 })
            .width('100%')
        }
        .width('100%')
        .padding(18)
        .backgroundColor(Color.White)
        .borderRadius(14)
        .border({ width: 1, color: $r('app.color.divider') })
      }
      .width('100%')
      .padding(20)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_canvas'))
  }

  @Builder
  tabBtn(label: string, index: number) {
    Button(label)
      .layoutWeight(1)
      .height(34)
      .fontSize(12)
      .margin({ right: index < 2 ? 6 : 0 })
      .fontColor(this.tab === index ? Color.White : $r('app.color.text_primary'))
      .backgroundColor(this.tab === index ? $r('app.color.brand_primary') : $r('app.color.chip_bg'))
      .onClick(() => {
        this.tab = index;
        this.message = '';
      })
  }

  private async onSendOtp(): Promise<void> {
    this.pending = true;
    const result: AuthResult = await AuthService.getInstance().sendEmailOtp(this.email);
    this.pending = false;
    this.message = result.message;
    if (result.success && result.needVerify && result.email !== undefined) {
      const params: VerifyRouteParams = new VerifyRouteParams();
      params.email = result.email;
      router.pushUrl({ url: 'pages/AuthVerifyPage', params: params });
    }
  }

  private async onPasswordLogin(): Promise<void> {
    this.pending = true;
    const result: AuthResult = await AuthService.getInstance().signInWithPassword(this.email, this.password);
    this.pending = false;
    this.message = result.message;
    if (result.success) {
      router.back();
    }
  }

  private async onRegister(): Promise<void> {
    this.pending = true;
    const result: AuthResult =
      await AuthService.getInstance().signUpWithPassword(this.email, this.password, this.nickname);
    this.pending = false;
    this.message = result.message;
    if (result.success && result.needVerify && result.email !== undefined) {
      const params: VerifyRouteParams = new VerifyRouteParams();
      params.email = result.email;
      router.pushUrl({ url: 'pages/AuthVerifyPage', params: params });
      return;
    }
    if (result.success) {
      router.back();
    }
  }
}
