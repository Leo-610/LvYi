import { MediaKind } from '../common/Constants';
import { MemoryAsset, Trip } from '../model/TravelModels';
import { DistributedService } from '../services/DistributedService';
import { MemoryRepository } from '../services/MemoryRepository';
import { OnDeviceAIService } from '../services/OnDeviceAIService';
import { SecureArchiveService } from '../services/SecureArchiveService';

/** 普通业务类（不要用 @ObservedV2，避免与 @State 冲突） */
export class HomeViewModel {
  trips: Trip[] = [];
  assets: MemoryAsset[] = [];
  statusMessage: string = '准备就绪';
  summaryText: string = '';

  private repo: MemoryRepository = MemoryRepository.getInstance();
  private ai: OnDeviceAIService = OnDeviceAIService.getInstance();
  private distributed: DistributedService = DistributedService.getInstance();
  private secure: SecureArchiveService = SecureArchiveService.getInstance();

  load(): void {
    this.repo.seedDemoData();
    this.trips = this.repo.listTrips();
    this.assets = this.repo.listAssets();
  }

  async runAiPipeline(tripId: string): Promise<void> {
    const trip = this.repo.getTrip(tripId);
    if (trip === undefined) {
      this.statusMessage = '未找到行程';
      return;
    }
    const list = this.repo.listAssets(tripId);
    await this.ai.classifyTripAssets(list);
    for (let i = 0; i < list.length; i++) {
      const asset = list[i];
      if (asset.kind === MediaKind.TICKET) {
        asset.ocrText = await this.ai.extractTicketOcr(asset.uri + ' ' + asset.caption);
      }
      if (asset.kind === MediaKind.VOICE) {
        asset.transcript = await this.ai.transcribeVoice(asset.uri);
      }
    }
    this.summaryText = await this.ai.summarizeTrip(trip, list);
    this.assets = this.repo.listAssets();
    this.statusMessage = '端侧 AI 归档完成（离线）';
  }

  async demoDistributedFlow(): Promise<void> {
    if (this.assets.length === 0) {
      this.statusMessage = '暂无素材可流转';
      return;
    }
    this.distributed.createPhoneToTabletSession(this.assets[0].tripId, this.assets[0].id);
    await this.distributed.runPhoneToTabletFlow();
    this.statusMessage = '手机到平板流转完成（见分布式流转页）';
  }

  async openPrivateArchive(tripId: string): Promise<void> {
    const ok = await this.secure.unlockPrivateArchive();
    if (ok) {
      this.statusMessage = '私密档案已解锁：' + tripId;
    } else {
      this.statusMessage = '生物认证失败';
    }
  }
}
