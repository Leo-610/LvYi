import { router } from '@kit.ArkUI';
import { AuthResult } from '../model/AuthModels';
import { AuthService } from '../services/auth/AuthService';

/**
 * 输入邮箱验证码（参考 shiji.ink /auth/verify-code）
 */
@Entry
@Component
struct AuthVerifyPage {
  @State email: string = '';
  @State code: string = '';
  @State message: string = '请输入邮件中的 6 位验证码，无需点击邮件链接。';
  @State pending: boolean = false;

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>;
    if (params !== undefined && params['email'] !== undefined) {
      this.email = String(params['email']);
    }
  }

  build() {
    Column() {
      Row() {
        Button('返回')
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.brand_primary'))
          .onClick(() => router.back())
      }
      .width('100%')

      Text('输入验证码')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 16 })
        .width('100%')
        .textAlign(TextAlign.Center)

      Text(this.email.length > 0 ? ('已发送至 ' + this.email) : '缺少邮箱，请返回重试')
        .fontSize(13)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 8, bottom: 20 })
        .width('100%')
        .textAlign(TextAlign.Center)

      Column() {
        TextInput({ placeholder: '6 位验证码', text: this.code })
          .height(48)
          .backgroundColor($r('app.color.chip_bg'))
          .onChange((v: string) => {
            this.code = v;
          })

        Button(this.pending ? '验证中…' : '确认登录')
          .width('100%')
          .height(44)
          .margin({ top: 16 })
          .enabled(!this.pending)
          .backgroundColor($r('app.color.brand_primary'))
          .onClick(async () => {
            this.pending = true;
            const result: AuthResult =
              await AuthService.getInstance().verifyEmailOtp(this.email, this.code);
            this.pending = false;
            this.message = result.message;
            if (result.success) {
              router.clear();
              router.replaceUrl({ url: 'pages/Index' });
            }
          })

        Button('重新发送验证码')
          .width('100%')
          .height(44)
          .margin({ top: 10 })
          .backgroundColor($r('app.color.chip_bg'))
          .fontColor($r('app.color.text_primary'))
          .onClick(async () => {
            const result: AuthResult = await AuthService.getInstance().sendEmailOtp(this.email);
            this.message = result.message;
          })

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
    .height('100%')
    .padding(20)
    .backgroundColor($r('app.color.bg_canvas'))
  }
}
