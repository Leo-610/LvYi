import { MapPin } from '../../model/DiaryModels';
import { AmapConfig } from './AmapConfig';

/**
 * 生成高德卫星实景地图 HTML（供 ArkWeb 加载）
 */
export class AmapHtmlBuilder {
  static build(pins: MapPin[], focusId: string): string {
    const pinsJson: string = AmapHtmlBuilder.pinsToJson(pins);
    const focus: string = focusId.length > 0 ? focusId : '';
    const key: string = AmapConfig.WEB_KEY;
    const secret: string = AmapConfig.SECURITY_JS_CODE;

    return `<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no"/>
<title>足迹地图</title>
<style>
  html,body,#map{margin:0;padding:0;width:100%;height:100%;background:#1a1f1c;overflow:hidden;}
  /* 缩放控件在 WebView 里更易点 */
  .amap-toolbar{transform:scale(1.05);transform-origin:bottom right;}
</style>
<script type="text/javascript">
  window._AMapSecurityConfig={securityJsCode:"${secret}"};
</script>
<script src="https://webapi.amap.com/maps?v=2.0&key=${key}&plugin=AMap.ToolBar,AMap.Scale"></script>
</head>
<body>
<div id="map"></div>
<script>
  var FOOTPRINTS=${pinsJson};
  var FOCUS_ID=${JSON.stringify(focus)};
  var map=null;
  var markers=[];

  function safeText(s){
    return String(s||"").replace(/[<>&"']/g,"");
  }

  function initMap(){
    if(typeof AMap==="undefined"){
      document.body.innerHTML='<div style="padding:16px;color:#fff;font:14px sans-serif">高德地图加载失败，请检查网络与 Key</div>';
      return;
    }
    var center=[104.195397,35.86166];
    var zoom=4;
    if(FOOTPRINTS.length===1){
      center=[FOOTPRINTS[0].lng,FOOTPRINTS[0].lat];
      zoom=11;
    }else if(FOOTPRINTS.length>1){
      center=[FOOTPRINTS[0].lng,FOOTPRINTS[0].lat];
      zoom=5;
    }
    map=new AMap.Map("map",{
      viewMode:"3D",
      zoom:zoom,
      center:center,
      zoomEnable:true,
      dragEnable:true,
      doubleClickZoom:true,
      scrollWheel:true,
      layers:[
        new AMap.TileLayer.Satellite(),
        new AMap.TileLayer.RoadNet()
      ]
    });
    try{
      map.addControl(new AMap.ToolBar({
        position:{right:"10px",bottom:"48px"},
        locate:false,
        liteStyle:false
      }));
      map.addControl(new AMap.Scale({
        position:{left:"10px",bottom:"10px"}
      }));
    }catch(e){}
    renderMarkers(FOOTPRINTS);
    if(FOCUS_ID){ focusPin(FOCUS_ID); }
    if(FOOTPRINTS.length>1){
      try{ map.setFitView(markers,{padding:[48,48,48,48]}); }catch(e){}
    }
  }

  function clearMarkers(){
    for(var i=0;i<markers.length;i++){ markers[i].setMap(null); }
    markers=[];
  }

  /* 小红旗标点（对齐地图相册风格） */
  function flagHtml(shared){
    var fill=shared?"#FF5252":"#E53935";
    return '<div style="width:28px;height:36px;filter:drop-shadow(0 1px 2px rgba(0,0,0,.4))">'+
      '<svg width="28" height="36" viewBox="0 0 28 36" xmlns="http://www.w3.org/2000/svg">'+
      '<line x1="5" y1="2" x2="5" y2="34" stroke="#2A2A2A" stroke-width="2.2" stroke-linecap="round"/>'+
      '<path d="M6 3.5 L23 9 L6 15.5 Z" fill="'+fill+'"/>'+
      '<circle cx="5" cy="34" r="2.4" fill="#2A2A2A"/>'+
      '</svg></div>';
  }

  function renderMarkers(list){
    clearMarkers();
    for(var i=0;i<list.length;i++){
      (function(p){
        var marker=new AMap.Marker({
          position:[p.lng,p.lat],
          title:p.title,
          offset:new AMap.Pixel(-5,-34),
          content:flagHtml(!!p.shared)
        });
        marker.on("click",function(){
          map.setZoomAndCenter(12,[p.lng,p.lat]);
          marker.setLabel({
            direction:"top",
            offset:new AMap.Pixel(0,-4),
            content:'<div style="padding:4px 8px;background:rgba(0,0,0,.72);color:#fff;border-radius:6px;font:12px sans-serif;white-space:nowrap">'+
              safeText(p.title)+(p.location?(" · "+safeText(p.location)):"")+" · 点下方列表「闯关」</div>"
          });
          try{ window.location.href="puzzle://open/"+encodeURIComponent(p.id); }catch(e){}
        });
        marker.setMap(map);
        markers.push(marker);
      })(list[i]);
    }
  }

  function setFootprints(list){
    FOOTPRINTS=list||[];
    if(!map){ return; }
    renderMarkers(FOOTPRINTS);
    if(FOOTPRINTS.length>1){
      try{ map.setFitView(markers,{padding:[48,48,48,48]}); }catch(e){}
    }else if(FOOTPRINTS.length===1){
      map.setZoomAndCenter(11,[FOOTPRINTS[0].lng,FOOTPRINTS[0].lat]);
    }
  }

  function focusPin(id){
    if(!map||!id){ return; }
    for(var i=0;i<FOOTPRINTS.length;i++){
      if(FOOTPRINTS[i].id===id){
        var p=FOOTPRINTS[i];
        map.setZoomAndCenter(12,[p.lng,p.lat]);
        return;
      }
    }
  }

  function locateTo(lng,lat){
    if(!map){ return; }
    map.setZoomAndCenter(14,[lng,lat]);
    new AMap.Marker({
      position:[lng,lat],
      offset:new AMap.Pixel(-5,-34),
      content:flagHtml(false)
    }).setMap(map);
  }

  window.setFootprints=setFootprints;
  window.focusPin=focusPin;
  window.locateTo=locateTo;
  window.onload=initMap;
</script>
</body>
</html>`;
  }

  private static pinsToJson(pins: MapPin[]): string {
    const parts: string[] = [];
    for (let i = 0; i < pins.length; i++) {
      const p: MapPin = pins[i];
      parts.push('{"id":' + JSON.stringify(p.id) +
        ',"title":' + JSON.stringify(p.title) +
        ',"location":' + JSON.stringify(p.location) +
        ',"lat":' + p.latitude.toString() +
        ',"lng":' + p.longitude.toString() +
        ',"shared":' + (p.isShared ? 'true' : 'false') + '}');
    }
    return '[' + parts.join(',') + ']';
  }

  static pinsJsArray(pins: MapPin[]): string {
    return AmapHtmlBuilder.pinsToJson(pins);
  }
}
