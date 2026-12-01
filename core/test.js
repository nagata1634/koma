// SPDX-FileCopyrightText: 2026 nagata1634
// SPDX-License-Identifier: MIT
const fs=require('fs'),assert=require('assert');const src=fs.readFileSync(__dirname+'/grid.js','utf8');
const {area,grid,rect,cellAt,free,firstFree}=new Function(src+';return{area,grid,rect,cellAt,free,firstFree}')();
// 端数が違っても同じ答え
for(const [a,b] of [[{x:1969,y:27,width:1107.6923,height:1896},{x:1969,y:27,width:1107,height:1896}],[{x:0,y:730,width:1969.23,height:1024},{x:0,y:730,width:1969,height:1024}]])assert.deepEqual(grid(a),grid(b));
assert.equal(grid({x:0,y:0,width:200,height:100}),null);
let n=0;for(let w=240;w<=7700;w+=173)for(let h=130;h<=7700;h+=191){const g=grid({x:13,y:27,width:w,height:h});if(!g)continue;n++;
 const all=rect(g,0,0,g.cols,g.rows);assert.ok(all.x>=13&&all.y>=27&&all.x+all.width<=13+w&&all.y+all.height<=27+h);
 for(const [pw,ph] of [[2,1],[4,2],[2,4],[4,4]]){if(pw>g.cols||ph>g.rows)continue;const c={col:(n*7)%(g.cols-pw+1),row:(n*5)%(g.rows-ph+1)};const r=rect(g,c.col,c.row,pw,ph,12);assert.deepEqual(cellAt(g,r.x,r.y,pw,ph),c);const z=cellAt(g,1e6,-1e6,pw,ph);assert.ok(free(g,[],z.col,z.row,pw,ph))}}
const g=grid({x:0,y:0,width:1920,height:996}),items=[];let s;while((s=firstFree(g,items,2,1)))items.push({...s,w:2,h:1});assert.equal(items.length,Math.floor(g.cols/2)*g.rows);
assert.equal(free(g,items,0,0,2,1),false);console.log('全部合格',n,'画面');
const L=new Function(src+fs.readFileSync(__dirname+'/layout.js','utf8')+';return{readLayout,writeLayout,carry}')();
const sc={'DP-8':{cols:9,rows:15,items:[{id:'12',col:0,row:0,w:8,h:4},{id:'13',col:0,row:4,w:4,h:4},{id:'14',col:7,row:13,w:2,h:1}]}};
assert.deepEqual(L.readLayout(L.writeLayout(sc)),sc);
for(const bad of['','{','null','[]','{"version":2,"screens":{}}','{"version":1}','{"version":1,"screens":[]}',JSON.stringify({version:1,screens:{a:{cols:9,rows:15,items:[{id:'1',col:-1,row:0,w:1,h:1}]}}}),JSON.stringify({version:1,screens:{a:{cols:9,rows:15,items:[{id:'',col:0,row:0,w:1,h:1}]}}}),JSON.stringify({version:1,screens:{a:{cols:1.5,rows:2,items:[]}}})])assert.equal(L.readLayout(bad),null,bad);
for(const [w,h] of [[1920,996],[1280,636],[1107,1896],[3840,2076]]){const q=grid({x:0,y:0,width:w,height:h}),r=L.carry(sc['DP-8'].items,q),ok=[];r.items.forEach(t=>{assert.ok(free(q,ok,t.col,t.row,t.w,t.h));ok.push(t)});assert.equal(r.items.length+r.out.length,3)}
console.log('記録も合格');
