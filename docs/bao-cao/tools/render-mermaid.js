// Dựng các khối Mermaid trong ../*.md thành PNG và meta.json cho build_docx.py
//   node render-mermaid.js [thư mục đích]
const { chromium } = require('playwright-core'); const fs=require('fs'),path=require('path'),crypto=require('crypto');
const DOCS=path.resolve(__dirname,'..');
const OUT=path.resolve(process.argv[2]||path.join(require('os').tmpdir(),'so-do-bao-cao')); fs.mkdirSync(OUT,{recursive:true});
// usable print area in points (width, height) leaving room for heading + caption
const PAGES={A4p:[453,600]};

// DFD: replace long edge labels by the row numbers of the flow table of the chapter
const ranges=n=>{const out=[];for(const x of n){const last=out[out.length-1];if(last&&x===last[1]+1)last[1]=x;else out.push([x,x])}return out.map(([a,z])=>a===z?`${a}`:z===a+1?`${a}, ${z}`:`${a}–${z}`).join(', ')};
function tableRows(text){
  const start=text.indexOf('| STT | Nguồn | Đích | Dòng dữ liệu |'); if(start<0) return null;
  const lines=text.slice(start).split('\n'); const rows=[];
  for(const line of lines.slice(2)){ if(!line.startsWith('|')) break; const [n,s,d,t]=line.split('|').slice(1,5).map(x=>x.trim()); rows.push({n:+n,s:s.split(' ')[0],d:d.split(' ')[0],t}); }
  return rows;
}
function numberFlows(code,rows,where){
  const id=x=>{const m=x.match(/^P(\d)(?:_(\d))?$/); if(x==='P0') return '0'; if(m) return m[1]+'.'+(m[2]||'0'); return ({KH:'E1',NV:'E2',QT:'E3',CTT:'E4'})[x]||x};
  const used=new Set(), missing=[];
  const out=code.replace(/^(\s*)(\w+) -->\|"([^"]*)"\| (\w+)$/gm,(all,sp,a,label,z)=>{
    const nums=label.split('<br/>').map(t=>{const r=rows.find(r=>!used.has(r.n)&&r.s===id(a)&&r.d===id(z)&&r.t===t.trim()); if(!r){missing.push(`${id(a)}->${id(z)} ${t}`);return null} used.add(r.n); return r.n});
    if(nums.includes(null)) return all;
    return `${sp}${a} -->|"${ranges(nums.sort((x,y)=>x-y))}"| ${z}`;});
  console.log(where,'flows numbered',used.size,'unmatched',missing.length,missing.slice(0,5).join(' ; '));
  return out;
}
// ERD: keep only key columns; every attribute is described in the tables of chapter 7
const keysOnly=code=>code.split('\n').filter(l=>!/^\s{4}\S+ \S+/.test(l)||/ (PK|FK|UK)\b/.test(l)).join('\n');
(async()=>{
 const b=await chromium.launch({channel:'msedge',headless:true}); const p=await b.newPage();
 await p.setContent('<html><body style="margin:0;background:#fff;font-family:\'Times New Roman\'"><div id="d" style="display:inline-block;padding:8px"></div></body></html>');
 await p.addScriptTag({path:require.resolve('mermaid/dist/mermaid.min.js',{paths:[__dirname]})});
 let g=0;
 const render=(code,tight,font)=>p.evaluate(async([c,tight,font,n])=>{mermaid.initialize({startOnLoad:false,theme:'neutral',securityLevel:'loose',maxTextSize:200000,fontFamily:'Times New Roman',themeVariables:{fontFamily:'Times New Roman',fontSize:font+'px'},flowchart:Object.assign({useMaxWidth:false},tight?{nodeSpacing:18,rankSpacing:40,wrappingWidth:150,padding:8}:{}),er:{useMaxWidth:false},state:{useMaxWidth:false}});const {svg}=await mermaid.render('g'+n,c);const d=document.getElementById('d');d.innerHTML=svg;const el=d.querySelector('svg');const vb=el.viewBox.baseVal;el.style.maxWidth='none';el.setAttribute('width',vb.width);el.setAttribute('height',vb.height);return {w:Math.ceil(vb.width),h:Math.ceil(vb.height),html:d.innerHTML}},[code,tight,font,g++]);
 const meta={};
 for(const f of fs.readdirSync(DOCS).filter(f=>/^(0\d|1[0-2])-.*\.md$/.test(f)).sort()){
  const md=fs.readFileSync(path.join(DOCS,f),'utf8').replace(/\r\n/g,'\n');
  const codes=[...md.matchAll(/```mermaid\n([\s\S]*?)\n```/g)].map(m=>m[1]);
  for(const [i,orig] of codes.entries()){
   const hash=crypto.createHash('md5').update(orig).digest('hex').slice(0,12);
   const er=/^\s*erDiagram/.test(orig);
   let code=er?keysOnly(orig):orig, numbered=false;
   if(/^0[456]-/.test(f)){
    const block='```mermaid\n'+orig+'\n```';
    // chương 5 chỉ có một bảng ở cuối; chương 4 và 6 có bảng ngay sau mỗi hình
    const rows=tableRows(f.startsWith('05')?md.slice(md.indexOf('## Bảng dòng dữ liệu mức đỉnh')):md.slice(md.indexOf(block)+block.length));
    if(rows){ code=numberFlows(orig,rows,f+' '+i); numbered=code!==orig; }
   }
   const flip=er?code.replace(/erDiagram/,'erDiagram\n  direction LR'):code.replace(/flowchart (LR|TD|TB)/,(x,d)=>'flowchart '+(d==='LR'?'TB':'LR'));
   const cands=[];
   // layouts with the original direction come first so they win ties
   for(const [name,c] of [['orig',code],['flip',flip]]){ if(name==='flip'&&c===code) continue;
    try{const r=await render(c,true,16); const fit={}; for(const [k,[W,H]] of Object.entries(PAGES)) fit[k]=Math.min(W/r.w,H/r.h,0.65); cands.push({name,r,fit})}catch(e){console.log(f,i,name,'ERR',e.message.slice(0,150))} }
   let best=null;
   // chỉ dùng A4; ưu tiên trang dọc, chỉ xoay ngang khi chữ lớn hơn rõ rệt
   const all=cands.flatMap(c=>Object.keys(PAGES).map(k=>({c,k,pt:16*c.fit[k]})));
   const top=list=>list.sort((a,b)=>b.pt-a.pt)[0];
   best=top(all);
   const {w,h,html}=best.c.r; const scale=Math.max(1.5,Math.min(4,6000/Math.max(w,h)));
   const ctx=await b.newContext({viewport:{width:w+40,height:h+40},deviceScaleFactor:scale}); const q=await ctx.newPage();
   await q.setContent('<html><body style="margin:0;background:#fff;font-family:\'Times New Roman\'"><div id="d" style="display:inline-block;padding:8px">'+html+'</div></body></html>');
   await q.locator('#d').screenshot({path:path.join(OUT,hash+'.png')}); await ctx.close();
   const fit=best.c.fit[best.k];
   meta[hash]={page:best.k,wpt:w*fit,hpt:h*fit,pt:+best.pt.toFixed(1),numbered,file:f,index:i};
   console.log(f,i,best.c.name,best.k,'text',best.pt.toFixed(1)+'pt',hash);
  }
 }
 fs.writeFileSync(path.join(OUT,'meta.json'),JSON.stringify(meta)); await b.close();
})();
