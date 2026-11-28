// usage: node compare.js <page.html> <workdir> <t1> <t2> ...
// Renders the page at each time via window.__render(t), pairs it with the source frame, writes <workdir>/compare.png
const {chromium}=require('playwright');const {execFileSync}=require('child_process');const path=require('path');const fs=require('fs');
(async()=>{
  const [page,dir,...ts]=process.argv.slice(2); const times=ts.length?ts.map(Number):[0,1,2,3];
  const probe=execFileSync('ffprobe',['-v','error','-select_streams','v:0','-show_entries','stream=width,height,r_frame_rate','-of','csv=p=0',path.join(dir,'src.mp4')]).toString().trim().split(',');
  const [w,h]=[+probe[0],+probe[1]]; const [a,b]=probe[2].split('/').map(Number); const fps=a/(b||1);
  const br=await chromium.launch(); const p=await br.newPage({viewport:{width:w,height:h}});
  const errs=[]; p.on('pageerror',e=>errs.push(e.message));
  await p.goto('file://'+path.resolve(page)+'?t=0'); await p.waitForTimeout(300);
  const rows=[];
  for(const t of times){
    await p.evaluate(t=>window.__render(t),t);
    const r=path.join(dir,`r_${t}.png`); await p.screenshot({path:r});
    const f=path.join(dir,'frames',String(Math.min(Math.round(t*fps)+1,fs.readdirSync(path.join(dir,'frames')).length)).padStart(3,'0')+'.png');
    const row=path.join(dir,`cmp_${t}.png`);
    execFileSync('ffmpeg',['-v','error','-y','-i',f,'-i',r,'-filter_complex','[0]scale=540:-1[a];[1]scale=540:-1[b];[a][b]hstack',row]); rows.push(row);
  }
  await br.close();
  const args=[]; rows.forEach(r=>args.push('-i',r));
  execFileSync('ffmpeg',['-v','error','-y',...args,'-filter_complex',rows.length>1?`vstack=${rows.length}`:'null',path.join(dir,'compare.png')]);
  console.log('compare:',path.join(dir,'compare.png'),'page errors:',errs);
})();
