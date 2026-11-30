// Dựng các khối Mermaid trong ../*.md thành PNG và meta.json cho build_docx.py
//   node render-mermaid.js [thư mục đích]
const { chromium } = require('playwright-core'); const fs=require('fs'),path=require('path'),crypto=require('crypto');
const DOCS=path.resolve(__dirname,'..');
const OUT=path.resolve(process.argv[2]||path.join(require('os').tmpdir(),'so-do-bao-cao')); fs.mkdirSync(OUT,{recursive:true});
// usable print area in points (width, height) leaving room for heading + caption
const PAGES={A4p:[453,650],A4l:[700,400],A3l:[1060,660],A3p:[730,1000]};

// Top-level DFD: replace edge labels by the row numbers of the flow table below it
function numberFlows(code, md){
  const rows=[...md.split('## Bảng dòng dữ liệu mức đỉnh')[1].matchAll(/^\| (\d+) \| ([^|]+) \| ([^|]+) \| ([^|]+) \|$/gm)].map(m=>({n:+m[1],s:m[2].trim().split(' ')[0],d:m[3].trim().split(' ')[0],t:m[4].trim()}));
  const id=x=>({KH:'E1',NV:'E2',QT:'E3',CTT:'E4'})[x]||(/^P(\d)$/.test(x)?x[1]+'.0':x);
  const used=new Set(), missing=[];
  const out=code.replace(/^(\s*)(\w+) -->\|"([^"]*)"\| (\w+)$/gm,(all,sp,a,label,z)=>{
    const nums=label.split('<br/>').map(t=>{const r=rows.find(r=>!used.has(r.n)&&r.s===id(a)&&r.d===id(z)&&r.t===t.trim()); if(!r){missing.push(`${id(a)}->${id(z)} ${t}`);return '?'} used.add(r.n); return r.n});
    nums.sort((x,y)=>x-y); return `${sp}${a} -->|"${nums.join(', ')}"| ${z}`;});
  console.log('flow table rows',rows.length,'matched',used.size,'unmatched diagram labels',missing.length, missing.slice(0,10).join(' ; '),'rows not drawn',rows.filter(r=>!used.has(r.n)).map(r=>r.n).join(','));
  return out;
}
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
   const numbered=f.startsWith('05')&&i===0;
   const code=numbered?numberFlows(orig,md):orig;
   const er=/^\s*erDiagram/.test(code);
   const flip=er?code.replace(/erDiagram/,'erDiagram\n  direction LR'):code.replace(/flowchart (LR|TD|TB)/,(x,d)=>'flowchart '+(d==='LR'?'TB':'LR'));
   const cands=[];
   // layouts with the original direction come first so they win ties
   for(const [name,c] of [['orig',code],['flip',flip]]){ if(name==='flip'&&(c===code||numbered)) continue;
    try{const r=await render(c,true,16); const fit={}; for(const [k,[W,H]] of Object.entries(PAGES)) fit[k]=Math.min(W/r.w,H/r.h,0.72); cands.push({name,r,fit})}catch(e){console.log(f,i,name,'ERR',e.message.slice(0,150))} }
   let best=null;
   for(const cls of [['A4p'],['A4l'],['A3l','A3p']]){ const ok=cands.flatMap(c=>cls.map(k=>({c,k,pt:16*c.fit[k]}))).filter(x=>x.pt>=7).sort((a,b)=>b.pt-a.pt); if(ok.length){best=ok[0];break} }
   if(!best) best=cands.flatMap(c=>['A3l','A3p'].map(k=>({c,k,pt:16*c.fit[k]}))).sort((a,b)=>b.pt-a.pt)[0];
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
