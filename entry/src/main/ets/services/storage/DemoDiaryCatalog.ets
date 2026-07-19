import { createEmptyDiary, DiaryEntry } from '../../model/DiaryModels';

/**
 * 演示用示例日记（画廊 + 地图红旗 + 闯关入口）
 */
export class DemoDiaryCatalog {
  static all(): DiaryEntry[] {
    const list: DiaryEntry[] = [];
    list.push(DemoDiaryCatalog.make(
      'diary_demo_dali',
      '云南大理慢旅行',
      '环洱海骑行时，日记页脚出现一行乱码：「叶榆泽在呼吸」。古城扎染作坊里，板蓝根的气味像某种密钥。' +
        '南诏的年份、苍山十九峰、文献名邦……像被拆开的记忆锁。若你听到午夜信号，请打开幽灵闯关。',
      '云南 · 大理 · 洱海',
      25.6065, 100.2676,
      ['旅行', '大理', '解谜'],
      true
    ));
    list.push(DemoDiaryCatalog.make(
      'diary_demo_shuanglang',
      '双廊午夜观湖',
      '双廊的民宿阳台正对洱海。凌晨三点，湖面像一面旧显示器。有人在日志里留下 IP，有人用凯撒密码写下 hello。' +
        '拼音口令是 shuanglang——这是洱海线的最后一道锁。',
      '云南 · 双廊',
      25.9120, 100.1950,
      ['大理', '双廊', '风景'],
      false
    ));
    list.push(DemoDiaryCatalog.make(
      'diary_demo_gugong',
      '北京故宫一日',
      '从午门走进紫禁城，红墙把天空切成窄条。太和殿前有人低声说「紫微」，像在对星空报到。' +
        '子时钟声响起时，日记自动翻到末代皇帝那一页——幽灵说：这不是景点打卡，是六百年的回声。',
      '北京 · 故宫',
      39.9163, 116.3972,
      ['北京', '古建筑', '解谜'],
      true
    ));
    list.push(DemoDiaryCatalog.make(
      'diary_demo_xian',
      '西安城墙与碑林',
      '明城墙一圈骑下来，腿比书法还酸。碑林里王羲之的「行」字像在走路。有人说长安有十三层时间叠在一起——' +
        '兵马俑、丝路、大雁塔……点开红旗，便是「千年封印」。',
      '陕西 · 西安',
      34.3416, 108.9398,
      ['西安', '历史', '解谜'],
      false
    ));
    list.push(DemoDiaryCatalog.make(
      'diary_demo_bingmayong',
      '临潼兵马俑半日',
      '地下军团苏醒的声音，像陶片互相碰撞。拓片背面写着：丝绸之路从长安出发。' +
        '这一篇日记绑定西安线——秦俑是第一道封印。',
      '陕西 · 临潼 · 兵马俑',
      34.3848, 109.2734,
      ['西安', '兵马俑', '历史'],
      false
    ));
    list.push(DemoDiaryCatalog.make(
      'diary_demo_lijiang',
      '丽江古城慢游',
      '四方街的石板被月光洗亮。Wi‑Fi 名叫「东巴_勿忘」。纳西古乐从会堂溢出，玉龙雪山像一封未拆的信。' +
        '茶马古道的铃声还在巷子里——打开闯关，听古城回响。',
      '云南 · 丽江',
      26.8550, 100.2270,
      ['丽江', '纳西', '解谜'],
      false
    ));
    list.push(DemoDiaryCatalog.make(
      'diary_demo_chuhan',
      '楚汉争霸 · 重走沛公路',
      '竹简残卷《沛公行记》：亭长起兵，约法三章，鸿门一宴，暗度陈仓，垓下悲歌，终定长安。' +
        '刘邦一路经历被拆成八段谜题——玩中学，读懂楚汉。',
      '陕西 · 咸阳 · 楚汉',
      34.3296, 108.7088,
      ['楚汉', '刘邦', '历史'],
      true
    ));
    list.push(DemoDiaryCatalog.make(
      'diary_demo_hongmen',
      '鸿门宴故地夜记',
      '临潼鸿门一带，风里有酒气与杀机。范增举玦，项伯夜见张良——这一夜决定沛公能否活到称帝。' +
        '日记标题含「鸿门」，直接进入楚汉章节第 4 关语境。',
      '陕西 · 临潼 · 鸿门',
      34.3620, 109.2000,
      ['楚汉', '鸿门', '历史'],
      false
    ));
    list.push(DemoDiaryCatalog.make(
      'diary_demo_hangzhou',
      '杭州西湖烟雨',
      '断桥并未断，只是雪与湖的分界。苏堤上有人背苏轼，雷峰塔影斜进伞面。龙井茶香混着南宋临安的潮气——' +
        '幽灵明信片写着：西湖的密码在西子眼里。',
      '浙江 · 杭州 · 西湖',
      30.2420, 120.1480,
      ['杭州', '西湖', '解谜'],
      true
    ));
    list.push(DemoDiaryCatalog.make(
      'diary_demo_dunhuang',
      '敦煌莫高窟朝圣',
      '鸣沙山的风把飞天吹进日记。藏经洞的尘埃未散，月牙泉弯成一枚旧印章。' +
        '丝绸之路在这里拐弯——打开「飞天沙漏」，把文明颗粒重新聚拢。',
      '甘肃 · 敦煌 · 莫高窟',
      40.0417, 94.8097,
      ['敦煌', '丝路', '解谜'],
      false
    ));
    list.push(DemoDiaryCatalog.make(
      'diary_demo_shanghai',
      '上海一日游经典路线',
      '路线：外滩万国建筑 → 南京路步行街 → 豫园·城隍庙小吃 → 新天地石库门 → 陆家嘴看东方明珠。' +
        '黄浦江夜风里有人用短波说：这座城本身就是一道谜。打开「外滩电波」，按一日游动线闯八关。',
      '上海 · 外滩',
      31.2396, 121.4906,
      ['上海', '外滩', '解谜'],
      true
    ));
    list.push(DemoDiaryCatalog.make(
      'diary_demo_lujiazui',
      '陆家嘴天际线夜记',
      '从浦东回望外滩弧线，东方明珠像一枚别在江上的胸针。日记页脚写着「海派」两字——' +
        '不是魔都口号，而是这条旅游路线的文化收官。绑定上海闯关线。',
      '上海 · 陆家嘴 · 东方明珠',
      31.2397, 121.4999,
      ['上海', '陆家嘴', '风景'],
      false
    ));
    list.push(DemoDiaryCatalog.make(
      'diary_demo_chaoshan',
      '潮汕美食文化三日',
      '路线：潮州牌坊街—广济桥—工夫茶—牛肉火锅—英歌舞（若逢节庆）—汕头小公园开埠区。' +
        '油纸上写着：先喝茶，再吃饭。打开「工夫茶叙」，用八关读懂潮汕。',
      '广东 · 潮州 · 潮汕',
      23.6618, 116.6226,
      ['潮汕', '潮州', '美食'],
      true
    ));
    list.push(DemoDiaryCatalog.make(
      'diary_demo_shantou',
      '汕头小公园半日',
      '骑楼阴影里有海风与鱼露味。从开埠商埠走到夜市，日记标注「潮汕」——' +
        '与潮州线同一章节，互补「古城—商埠」双城叙事。',
      '广东 · 汕头',
      23.3541, 116.6820,
      ['潮汕', '汕头', '历史'],
      false
    ));
    list.push(DemoDiaryCatalog.make(
      'diary_demo_shenzhen',
      '深圳改革与湾区一日',
      '路线：莲花山邓小平铜像—市民中心天际线—华侨城世界之窗—科技园意象—东部大梅沙。' +
        '信号 SZ-1979：从小渔村到创新之城。打开「改革灯塔」闯关。',
      '广东 · 深圳 · 莲花山',
      22.5535, 114.0545,
      ['深圳', '特区', '解谜'],
      true
    ));
    return list;
  }

  private static make(
    id: string,
    title: string,
    content: string,
    location: string,
    lat: number,
    lng: number,
    tags: string[],
    favorite: boolean
  ): DiaryEntry {
    const e: DiaryEntry = createEmptyDiary();
    e.id = id;
    e.title = title;
    e.content = content;
    e.location = location;
    e.date = e.createdAt.substring(0, 10);
    e.latitude = lat;
    e.longitude = lng;
    e.tags = tags;
    e.mood = '探索';
    e.isPublic = true;
    e.favorite = favorite;
    e.synced = false;
    return e;
  }
}
