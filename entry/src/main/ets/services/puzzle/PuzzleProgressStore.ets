import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { PuzzleProgress } from '../../model/PuzzleModels';

const PREF_NAME: string = 'ghost_puzzle_progress';
const KEY_PREFIX: string = 'chapter_';

/**
 * 闯关进度（Preferences）
 */
export class PuzzleProgressStore {
  private static instance: PuzzleProgressStore = new PuzzleProgressStore();
  private pref: preferences.Preferences | undefined = undefined;

  static getInstance(): PuzzleProgressStore {
    return PuzzleProgressStore.instance;
  }

  async init(context: common.Context): Promise<void> {
    this.pref = await preferences.getPreferences(context, PREF_NAME);
  }

  async getProgress(chapterId: string): Promise<PuzzleProgress> {
    const def: PuzzleProgress = {
      chapterId: chapterId,
      currentLevel: 0,
      completed: false
    };
    if (this.pref === undefined) {
      return def;
    }
    const raw: string = await this.pref.get(KEY_PREFIX + chapterId, '') as string;
    if (raw.length === 0) {
      return def;
    }
    try {
      const p: PuzzleProgress = JSON.parse(raw) as PuzzleProgress;
      return p;
    } catch (_e) {
      return def;
    }
  }

  async saveProgress(progress: PuzzleProgress): Promise<void> {
    if (this.pref === undefined) {
      return;
    }
    await this.pref.put(KEY_PREFIX + progress.chapterId, JSON.stringify(progress));
    await this.pref.flush();
  }

  async markLevelDone(chapterId: string, levelIndex: number, totalLevels: number): Promise<PuzzleProgress> {
    const next: number = levelIndex + 1;
    const done: boolean = next >= totalLevels;
    const p: PuzzleProgress = {
      chapterId: chapterId,
      currentLevel: done ? totalLevels : next,
      completed: done
    };
    await this.saveProgress(p);
    return p;
  }
}
