import { DiaryEntry } from '../../model/DiaryModels';
import { PuzzleChapter } from '../../model/PuzzleModels';
import { PuzzleExtraChapters } from './PuzzleExtraChapters';
import { PuzzleMoreChapters } from './PuzzleMoreChapters';

/**
 * 地点 → 闯关章节（丰富叙事 + 历史地理「玩中学」）
 */
export class PuzzleChapterRegistry {
  private static chapters: PuzzleChapter[] = PuzzleChapterRegistry.buildChapters();

  static listChapters(): PuzzleChapter[] {
    return PuzzleChapterRegistry.chapters;
  }

  static getChapter(id: string): PuzzleChapter | undefined {
    for (let i = 0; i < PuzzleChapterRegistry.chapters.length; i++) {
      if (PuzzleChapterRegistry.chapters[i].id === id) {
        return PuzzleChapterRegistry.chapters[i];
      }
    }
    return undefined;
  }

  static resolveForDiary(entry: DiaryEntry): PuzzleChapter | undefined {
    const raw: string = entry.location + ' ' + entry.title + ' ' + entry.content + ' ' +
      (entry.tags ? entry.tags.join(' ') : '');
    const text: string = raw.toLowerCase();
    if (PuzzleChapterRegistry.matchChuhan(text, raw)) {
      return PuzzleChapterRegistry.getChapter('chapter_chuhan');
    }
    if (raw.indexOf('敦煌') >= 0 || raw.indexOf('莫高窟') >= 0 || raw.indexOf('月牙泉') >= 0 ||
      raw.indexOf('鸣沙山') >= 0) {
      return PuzzleChapterRegistry.getChapter('chapter_dunhuang');
    }
    if (raw.indexOf('潮汕') >= 0 || raw.indexOf('潮州') >= 0 || raw.indexOf('汕头') >= 0 ||
      raw.indexOf('揭阳') >= 0 || raw.indexOf('工夫茶') >= 0 || raw.indexOf('功夫茶') >= 0 ||
      raw.indexOf('英歌舞') >= 0 || raw.indexOf('广济桥') >= 0) {
      return PuzzleChapterRegistry.getChapter('chapter_chaoshan');
    }
    if (raw.indexOf('深圳') >= 0 || raw.indexOf('莲花山') >= 0 || raw.indexOf('世界之窗') >= 0 ||
      raw.indexOf('大梅沙') >= 0 || raw.indexOf('华强北') >= 0 || text.indexOf('shenzhen') >= 0) {
      return PuzzleChapterRegistry.getChapter('chapter_shenzhen');
    }
    if (raw.indexOf('上海') >= 0 || raw.indexOf('外滩') >= 0 || raw.indexOf('陆家嘴') >= 0 ||
      raw.indexOf('东方明珠') >= 0 || raw.indexOf('豫园') >= 0 || raw.indexOf('石库门') >= 0 ||
      raw.indexOf('南京路') >= 0 || raw.indexOf('城隍庙') >= 0 || text.indexOf('shanghai') >= 0) {
      return PuzzleChapterRegistry.getChapter('chapter_shanghai');
    }
    if (raw.indexOf('西湖') >= 0 || raw.indexOf('杭州') >= 0 || raw.indexOf('断桥') >= 0 ||
      raw.indexOf('苏堤') >= 0 || raw.indexOf('雷峰') >= 0 || raw.indexOf('临安') >= 0) {
      return PuzzleChapterRegistry.getChapter('chapter_hangzhou');
    }
    if (text.indexOf('丽江') >= 0 || text.indexOf('lijiang') >= 0 || raw.indexOf('纳西') >= 0) {
      return PuzzleChapterRegistry.getChapter('chapter_lijiang');
    }
    if (text.indexOf('西安') >= 0 || text.indexOf('长安') >= 0 || raw.indexOf('兵马俑') >= 0 ||
      text.indexOf('xian') >= 0 || raw.indexOf('碑林') >= 0 || raw.indexOf('钟楼') >= 0 ||
      raw.indexOf('临潼') >= 0 || raw.indexOf('大雁塔') >= 0) {
      return PuzzleChapterRegistry.getChapter('chapter_xian');
    }
    if (text.indexOf('大理') >= 0 || text.indexOf('洱海') >= 0 || text.indexOf('dali') >= 0 ||
      raw.indexOf('双廊') >= 0 || raw.indexOf('南诏') >= 0) {
      return PuzzleChapterRegistry.getChapter('chapter_dali');
    }
    if (text.indexOf('故宫') >= 0 || text.indexOf('紫禁城') >= 0 || raw.indexOf('午门') >= 0 ||
      raw.indexOf('太和殿') >= 0) {
      return PuzzleChapterRegistry.getChapter('chapter_gugong');
    }
    // 北京较宽，放最后以免抢占其他线
    if (text.indexOf('北京') >= 0) {
      return PuzzleChapterRegistry.getChapter('chapter_gugong');
    }
    return undefined;
  }

