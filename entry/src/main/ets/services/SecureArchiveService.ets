/**
 * 系统生物认证加密私密旅行档案
 */
export class SecureArchiveService {
  private static instance: SecureArchiveService = new SecureArchiveService();

  static getInstance(): SecureArchiveService {
    return SecureArchiveService.instance;
  }

  async unlockPrivateArchive(): Promise<boolean> {
    // TODO: userAuth / biometric authentication framework
    console.info('[SecureArchive] request biometric unlock');
    return true;
  }

  async lockTrip(tripId: string): Promise<void> {
    // TODO: 加密存储私密档案标记
    console.info(`[SecureArchive] lock trip ${tripId}`);
  }
}
