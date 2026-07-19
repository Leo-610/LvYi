import { CompanionArchive, MemoryAsset } from '../model/TravelModels';
import { TransferPayload, TransferStep } from '../model/TransferModels';
import { MemoryRepository } from './MemoryRepository';

/**
 * 分布式软总线多设备协同
 * 主演示链路：手机拍摄素材 → 同步至平板 → 平板排版编辑 → 完成回执
 */
export class DistributedService {
  private static instance: DistributedService = new DistributedService();
  private session: TransferPayload | undefined = undefined;

  static getInstance(): DistributedService {
    return DistributedService.instance;
  }

  getSession(): TransferPayload | undefined {
    return this.session;
  }

  /** 创建手机到平板流转会话 */
  createPhoneToTabletSession(tripId: string, assetId?: string): TransferPayload {
    const repo: MemoryRepository = MemoryRepository.getInstance();
    const trips = repo.listTrips();
    let trip = repo.getTrip(tripId);
    if (trip === undefined && trips.length > 0) {
      trip = trips[0];
    }
    const assets: MemoryAsset[] = repo.listAssets(trip !== undefined ? trip.id : undefined);
    let asset: MemoryAsset | undefined = undefined;
    if (assetId !== undefined) {
      asset = assets.find((a: MemoryAsset) => a.id === assetId);
    }
    if (asset === undefined && assets.length > 0) {
      asset = assets[0];
    }

    const caption: string = asset !== undefined ? asset.caption : '待同步素材';
    const note: string = '关于[' + caption + ']的游记草稿';
    const selectedLog: string = '[' + this.now() + '] 已在手机选中素材：' + caption;

    const payload: TransferPayload = {
      sessionId: 'tf_' + Date.now().toString(),
      tripId: trip !== undefined ? trip.id : tripId,
      tripTitle: trip !== undefined ? trip.title : '未命名行程',
      assetId: asset !== undefined ? asset.id : 'none',
      assetCaption: caption,
      noteDraft: note,
      fromDevice: '手机',
      toDevice: '平板',
      step: TransferStep.CAPTURED,
      logs: [selectedLog],
      updatedAt: this.now()
    };
    this.session = payload;
    return payload;
  }

  async runPhoneToTabletFlow(onStep?: (payload: TransferPayload) => void): Promise<TransferPayload> {
    if (this.session === undefined) {
      this.createPhoneToTabletSession('trip_yunnan_2025');
    }
    const s: TransferPayload = this.session as TransferPayload;

    await this.advance(TransferStep.SYNCING, '正在通过分布式软总线同步文件...', onStep);
    await this.delay(450);
    await this.advance(TransferStep.ARRIVED_TABLET, '素材已到达' + s.toDevice + '，可大屏排版', onStep);
    await this.delay(350);
    await this.advance(TransferStep.EDITING, '平板进入游记编辑态（任务流转）', onStep);
    await this.delay(350);
    s.noteDraft = s.noteDraft + '\n\n【平板排版完成】字体放大、配图双栏已就绪。';
    await this.advance(TransferStep.DONE, '流转完成：手机可继续追加素材，平板保留编辑结果', onStep);
    return s;
  }

  async syncAssetToDevices(asset: MemoryAsset, targetDeviceIds: string[]): Promise<boolean> {
    console.info('[Distributed] sync asset ' + asset.id + ' -> ' + targetDeviceIds.join(','));
    return true;
  }

  async migrateEditTask(tripId: string, targetDeviceId: string): Promise<boolean> {
    if (this.session === undefined || this.session.tripId !== tripId) {
      this.createPhoneToTabletSession(tripId);
    }
    await this.runPhoneToTabletFlow();
    console.info('[Distributed] migrate edit task trip=' + tripId + ' device=' + targetDeviceId);
    return true;
  }

  async mergeCompanionByNfc(localAssets: MemoryAsset[], peerAssets: MemoryAsset[]): Promise<CompanionArchive> {
    const archive: CompanionArchive = {
      id: 'cmp_' + Date.now().toString(),
      tripTitle: '结伴旅行档案',
      memberDeviceIds: ['local', 'peer'],
      mergedAssetCount: localAssets.length + peerAssets.length,
      createdAt: new Date().toISOString()
    };
    return archive;
  }

  async ingestWearableStream(locationText: string, voiceUri?: string): Promise<void> {
    const voice: string = voiceUri !== undefined ? voiceUri : 'none';
    console.info('[Distributed] wearable ingest loc=' + locationText + ' voice=' + voice);
  }

  private async advance(step: TransferStep, log: string, onStep?: (payload: TransferPayload) => void): Promise<void> {
    if (this.session === undefined) {
      return;
    }
    this.session.step = step;
    this.session.updatedAt = this.now();
    this.session.logs.push('[' + this.session.updatedAt + '] ' + log);
    if (onStep !== undefined) {
      onStep(this.clone(this.session));
    }
  }

  private clone(s: TransferPayload): TransferPayload {
    const copied: TransferPayload = {
      sessionId: s.sessionId,
      tripId: s.tripId,
      tripTitle: s.tripTitle,
      assetId: s.assetId,
      assetCaption: s.assetCaption,
      noteDraft: s.noteDraft,
      fromDevice: s.fromDevice,
      toDevice: s.toDevice,
      step: s.step,
      logs: s.logs.slice(),
      updatedAt: s.updatedAt
    };
    return copied;
  }

  private now(): string {
    return new Date().toLocaleTimeString();
  }

  private delay(ms: number): Promise<void> {
    return new Promise<void>((resolve: () => void) => {
      setTimeout(() => {
        resolve();
      }, ms);
    });
  }
}
