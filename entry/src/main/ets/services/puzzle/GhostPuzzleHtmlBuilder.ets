import { PuzzleChapter } from '../../model/PuzzleModels';

/** WebView 注入用 JSON 载荷 */
class GhostPuzzlePayload {
  levels: object[] = [];
  prologue: string = '';
  epilogue: string = '';
}

/**
 * 幽灵日记 CRT 闯关页（故事 + 百科 + 谜题）
 */
export class GhostPuzzleHtmlBuilder {
  static build(chapter: PuzzleChapter, startLevel: number, diaryTitle: string): string {
    const payload: GhostPuzzlePayload = new GhostPuzzlePayload();
    payload.levels = chapter.levels;
    payload.prologue = chapter.prologue;
    payload.epilogue = chapter.epilogue;
    const levelsJson: string = GhostPuzzleHtmlBuilder.safeJson(payload);
    const start: number = startLevel >= chapter.levels.length ? chapter.levels.length - 1 : startLevel;
    const title: string = GhostPuzzleHtmlBuilder.escape(chapter.title);
    const subtitle: string = GhostPuzzleHtmlBuilder.escape(chapter.subtitle);
    const diary: string = GhostPuzzleHtmlBuilder.escape(diaryTitle);
    const total: string = chapter.levels.length.toString();

    return `<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no"/>
<title>${title}</title>
<style>
*{box-sizing:border-box}
html,body{margin:0;padding:0;background:#0a0a0a;color:#00ff41;font:14px/1.65 "Courier New",monospace;min-height:100%}
.scan{pointer-events:none;position:fixed;inset:0;background:repeating-linear-gradient(0deg,rgba(0,0,0,.12) 0,rgba(0,0,0,.12) 1px,transparent 2px,transparent 4px);z-index:999}
.wrap{padding:16px 18px 48px;max-width:680px;margin:0 auto}
.bios{font-size:11px;color:#6f6;opacity:.9;margin-bottom:12px;border-left:2px solid #00ff41;padding-left:10px;line-height:1.5}
h1{font-size:18px;margin:0 0 4px;text-shadow:0 0 8px rgba(0,255,65,.35)}
.sub{font-size:12px;color:#7cfc7c;margin-bottom:14px}
.prologue{background:rgba(0,40,0,.4);border:1px dashed #2a6a2a;border-radius:8px;padding:12px;margin-bottom:16px;font-size:12px;color:#9fdf9f;white-space:pre-wrap;line-height:1.6}
.card{background:rgba(0,30,0,.35);border:1px solid #1a5c1a;border-radius:8px;padding:14px;margin-bottom:14px}
.card.done{border-color:#333;color:#6a6}
.lv-title{font-size:13px;color:#ffff66;margin-bottom:8px;font-weight:bold}
.story{font-size:12px;color:#c8ffc8;margin:8px 0;padding-left:8px;border-left:2px solid #3a7a3a;font-style:italic;white-space:pre-wrap;line-height:1.55}
.lore{background:rgba(0,50,80,.35);border:1px solid #1a4a6a;border-radius:6px;padding:10px;font-size:11px;color:#7ec8e8;margin:10px 0;line-height:1.55;white-space:pre-wrap}
.prompt{font-size:13px;color:#b8ffb8;margin:10px 0;white-space:pre-wrap}
.log{background:#050505;border:1px solid #1a3a1a;padding:10px;font-size:11px;color:#8f8;overflow-x:auto;margin:10px 0;max-height:160px;overflow-y:auto;white-space:pre-wrap}
input{width:100%;padding:10px 12px;background:#000;border:1px solid #00ff41;color:#00ff41;border-radius:4px;font:inherit;margin-bottom:8px}
button{padding:8px 14px;background:#001a00;border:1px solid #00ff41;color:#00ff41;border-radius:4px;font:inherit;margin-right:8px;margin-top:4px}
button.sec{border-color:#555;color:#aaa}
.msg{font-size:12px;min-height:20px;margin-top:6px;line-height:1.5}
.msg.err{color:#ff5555}
.msg.ok{color:#7fff7f}
.learn{margin-top:8px;padding:8px;background:rgba(80,60,0,.25);border:1px solid #6a5a1a;color:#e8d878;font-size:11px;border-radius:4px;display:none}
.learn.show{display:block}
.end{display:none;padding:20px 0}
.end.show{display:block}
.epilogue{background:rgba(0,40,0,.45);border:1px solid #2a6a2a;border-radius:8px;padding:14px;font-size:12px;color:#9fdf9f;white-space:pre-wrap;line-height:1.65;margin-top:12px}
.badge{display:inline-block;padding:4px 10px;border:1px solid #ffff66;color:#ffff66;font-size:11px;margin-top:14px}
.progress{font-size:11px;color:#5a8a5a;margin-bottom:12px}
</style>
</head>
<body>
<div class="scan"></div>
<div class="wrap">
  <div class="bios">GHOST_IN_THE_BLOG.EXE · 记忆迷宫 · 玩中学模式<br/>绑定日记：${diary}</div>
  <h1>${title}</h1>
  <div class="sub">${subtitle} · 共 ${total} 关</div>
  <div class="progress" id="progress"></div>
  <div class="prologue" id="prologue"></div>
  <div id="levels"></div>
  <div class="end" id="end">
    <div style="font-size:16px;color:#ffff66">章节回响已确认</div>
    <div class="epilogue" id="epilogue"></div>
    <div class="badge">UNLOCKED · ${title}</div>
  </div>
</div>
<script>
var DATA=${levelsJson};
var LEVELS=DATA.levels;
var CHAPTER_ID=${JSON.stringify(chapter.id)};
var START=${start.toString()};
var current=START;

var LOG_BLOCK='[2024-10-26 01:15:23] 192.168.1.1 GET /index.html\\n'
+'[2024-10-26 01:16:45] 88.14.23.101 POST /login\\n'
+'[2024-10-26 01:18:02] 192.168.1.1 GET /style.css\\n'
+'[2024-10-26 02:44:11] 10.0.0.5 GET /api/ping\\n'
+'[2024-10-26 03:00:00] 207.46.13.13 GET /admin.php\\n'
+'[2024-10-26 03:01:02] 192.168.1.1 GET /favicon.ico';

document.getElementById("prologue").textContent=DATA.prologue||"";
document.getElementById("epilogue").textContent=DATA.epilogue||"";

function norm(s){
  return String(s||"").trim().toLowerCase().replace(/\\s+/g,"");
}

function notifyDone(idx){
  try{ window.location.href="ghostpuzzle://level/"+CHAPTER_ID+"/"+idx; }catch(e){}
}

function updateProgress(){
  var el=document.getElementById("progress");
  el.textContent="进度："+Math.min(current,LEVELS.length)+"/"+LEVELS.length;
}

function render(){
  updateProgress();
  var root=document.getElementById("levels");
  root.innerHTML="";
  for(var i=0;i<LEVELS.length;i++){
    (function(idx){
      var lv=LEVELS[idx];
      if(idx>current){ return; }
      var card=document.createElement("div");
      card.className="card"+(idx<current?" done":"");
      if(idx<current){
        card.innerHTML="<div class=\\"lv-title\\">"+lv.title+" · 已通过</div>";
        root.appendChild(card);
        return;
      }
      var html="<div class=\\"lv-title\\">"+lv.title+"</div>";
      if(lv.story){ html+="<div class=\\"story\\">"+lv.story+"</div>"; }
      if(lv.lore){ html+="<div class=\\"lore\\">"+lv.lore+"</div>"; }
      html+="<div class=\\"prompt\\">"+lv.prompt+"</div>";
      if(lv.type==="log"){ html+="<pre class=\\"log\\">"+LOG_BLOCK+"</pre>"; }
      html+="<input id=\\"inp"+idx+"\\" placeholder=\\"输入答案…\\" autocomplete=\\"off\\"/>"
        +"<div><button onclick=\\"submit("+idx+")\\">确认</button>"
        +"<button class=\\"sec\\" onclick=\\"hint("+idx+")\\">线索</button></div>"
        +"<div class=\\"msg\\" id=\\"msg"+idx+"\\"></div>"
        +"<div class=\\"learn\\" id=\\"learn"+idx+"\\">✦ 知识解锁："+(lv.learnFact||"")+"</div>";
      card.innerHTML=html;
      root.appendChild(card);
      setTimeout(function(){
        var inp=document.getElementById("inp"+idx);
        if(inp){ inp.scrollIntoView({behavior:"smooth",block:"center"}); }
      },100);
    })(i);
  }
  if(current>=LEVELS.length){
    document.getElementById("end").className="end show";
    document.getElementById("prologue").style.display="none";
  }
}

function hint(idx){
  var el=document.getElementById("msg"+idx);
  el.className="msg";
  el.textContent="线索："+LEVELS[idx].hint;
}

function submit(idx){
  var inp=document.getElementById("inp"+idx);
  var msg=document.getElementById("msg"+idx);
  var learn=document.getElementById("learn"+idx);
  var val=norm(inp.value);
  var ok=false;
  var ans=LEVELS[idx].answers;
  for(var j=0;j<ans.length;j++){
    if(norm(ans[j])===val){ ok=true; break; }
  }
  if(!ok){
    msg.className="msg err";
    msg.textContent="不对。重读上方百科与故事，或点「线索」。";
    return;
  }
  msg.className="msg ok";
  msg.textContent="正确。记忆层已解锁。";
  if(learn){ learn.className="learn show"; }
  notifyDone(idx);
  current=idx+1;
  setTimeout(render,900);
}

render();
</script>
</body>
</html>`;
  }

  private static escape(s: string): string {
    return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/"/g, '&quot;');
  }

  /** 嵌入 &lt;script&gt; 时防止 JSON 破坏 HTML/JS */
  private static safeJson(value: object): string {
    return JSON.stringify(value)
      .replace(/</g, '\\u003c')
      .replace(/>/g, '\\u003e')
      .replace(/\u2028/g, '\\u2028')
      .replace(/\u2029/g, '\\u2029');
  }
}
