import { AiTag } from '../common/Constants';
import { DiaryEntry } from '../model/DiaryModels';
import { FootprintPoint, MemoryAsset, Trip } from '../model/TravelModels';
import { PuzzleChapter } from '../model/PuzzleModels';
import { PuzzleChapterRegistry } from './puzzle/PuzzleChapterRegistry';

/** 单次分类结果（可演示、可对接 CoreVision） */
export interface ClassifyResult {
  uri: string;
  tags: AiTag[];
  confidence: number;
  engine: string;
  reason: string;
  offline: boolean;
}

/** 日记端侧 AI：标签 + 闯关推荐 */
export class DiaryAiAssist {
  tags: string[] = [];
  reason: string = '';
  engine: string = 'OnDevice-LocalRules';
  chapterId: string = '';
  chapterTitle: string = '';
  chapterHint: string = '';
}

/**
 * 鸿蒙端侧离线 AI
 * 主演示能力：本地图像智能分类（风景 / 美食 / 人物 / 车票门票）
 *
 * 真机替换点：classifyImage → CoreVision / Vision Kit NPU 推理
 * 当前：本地规则引擎（不上云），保证初赛可演示「端侧离线」叙事
 */
export class OnDeviceAIService {
  private static instance: OnDeviceAIService = new OnDeviceAIService();

  static getInstance(): OnDeviceAIService {
    return OnDeviceAIService.instance;
  }

  async classifyImage(uri: string, caption: string = ''): Promise<AiTag[]> {
    const result = await this.classifyDetailed(uri, caption);
    return result.tags;
  }

  /** 详细分类：供演示页展示置信度与引擎来源 */
  async classifyDetailed(uri: string, caption: string = ''): Promise<ClassifyResult> {
    // 模拟端侧推理耗时
    await this.delay(280);

    // TODO(真机): 替换为 CoreVision 本地模型
    // const visionTags = await visionKit.classify(uri);
    const text = `${uri} ${caption}`.toLowerCase();
    let tags: AiTag[] = [AiTag.SCENERY];
    let confidence = 0.72;
    let reason = '默认按旅行风景场景归档';

    if (this.matchAny(text, ['ticket', '票', '高铁', '机票', '门票', '车票'])) {
      tags = [AiTag.TICKET];
      confidence = 0.91;
      reason = '检测到票据关键词，走 OCR 归档分支';
    } else if (this.matchAny(text, ['food', '餐', '美食', '海鲜', '米线', '咖啡'])) {
      tags = [AiTag.FOOD];
      confidence = 0.86;
      reason = '检测到餐饮场景特征';
    } else if (this.matchAny(text, ['person', '人', '自拍', '合影', 'portrait'])) {
      tags = [AiTag.PERSON];
      confidence = 0.84;
      reason = '检测到人物/合影特征';
    } else if (this.matchAny(text, ['sea', '海', '洱海', '沙滩', '湖', '山', '风景'])) {
      tags = [AiTag.SCENERY];
      confidence = 0.88;
      reason = '检测到自然风景特征';
    }

    return {
      uri: uri,
      tags: tags,
      confidence: confidence,
      engine: 'OnDevice-LocalRules (swap → CoreVision NPU)',
      reason: reason,
      offline: true
    };
  }

  /** 批量归档：给行程素材打标签 */
  async classifyTripAssets(assets: MemoryAsset[]): Promise<ClassifyResult[]> {
    const results: ClassifyResult[] = [];
    for (let i = 0; i < assets.length; i++) {
      const asset = assets[i];
      const detail = await this.classifyDetailed(asset.uri, asset.caption);
      asset.tags = detail.tags;
      results.push(detail);
    }
    return results;
  }

  async extractTicketOcr(uri: string): Promise<string> {
    await this.delay(200);
    const text = uri.toLowerCase();
    if (this.matchAny(text, ['ticket', '票', '高铁'])) {
      return '目的地：青岛 | 时间：2025-07-01';
    }
    return '目的地：待识别 | 时间：待识别';
  }

  async buildFootprintMap(assets: MemoryAsset[]): Promise<FootprintPoint[]> {
    const points: FootprintPoint[] = [];
    assets.forEach((asset: MemoryAsset, index: number) => {
      if (asset.latitude !== undefined && asset.longitude !== undefined) {
        points.push({
          id: `fp_${index}`,
          tripId: asset.tripId,
          name: asset.caption || `足迹 ${index + 1}`,
          latitude: asset.latitude,
          longitude: asset.longitude,
          visitedAt: asset.capturedAt,
          assetIds: [asset.id]
        });
      }
    });
    return points;
  }

  async semanticSearch(query: string, assets: MemoryAsset[]): Promise<MemoryAsset[]> {
    const key = query.trim();
    if (key.length === 0) {
      return [];
    }
    const seaKeys = ['海边', '海', '沙滩', '青岛'];
    return assets.filter((a: MemoryAsset) => {
      if (a.caption.includes(key)) {
        return true;
      }
      if (a.tags.some((t: AiTag) => `${t}`.includes(key))) {
        return true;
      }
      if (seaKeys.some((k: string) => key.includes(k)) &&
        (a.caption.includes('海') || a.tripId.indexOf('seaside') >= 0)) {
        return true;
      }
      return false;
    });
  }

  async transcribeVoice(uri: string): Promise<string> {
    await this.delay(220);
    return '（离线转写）旅途风光正好，值得记住这一刻。';
  }

