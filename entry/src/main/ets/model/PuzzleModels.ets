/** 幽灵日记闯关：章节与关卡模型（故事 + 玩中学） */

export type PuzzleLevelType = 'story' | 'text' | 'log' | 'cipher';

export interface PuzzleLevel {
  id: string;
  title: string;
  /** 悬疑叙事片段 */
  story: string;
  /** 历史/地理百科（玩中学） */
  lore: string;
  /** 谜面与操作说明 */
  prompt: string;
  type: PuzzleLevelType;
  answers: string[];
  hint: string;
  /** 通关后解锁的知识点小结 */
  learnFact: string;
}

export interface PuzzleChapter {
  id: string;
  title: string;
  subtitle: string;
  mood: string;
  /** 章节开场白 */
  prologue: string;
  /** 章节结局 */
  epilogue: string;
  levels: PuzzleLevel[];
}

export interface PuzzleProgress {
  chapterId: string;
  currentLevel: number;
  completed: boolean;
}
