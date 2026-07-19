import { Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { formBindingData, FormExtensionAbility, formInfo, formProvider } from '@kit.FormKit';
import { FormDataFactory } from '../common/FormDataFactory';
import { MediaKind } from '../common/Constants';
import { MemoryAsset } from '../model/TravelModels';
import { MemoryRepository } from '../services/MemoryRepository';

const DOMAIN = 0x3201;

/**
 * 原子化元服务 FormExtensionAbility
 * 卡片侧用 router/message 拉起应用；此处负责数据写入与刷新
 */
export default class TravelFormAbility extends FormExtensionAbility {
  onAddForm(_want: Want): formBindingData.FormBindingData {
    const data = FormDataFactory.buildAll();
    hilog.info(DOMAIN, 'TravelFormAbility', 'onAddForm trip=%{public}s', String(data['tripTitle']));
    return formBindingData.createFormBindingData(data);
  }

  onCastToNormalForm(formId: string): void {
    hilog.info(DOMAIN, 'TravelFormAbility', 'onCastToNormalForm %{public}s', formId);
  }

  onUpdateForm(formId: string): void {
    const data = FormDataFactory.buildAll();
    formProvider.updateForm(formId, formBindingData.createFormBindingData(data))
      .catch((err: Error) => {
        hilog.error(DOMAIN, 'TravelFormAbility', 'updateForm error %{public}s', JSON.stringify(err));
      });
  }

  onFormEvent(formId: string, message: string): void {
    hilog.info(DOMAIN, 'TravelFormAbility', 'onFormEvent id=%{public}s msg=%{public}s', formId, message);
    let event: string = 'open_home';
    try {
      const parsed: Record<string, string> = JSON.parse(message) as Record<string, string>;
      if (parsed['event'] !== undefined && parsed['event'].length > 0) {
        event = parsed['event'];
      }
    } catch (_e) {
      if (message.indexOf('check_in') >= 0) {
        event = 'check_in';
      }
    }

    if (event === 'check_in') {
      this.quickCheckIn();
      this.onUpdateForm(formId);
    }
    // 拉起页面由卡片 router action 完成（FormExtensionContext 无 startAbility）
  }

  onRemoveForm(formId: string): void {
    hilog.info(DOMAIN, 'TravelFormAbility', 'onRemoveForm %{public}s', formId);
  }

  onAcquireFormState(_want: Want): formInfo.FormState {
    return formInfo.FormState.READY;
  }

  private quickCheckIn(): void {
    const asset: MemoryAsset = {
      id: 'form_checkin_' + Date.now().toString(),
      tripId: 'trip_yunnan_2025',
      kind: MediaKind.PHOTO,
      uri: 'file://demo/form_checkin_' + Date.now().toString() + '.jpg',
      caption: '元服务一键打卡',
      latitude: 25.69,
      longitude: 100.19,
      capturedAt: new Date().toISOString(),
      tags: []
    };
    MemoryRepository.getInstance().addAsset(asset);
  }
}
