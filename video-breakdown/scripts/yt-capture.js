// yt-capture.js - capture frames from YouTube in the built-in browser pane, no downloads, no yt-dlp.
// Paste the whole file with javascript_tool on a youtube.com/watch page (after every navigate: full load).
// const info = await __y.init();   // waits out/skips ads, forces hd1080 (4K seeks are too slow), returns title/desc/date/views/size
// __y.scan(step); await __y.wait(); // frame-difference + brightness per step: "t:diff:luma" (peaks = hits, cuts; luma jumps = flashes)
// await __y.grid([t...], cols, rows, [fx,fy,fw,fh]) // sheet on a full-viewport canvas (viewport 800x600), crop in fractions
// then `computer zoom` region [0,0,800,600] at scale 1 and convert the saved PNG to JPG (ffmpeg -q:v 2) into the vault.
// See SKILL.md "YouTube videos without downloading".
window.__y = (function(){
 const st={};
 function vid(){ return document.querySelector('video.html5-main-video')||document.querySelector('video'); }
 function ensure(){ let c=document.getElementById('__capc'); if(!c){ c=document.createElement('canvas'); c.id='__capc'; document.body.appendChild(c);} c.style.cssText='position:fixed;left:0;top:0;z-index:2147483647;background:#000;display:block;'; c.width=innerWidth; c.height=innerHeight; return c; }
 async function seek(t){ const v=vid(); v.pause(); v.muted=true; t=Math.max(0,Math.min(t,v.duration-0.05)); if(Math.abs(v.currentTime-t)>0.0005){ await new Promise(r=>{const to=setTimeout(r,5000); v.addEventListener('seeked',()=>{clearTimeout(to);r();},{once:true}); v.currentTime=t;}); } let n=0; while(v.readyState<2&&n<100){await new Promise(r=>setTimeout(r,50)); n++;} return v.currentTime; }
 function clear(c){ const g=c.getContext('2d'); g.fillStyle='#000'; g.fillRect(0,0,c.width,c.height); return g; }
 async function grid(times,cols,rows,r){ const v=vid(); const c=ensure(); const g=clear(c); cols=cols||4; rows=rows||Math.ceil(times.length/cols); r=r||[0,0,1,1]; const cw=c.width/cols, ch=c.height/rows; const sx=r[0]*v.videoWidth, sy=r[1]*v.videoHeight, sw=r[2]*v.videoWidth, sh=r[3]*v.videoHeight; const s=Math.min(cw/sw,ch/sh);
  for(let i=0;i<times.length;i++){ await seek(times[i]); const x=(i%cols)*cw,y=Math.floor(i/cols)*ch,w=sw*s,h=sh*s; g.drawImage(v,sx,sy,sw,sh,x+(cw-w)/2,y+(ch-h)/2,w,h); g.font='bold 12px Arial'; g.fillStyle='rgba(0,0,0,.75)'; g.fillRect(x+1,y+1,44,15); g.fillStyle='#ff0'; g.fillText(times[i].toFixed(2),x+3,y+13);} return {cols,rows,s:+s.toFixed(3)}; }
 function hide(){ const c=document.getElementById('__capc'); if(c) c.style.display='none'; }
 function scan(step,t0,t1){ const v=vid(); const W=80,H=45; const oc=document.createElement('canvas'); oc.width=W; oc.height=H; const og=oc.getContext('2d',{willReadFrequently:true}); t1=t1??(v.duration-0.1); t0=t0||0; st.scan={d:[],done:false,step,t0};
  (async()=>{ let prev=null; for(let t=t0;t<=t1;t+=step){ await seek(t); og.drawImage(v,0,0,W,H); const px=og.getImageData(0,0,W,H).data; let s=0,b=0; for(let i=0;i<px.length;i+=4){ b+=px[i]+px[i+1]+px[i+2]; if(prev) s+=Math.abs(px[i]-prev[i])+Math.abs(px[i+1]-prev[i+1])+Math.abs(px[i+2]-prev[i+2]); } st.scan.d.push([+t.toFixed(1),+(s/(W*H*3)).toFixed(0),+(b/(W*H*3)).toFixed(0)]); prev=px; } st.scan.done=true; })(); return 'started'; }
 async function wait(){ let n=0; while(!st.scan.done&&n<43){ await new Promise(r=>setTimeout(r,1000)); n++; } return {done:st.scan.done, d:st.scan.d.map(a=>a.join(':')).join(' ')}; }
 async function init(){ const p=document.querySelector('#movie_player'); let n=0; while(document.querySelector('.ad-showing')&&n<40){ document.querySelector('.ytp-skip-ad-button,.ytp-ad-skip-button-modern')?.click(); await new Promise(r=>setTimeout(r,1000)); n++; } const lv=p.getAvailableQualityLevels(); const q=lv.includes('hd1080')?'hd1080':lv[0]; p.setPlaybackQualityRange(q,q); p.playVideo(); await new Promise(r=>setTimeout(r,4000)); p.pauseVideo(); const v=vid(); const d=p.getPlayerResponse().videoDetails; return {dur:+v.duration.toFixed(2), w:v.videoWidth,h:v.videoHeight, title:d.title, views:d.viewCount, desc:d.shortDescription, date:document.querySelector('meta[itemprop=datePublished]')?.content, ad:!!document.querySelector('.ad-showing')}; }
 return {st,vid,seek,grid,hide,scan,wait,ensure,init};
})();
