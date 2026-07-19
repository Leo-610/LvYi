import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { router, window } from '@kit.ArkUI';
import { webview } from '@kit.ArkWeb';
import { MemoryRepository } from '../services/MemoryRepository';
import { GeofenceService, GeofenceSpot } from '../services/GeofenceService';
import { DiaryStorageService } from '../services/storage/DiaryStorageService';
import { AuthService } from '../services/auth/AuthService';
import { PuzzleProgressStore } from '../services/puzzle/PuzzleProgressStore';

const DOMAIN = 0x3200;

export default class EntryAbility extends UIAbility {
  private pendingPage: string = '';

  onCreate(want: Want, _launchParam: AbilityConstant.LaunchParam): void {
    webview.WebviewController.initializeWebEngine();
    this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    this.capturePendingPage(want);
    MemoryRepository.getInstance().seedDemoData();

    const erhai: GeofenceSpot = {
      id: 'gf_erhai',
      name: '洱海景区',
      latitude: 25.69,
      longitude: 100.19,
      radiusMeter: 800
    };
    const station: GeofenceSpot = {
      id: 'gf_station',
      name: '大理站',
      latitude: 25.59,
      longitude: 100.24,
      radiusMeter: 500
    };
    GeofenceService.getInstance().registerSpots([erhai, station]);

    DiaryStorageService.getInstance().init(this.context).then(async () => {
      await AuthService.getInstance().init(this.context);
      await PuzzleProgressStore.getInstance().init(this.context);
      hilog.info(DOMAIN, 'EntryAbility', 'DiaryStorage + Auth + Puzzle ready');
    }).catch((e: Error) => {
      hilog.error(DOMAIN, 'EntryAbility', 'DiaryStorage/Auth init failed %{public}s', JSON.stringify(e));
    });

    hilog.info(DOMAIN, 'EntryAbility', 'EntryAbility onCreate');
  }

  onNewWant(want: Want, _launchParam: AbilityConstant.LaunchParam): void {
    this.capturePendingPage(want);
    this.navigatePendingPage();
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'EntryAbility', 'loadContent failed %{public}s', JSON.stringify(err));
        return;
      }
      this.navigatePendingPage();
    });
  }

  private capturePendingPage(want: Want): void {
    if (want.parameters !== undefined) {
      const page = want.parameters['page'];
      if (typeof page === 'string' && page.length > 0) {
        this.pendingPage = page;
      }
    }
  }

  private navigatePendingPage(): void {
    if (this.pendingPage.length === 0 || this.pendingPage === 'pages/Index') {
      return;
    }
    const target: string = this.pendingPage;
    this.pendingPage = '';
    router.pushUrl({ url: target }).catch((e: Error) => {
      hilog.error(DOMAIN, 'EntryAbility', 'router push failed %{public}s', JSON.stringify(e));
    });
  }
}