  async summarizeTrip(trip: Trip, assets: MemoryAsset[]): Promise<string> {
    const tagSet: string[] = [];
    assets.forEach((a: MemoryAsset) => {
      a.tags.forEach((t: AiTag) => {
        if (tagSet.indexOf(`${t}`) < 0) {
          tagSet.push(`${t}`);
        }
      });
    });
    const tagText = tagSet.length > 0 ? tagSet.join('、') : '旅途瞬间';
    return '[' + trip.title + ']共收录 ' + assets.length.toString() + ' 条记忆，目的地 ' +
      trip.destination + '。高光标签：' + tagText + '。已离线生成，可永久存档。';
  }

  /**
   * 日记主流程：端侧打标 + 匹配幽灵闯关章节（不上云）
   */
  async assistDiary(title: string, content: string, location: string,
    existingTags: string[]): Promise<DiaryAiAssist> {
    await this.delay(180);
    const out: DiaryAiAssist = new DiaryAiAssist();
    const text: string = (title + ' ' + content + ' ' + location).toLowerCase();
    const aiTags: string[] = this.inferDiaryTags(text);
    out.tags = this.mergeTags(existingTags, aiTags);
    out.reason = this.tagReason(aiTags);
    out.engine = 'OnDevice-LocalRules (swap → CoreVision NPU)';

    const probe: DiaryEntry = {
      id: 'probe',
      title: title,
      content: content,
      date: '',
      location: location,
      imageUris: [],
      tags: out.tags,
      weather: '',
      mood: '',
      isPublic: false,
      favorite: false,
      createdAt: '',
      updatedAt: '',
      synced: false
    };
    const ch: PuzzleChapter | undefined = PuzzleChapterRegistry.resolveForDiary(probe);
    if (ch !== undefined) {
      out.chapterId = ch.id;
      out.chapterTitle = ch.title;
      out.chapterHint = '端侧 AI 匹配到幽灵章节「' + ch.title + '」，可去地图闯关。';
    } else {
      out.chapterHint = '暂无匹配章节；可写大理/故宫/西安/丽江/楚汉/西湖/敦煌/上海/潮汕/深圳相关地点解锁闯关。';
    }
    return out;
  }

  /** 端侧生成单篇日记回忆摘要（主流程可演示） */
  async summarizeDiary(entry: DiaryEntry): Promise<string> {
    await this.delay(220);
    const assist: DiaryAiAssist = await this.assistDiary(
      entry.title, entry.content, entry.location, entry.tags
    );
    const title: string = entry.title.length > 0 ? entry.title : '未命名旅程';
    const place: string = entry.location.length > 0 ? entry.location : '未知地点';
    const tagText: string = assist.tags.length > 0 ? assist.tags.join('、') : '旅途瞬间';
    let snippet: string = entry.content.trim();
    if (snippet.length > 48) {
      snippet = snippet.substring(0, 48) + '…';
    }
    let line: string = '「' + title + '」@' + place + '。高光：' + tagText + '。';
    if (snippet.length > 0) {
      line = line + '记忆碎片：' + snippet + ' ';
    }
    if (assist.chapterTitle.length > 0) {
      line = line + '可续玩章节：' + assist.chapterTitle + '。';
    }
    return line + '（端侧离线生成，未上传云端）';
  }

  private inferDiaryTags(text: string): string[] {
    const tags: string[] = [];
    if (this.matchAny(text, ['票', '高铁', '机票', '门票', '车票', '站'])) {
      tags.push(AiTag.TICKET);
    }
    if (this.matchAny(text, ['餐', '美食', '海鲜', '米线', '咖啡', '小吃', '火锅'])) {
      tags.push(AiTag.FOOD);
    }
    if (this.matchAny(text, ['人', '自拍', '合影', '朋友', '家人'])) {
      tags.push(AiTag.PERSON);
    }
    if (this.matchAny(text, ['海', '洱海', '山', '湖', '风景', '日落', '雪', '古城', '城墙'])) {
      tags.push(AiTag.SCENERY);
    }
    if (this.matchAny(text, ['历史', '刘邦', '项羽', '楚汉', '故宫', '兵马俑', '碑林', '东巴', '南诏'])) {
      tags.push('历史');
    }
    if (this.matchAny(text, ['闯关', '幽灵', '解谜', '信号'])) {
      tags.push('解谜');
    }
    if (tags.length === 0) {
      tags.push(AiTag.SCENERY);
    }
    return tags;
  }

  private tagReason(tags: string[]): string {
    if (tags.indexOf('历史') >= 0) {
      return '检测到历史/人文关键词，优先归档历史标签';
    }
    if (tags.indexOf(AiTag.FOOD) >= 0) {
      return '检测到餐饮场景特征';
    }
    if (tags.indexOf(AiTag.TICKET) >= 0) {
      return '检测到交通/票据特征';
    }
    if (tags.indexOf(AiTag.PERSON) >= 0) {
      return '检测到人物/合影特征';
    }
    return '按旅行风景与地点语境归档';
  }

  private mergeTags(manual: string[], ai: string[]): string[] {
    const out: string[] = [];
    for (let i = 0; i < manual.length; i++) {
      const t: string = manual[i].trim();
      if (t.length > 0 && out.indexOf(t) < 0) {
        out.push(t);
      }
    }
    for (let j = 0; j < ai.length; j++) {
      if (out.indexOf(ai[j]) < 0) {
        out.push(ai[j]);
      }
    }
    return out;
  }

  private matchAny(text: string, keys: string[]): boolean {
    for (let i = 0; i < keys.length; i++) {
      if (text.indexOf(keys[i]) >= 0) {
        return true;
      }
    }
    return false;
  }

  private delay(ms: number): Promise<void> {
    return new Promise<void>((resolve: Function) => {
      setTimeout(() => {
        resolve();
      }, ms);
    });
  }
}
