/** 手机 → 平板 分布式流转会话（一条可演示主链路） */
export enum TransferStep {
  IDLE = 'idle',
  CAPTURED = 'captured',
  SYNCING = 'syncing',
  ARRIVED_TABLET = 'arrived_tablet',
  EDITING = 'editing',
  DONE = 'done',
  FAILED = 'failed'
}

export interface TransferPayload {
  sessionId: string;
  tripId: string;
  tripTitle: string;
  assetId: string;
  assetCaption: string;
  noteDraft: string;
  fromDevice: string;
  toDevice: string;
  step: TransferStep;
  logs: string[];
  updatedAt: string;
}