  private static matchChuhan(text: string, raw: string): boolean {
    const keys: string[] = [
      '楚汉', '刘邦', '项羽', '沛公', '鸿门', '汉中', '咸阳', '垓下', '约法三章', '暗度陈仓', '乌江'
    ];
    for (let i = 0; i < keys.length; i++) {
      if (raw.indexOf(keys[i]) >= 0) {
        return true;
      }
    }
    if (text.indexOf('chuhan') >= 0 || text.indexOf('liubang') >= 0) {
      return true;
    }
    return false;
  }

  static resolveChapterIdForDiary(entry: DiaryEntry): string {
    const ch: PuzzleChapter | undefined = PuzzleChapterRegistry.resolveForDiary(entry);
    return ch !== undefined ? ch.id : '';
  }

  private static buildChapters(): PuzzleChapter[] {
    const dali: PuzzleChapter = {
      id: 'chapter_dali',
      title: '洱海 · 午夜信号',
      subtitle: 'Ghost in the Blog · 滇西迷城',
      mood: 'surreal-thriller',
      prologue: '【系统日志 00:00】\n' +
        '你打开的不是普通旅行日记。页脚有一行被删改的痕迹：「若你读到这里，说明洱海东岸的信号又被激活了。」\n' +
        '作者自称「幽灵」，在环洱海骑行途中，把南诏故城、白族扎染与一段从未公开的坐标，拆成八层记忆锁。\n' +
        '—— 每一关都是谜，也是一堂课。',
      epilogue: '信号归零。洱海的风从屏幕另一侧吹来。\n' +
        '幽灵留言：「大理从来不只是拍照的背景。它是南诏王国的回声、白族人的日常，也是地图上那道像耳朵的湖。」\n' +
        '你带走的，不只是一个通关徽章，还有八段被重新拼合的历史。',
      levels: [
        {
          id: 'dali_1',
          title: '第 1 关 · 湖形道标',
          story: '「我的第一个藏身处，在湖东岸。湖水在月光下像某种器官在呼吸——古人因此为它命名。」',
          lore: '【玩中学·地理】洱海位于云南大理白族自治州，是云南第二大淡水湖。湖面海拔约 1972 米，因形状东窄西宽、形如人耳，古称「叶榆泽」，俗名洱海。',
          prompt: '输入这座湖的中文名称（两个字）。',
          type: 'text',
          answers: ['洱海'],
          hint: '云南大理旁边，耳形湖泊。',
          learnFact: '洱海是高原断层湖泊，与苍山相依，形成「风花雪月」中的「洱海月」。'
        },
        {
          id: 'dali_2',
          title: '第 2 关 · 南诏王城',
          story: '「公元 738 年，蒙舍诏统一六诏。幽灵在日记里留下一个年份——南诏被大唐册封、定都洱海之滨的那一年。」',
          lore: '【玩中学·历史】南诏（738—902）是唐时洱海地区的地方政权，开元二十七年（739 年）皮罗阁受封「云南王」。大理古城一带长期是滇西政治中心，后大理国续写此城记忆。',
          prompt: '南诏统一六诏、建立政权的大致年份？（输入四位数字，如 738）',
          type: 'text',
          answers: ['738', '739'],
          hint: '8 世纪中叶，比唐朝玄宗时代略早。',
          learnFact: '南诏与唐、吐蕃周旋，是理解云南多民族格局的关键一页。'
        },
        {
          id: 'dali_3',
          title: '第 3 关 · 苍十九峰',
          story: '「西望苍山，雪线之上峰峦连绵。作者数过能望见的峰数——与一名守城人告诉他的数字相同。」',
          lore: '【玩中学·自然】苍山位于洱海西侧，由十九座山峰组成，最高峰马龙峰海拔 4122 米。苍山十九峰与洱海十八溪相映，是大理最著名的山水格局。',
          prompt: '苍山共有多少座山峰？（输入数字）',
          type: 'text',
          answers: ['19', '十九'],
          hint: '「十九峰十八溪」里的峰数。',
          learnFact: '苍山洱海国家级自然保护区保护着这一独特的高原湖泊—山脉生态系统。'
        },
        {
          id: 'dali_4',
          title: '第 4 关 · 白族扎染',
          story: '「古城巷口，板蓝根的气味。幽灵说：真正的密钥不是颜色，而是世代居住在此的民族之名。」',
          lore: '【玩中学·民俗】大理是白族主要聚居区。周城等地扎染技艺历史悠久，以板蓝根为染料，图案多取材于自然与神话，2006 年列入国家级非遗名录。',
          prompt: '此地主体世居民族名称？（两个字，如：汉族）',
          type: 'text',
          answers: ['白族'],
          hint: '与「扎染」「三道茶」密切相关的民族。',
          learnFact: '白族有本民族语言，三月街、绕三灵等节庆连接着苍山洱海的人文记忆。'
        },
        {
          id: 'dali_5',
          title: '第 5 关 · 访问日志',
          story: '「我黑进了自己的旧服务器——可笑吧？日志里有一个 IP，在午夜反复请求一段不该存在的后台脚本。」',
          lore: '【玩中学·信息安全】访问日志记录时间、IP、请求路径。异常 IP 往往意味着扫描或未授权访问，是入门安全分析的常见练习。',
          prompt: '找出唯一访问 /admin.php 的 IP 地址。',
          type: 'log',
          answers: ['207.46.13.13'],
          hint: '在 03:00:00 那条记录里。',
          learnFact: '读懂日志是数字时代的基本素养——旅行记忆上云，也要学会辨认「异常访客」。'
        },
        {
          id: 'dali_6',
          title: '第 6 关 · 文献名邦',
          story: '「大理古城四门，西门朝向苍山。城门上匾额四字，是这座城在明清时期最引以为傲的称号。」',
          lore: '【玩中学·文化】大理古城始建于明洪武十五年（1382），四门分别称通海、苍洱、承恩、仁和。清代重修后享有「文献名邦」之誉，反映滇西科举与文教传统。',
          prompt: '古城被誉为「文献____」？（填缺失的两个字）',
          type: 'text',
          answers: ['名邦', '文献名邦'],
          hint: '与文教、科举相关的四字称号后两字。',
          learnFact: '大理古城并非南诏皇城原址，却是今天最能触摸滇西文脉的步行街区之一。'
        },
        {
          id: 'dali_7',
          title: '第 7 关 · 偏移密文',
          story: '「幽灵用了最老的加密：凯撒。偏移量写在上一关 IP 的最后一段——13。密文只有五个字母：KHOOR。」',
          lore: '【玩中学·密码学】凯撒密码将字母在字母表中平移固定位数。偏移 13 时，K→H、H→E……可还原出常见英文问候语。',
          prompt: '解密 KHOOR（偏移 13）后的英文单词。',
          type: 'cipher',
          answers: ['hello'],
          hint: '五个字母的日常问候语。',
          learnFact: '古典密码学是现代加密的启蒙——旅行日记若含私密坐标，也可用类似思路做「轻量混淆」。'
        },
        {
          id: 'dali_8',
          title: '第 8 关 · 午夜坐标',
          story: '「最后一道锁：把洱海东岸最知名的观景小镇名字倒写进系统——六个字母，全小写。」',
          lore: '【玩中学·地名】双廊古镇位于洱海东北岸，以海景民宿与艺术村落闻名，是环洱海骑行线上的标志性站点。',
          prompt: '观景小镇「双廊」的拼音（无空格，全小写）。',
          type: 'text',
          answers: ['shuanglang'],
          hint: 'shuāng lǎng 连写。',
          learnFact: '双廊与玉几岛、南诏风情岛一带，构成了现代人认识洱海最鲜活的切片。'
        }
      ]
    };

    const gugong: PuzzleChapter = {
      id: 'chapter_gugong',
      title: '禁城 · 子时钟声',
      subtitle: 'Ghost in the Blog · 紫禁残响',
      mood: 'surreal-thriller',
      prologue: '【系统日志 23:59】\n' +
        '午门的影子比白天更长。日记作者声称，他在子夜记录下了「皇城里最后一个回声」。\n' +
        '红墙、黄瓦、编号门钉、玉玺失踪的传闻……每一页都是虚构惊悚，却都扣在真实历史上。\n' +
        '—— 推开这扇门，你会害怕，也会更懂这座城。',
      epilogue: '钟声停在子时。\n' +
        '幽灵留言：「故宫不是景点列表，而是六百年帝制与工匠智慧的压缩包。你解锁的，是它愿意告诉外人的那一部分。」\n' +
        '请带着敬畏继续旅行——真实世界里的红墙，比任何谜题都更震撼。',
      levels: [
        {
          id: 'gugong_1',
          title: '第 1 关 · 永乐肇建',
          story: '「永乐皇帝把都城从南京北迁，下诏营建宫城。日记残页只余开工年份——明成祖雄心最盛的那一年。」',
          lore: '【玩中学·历史】北京故宫始建于明永乐四年（1406 年），永乐十八年（1420 年）建成。是明、清两代皇宫，世界上现存规模最大、保存最完整的木结构宫殿建筑群。',
          prompt: '故宫开始营建的年份？（四位数字）',
          type: 'text',
          answers: ['1406'],
          hint: '15 世纪初，永乐年间。',
          learnFact: '宫城布局严格遵循中轴对称与礼制等级，体现「天人合一」的营造思想。'
        },
        {
          id: 'gugong_2',
          title: '第 2 关 · 紫禁城名',
          story: '「百姓叫它紫禁城。紫色对应天上的____，皇帝自称天子，城池因此得名。」',
          lore: '【玩中学·礼制】「紫」指紫微垣，古代星象中的天帝居所；「禁」指禁地。宫城总面积约 72 万平方米，有城墙、护城河与角楼完整防御体系。',
          prompt: '「紫」对应天上哪座星垣？（两个字）',
          type: 'text',
          answers: ['紫微', '紫微垣'],
          hint: '天帝居住的星区名称前两字。',
          learnFact: '命名把人间皇权与天文秩序绑定，是理解中国古代建筑话语的关键。'
        },
        {
          id: 'gugong_3',
          title: '第 3 关 · 午门正中',
          story: '「我从正门入宫。那道「凹」字形的大门，是举行大典时皇帝出入的正门——不是刑场斩首的地方（那是民间误会）。」',
          lore: '【玩中学·建筑】午门是故宫南门，正中门洞仅供皇帝出入。明代「廷杖」在午门外廷举行，但并非日常斩首刑场；民间「推出午门斩首」多为演义。',
          prompt: '这座正门叫什么？（两个字）',
          type: 'text',
          answers: ['午门'],
          hint: '十二时辰中的「午」对应正南。',
          learnFact: '午门城楼是重要礼仪空间，也是今天游客进入故宫的常见路径。'
        },
        {
          id: 'gugong_4',
          title: '第 4 关 · 太和殿',
          story: '「穿过内金水桥，眼前是三大殿之首。举行登基、大婚、册封皇后等重大典礼的殿堂，匾额上书四字。」',
          lore: '【玩中学·建筑】太和殿俗称「金銮殿」，是故宫外朝最高等级建筑，重檐庑殿顶，殿内金砖铺地。殿名寓意天下太平、和谐一统。',
          prompt: '这座正殿的名称？（三个字）',
          type: 'text',
          answers: ['太和殿'],
          hint: '「____殿」——外朝第一殿。',
          learnFact: '外朝三大殿（太和、中和、保和）与内廷后三宫，构成宫廷礼制中轴。'
        },
        {
          id: 'gugong_5',
          title: '第 5 关 · 九千九百九十九间',
          story: '「传说宫里房屋有九千九百九十九间半——半间留给天上神仙。幽灵要你输入这个传说数字（阿拉伯数字）。」',
          lore: '【玩中学·营造】民间传说故宫有 9999.5 间房屋，象征皇权「近乎万间」却不敢逾天。1973 年实测统计约 8707 间，传说仍是最深入大众记忆的数字符号。',
          prompt: '传说中的整数部分房间数？',
          type: 'text',
          answers: ['9999', '九千九百九十九'],
          hint: '四个相同的数字。',
          learnFact: '传说与实测的差异，本身就是文化传播史的一部分。'
        },
        {
          id: 'gugong_6',
          title: '第 6 关 · 末代皇帝',
          story: '「1924 年，冯玉祥部驱逐出宫。中国最后一位皇帝在养心殿写下退位后的人生——他的名字，是二十世纪最戏剧性的句号之一。」',
          lore: '【玩中学·近代史】爱新觉罗·溥仪（1906—1967）三岁即位，1912 年退位，仍居宫中至 1924 年。其人生连接帝制终结与近代中国巨变，是故宫从皇宫走向博物馆的重要背景。',
          prompt: '末代皇帝姓名？（两个字）',
          type: 'text',
          answers: ['溥仪'],
          hint: '姓爱新觉罗，单名……',
          learnFact: '故宫 1925 年成立故宫博物院，标志着从「禁城」到「公众遗产」的转折。'
        },
        {
          id: 'gugong_7',
          title: '第 7 关 · 世界遗产',
          story: '「幽灵在联合国遗产名录的编号旁，留下了一个年份——故宫被列入世界遗产名录的那一年。」',
          lore: '【玩中学·遗产】1987 年，故宫被列入联合国教科文组织《世界遗产名录》，评价其为中国明清两代的皇家宫殿，是世界上最大的宫殿建筑群。',
          prompt: '列入世界遗产的年份？（四位数字）',
          type: 'text',
          answers: ['1987'],
          hint: '20 世纪 80 年代中后期。',
          learnFact: '世界遗产身份意味着全球共同保护责任，也提升了公众历史教育价值。'
        },
        {
          id: 'gugong_8',
          title: '第 8 关 · 子时必须',
          story: '「子时钟声敲响时，影子会落在乾清宫前的铜鹤上。输入古代十二时辰中「子时」对应的地支（一个字）。」',
          lore: '【玩中学·时间】古代一夜分十二时辰，子时约为 23:00—01:00，地支为「子」，是一天重新开始之时。宫廷报时、祭祀活动多依此历法。',
          prompt: '子时的地支？（一个字）',
          type: 'text',
          answers: ['子'],
          hint: '子丑寅卯中的第一个。',
          learnFact: '十二时辰与天干地支，是读懂宫廷仪式时间线索的钥匙。'
        }
      ]
    };

    const extra: PuzzleChapter[] = PuzzleExtraChapters.build();
    const more: PuzzleChapter[] = PuzzleMoreChapters.build();
    return [
      dali, gugong, extra[0], extra[1], extra[2],
      more[0], more[1], more[2], more[3], more[4]
    ];
  }
}
