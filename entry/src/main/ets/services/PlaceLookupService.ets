export class PlaceHit {
  name: string = '';
  latitude: number = 0;
  longitude: number = 0;
  type: string = '';
}

/**
 * 地点检索（对齐原站本地地名词库，免 Key）
 */
export class PlaceLookupService {
  private static instance: PlaceLookupService = new PlaceLookupService();
  private places: PlaceHit[] = [];

  static getInstance(): PlaceLookupService {
    return PlaceLookupService.instance;
  }

  constructor() {
    this.seed();
  }

  search(keywordRaw: string): PlaceHit[] {
    const keyword: string = keywordRaw.trim();
    if (keyword.length === 0) {
      return [];
    }
    const hits: PlaceHit[] = [];
    for (let i = 0; i < this.places.length; i++) {
      const p: PlaceHit = this.places[i];
      if (p.name.indexOf(keyword) >= 0 || keyword.indexOf(p.name) >= 0) {
        hits.push(p);
      }
      if (hits.length >= 12) {
        break;
      }
    }
    return hits;
  }

  private add(name: string, lat: number, lon: number, type: string): void {
    const p: PlaceHit = new PlaceHit();
    p.name = name;
    p.latitude = lat;
    p.longitude = lon;
    p.type = type;
    this.places.push(p);
  }

  private seed(): void {
    this.add('北京', 39.9042, 116.4074, '直辖市');
    this.add('上海', 31.2304, 121.4737, '直辖市');
    this.add('广州', 23.1291, 113.2644, '广东省会');
    this.add('深圳', 22.5431, 114.0579, '广东特区');
    this.add('杭州', 30.2741, 120.1551, '浙江省会');
    this.add('南京', 32.0603, 118.7969, '江苏省会');
    this.add('成都', 30.6624, 104.0633, '四川省会');
    this.add('西安', 34.3416, 108.9398, '陕西省会');
    this.add('武汉', 30.5928, 114.3055, '湖北省会');
    this.add('昆明', 25.0389, 102.7183, '云南省会');
    this.add('大理', 25.6065, 100.2676, '云南城市');
    this.add('洱海', 25.69, 100.19, '云南景点');
    this.add('丽江', 26.8550, 100.2270, '云南城市');
    this.add('三亚', 18.2528, 109.5007, '海南城市');
    this.add('厦门', 24.4798, 118.0819, '福建城市');
    this.add('青岛', 36.0671, 120.3826, '山东城市');
    this.add('拉萨', 29.6520, 91.1722, '西藏省会');
    this.add('乌鲁木齐', 43.8256, 87.6168, '新疆省会');
    this.add('故宫', 39.9163, 116.3972, '北京古建筑');
    this.add('天安门', 39.9055, 116.3976, '北京地标');
    this.add('颐和园', 39.9998, 116.2754, '北京园林');
    this.add('万里长城', 40.4319, 116.5704, '北京古建筑');
    this.add('东方明珠', 31.2397, 121.4999, '上海建筑');
    this.add('外滩', 31.2396, 121.4906, '上海地标');
    this.add('上海迪士尼', 31.1453, 121.6669, '上海景点');
    this.add('西湖', 30.2420, 120.1480, '杭州景点');
    this.add('灵隐寺', 30.2417, 120.0986, '杭州寺庙');
    this.add('黄山', 30.1327, 118.1689, '安徽景点');
    this.add('九寨沟', 33.2600, 103.9180, '四川景点');
    this.add('张家界', 29.1274, 110.4792, '湖南景点');
    this.add('桂林', 25.2736, 110.2900, '广西城市');
    this.add('阳朔', 24.7785, 110.4966, '广西景点');
    this.add('平遥古城', 37.1987, 112.1784, '山西古城');
    this.add('北京大学', 39.9990, 116.3161, '北京高校');
    this.add('清华大学', 40.0003, 116.3264, '北京高校');
    this.add('广州塔', 23.1051, 113.3240, '广州建筑');
    this.add('大理站', 25.59, 100.24, '云南高铁站');
    this.add('双廊', 25.9120, 100.1950, '云南景点');
    this.add('兵马俑', 34.3848, 109.2734, '陕西景点');
    this.add('临潼', 34.3667, 109.2140, '陕西区县');
    this.add('鸿门', 34.3620, 109.2000, '陕西景点');
    this.add('咸阳', 34.3296, 108.7088, '陕西城市');
    this.add('敦煌', 40.1421, 94.6620, '甘肃城市');
    this.add('莫高窟', 40.0417, 94.8097, '甘肃景点');
    this.add('月牙泉', 40.0870, 94.6690, '甘肃景点');
    this.add('断桥', 30.2570, 120.1485, '杭州景点');
    this.add('雷峰塔', 30.2315, 120.1488, '杭州景点');
    this.add('苏堤', 30.2410, 120.1350, '杭州景点');
    this.add('陆家嘴', 31.2354, 121.5055, '上海地标');
    this.add('豫园', 31.2272, 121.4920, '上海园林');
    this.add('城隍庙', 31.2258, 121.4925, '上海景点');
    this.add('南京路', 31.2345, 121.4750, '上海商街');
    this.add('石库门', 31.2200, 121.4750, '上海建筑');
    this.add('新天地', 31.2205, 121.4748, '上海街区');
    this.add('潮州', 23.6618, 116.6226, '广东城市');
    this.add('汕头', 23.3541, 116.6820, '广东城市');
    this.add('揭阳', 23.5497, 116.3727, '广东城市');
    this.add('潮汕', 23.5500, 116.5500, '广东区域');
    this.add('广济桥', 23.6650, 116.6500, '潮州景点');
    this.add('莲花山', 22.5535, 114.0545, '深圳公园');
    this.add('世界之窗', 22.5400, 113.9740, '深圳景点');
    this.add('大梅沙', 22.5980, 114.3100, '深圳海滩');
    this.add('华强北', 22.5450, 114.0850, '深圳商圈');
  }
}
