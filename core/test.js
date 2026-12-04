// SPDX-FileCopyrightText: 2026 nagata1634
// SPDX-License-Identifier: MIT
const fs=require('fs'),assert=require('assert');const src=fs.readFileSync(__dirname+'/grid.js','utf8');
const {area,grid,rect,cellAt,free,firstFree,SIZES,nearestSize,knownSizes,sizeName}=new Function(src+';return{area,grid,rect,cellAt,free,firstFree,SIZES,nearestSize,knownSizes,sizeName}')();
// 端数が違っても同じ答え
for(const [a,b] of [[{x:1969,y:27,width:1107.6923,height:1896},{x:1969,y:27,width:1107,height:1896}],[{x:0,y:730,width:1969.23,height:1024},{x:0,y:730,width:1969,height:1024}]])assert.deepEqual(grid(a),grid(b));
assert.equal(grid({x:0,y:0,width:200,height:100}),null);
let n=0;for(let w=240;w<=7700;w+=173)for(let h=130;h<=7700;h+=191){const g=grid({x:13,y:27,width:w,height:h});if(!g)continue;n++;
 assert.ok(g.cols%2===0&&g.rows%2===0&&g.cols>=2&&g.rows>=2,'列・行は偶数 '+w+'x'+h);
 const all=rect(g,0,0,g.cols,g.rows);assert.ok(all.x>=13&&all.y>=27&&all.x+all.width<=13+w&&all.y+all.height<=27+h);
 for(const [pw,ph] of [[2,1],[4,2],[2,4],[4,4]]){if(pw>g.cols||ph>g.rows)continue;const c={col:(n*7)%(g.cols-pw+1),row:(n*5)%(g.rows-ph+1)};const r=rect(g,c.col,c.row,pw,ph,12);assert.deepEqual(cellAt(g,r.x,r.y,pw,ph),c);const z=cellAt(g,1e6,-1e6,pw,ph);assert.ok(free(g,[],z.col,z.row,pw,ph))}}
const g=grid({x:0,y:0,width:1920,height:996}),items=[];let s;while((s=firstFree(g,items,2,1)))items.push({...s,w:2,h:1});assert.equal(items.length,Math.floor(g.cols/2)*g.rows);
assert.equal(free(g,items,0,0,2,1),false);console.log('全部合格',n,'画面');
const L=new Function(src+fs.readFileSync(__dirname+'/layout.js','utf8')+';return{readLayout,writeLayout,carry,share}')();
const sc={'DP-8':{cols:9,rows:15,items:[{id:'12',col:0,row:0,w:8,h:4},{id:'13',col:0,row:4,w:4,h:4},{id:'14',col:7,row:13,w:2,h:1}]}};
assert.deepEqual(L.readLayout(L.writeLayout(sc)),sc);
for(const bad of['','{','null','[]','{"version":2,"screens":{}}','{"version":1}','{"version":1,"screens":[]}',JSON.stringify({version:1,screens:{a:{cols:9,rows:15,items:[{id:'1',col:-1,row:0,w:1,h:1}]}}}),JSON.stringify({version:1,screens:{a:{cols:9,rows:15,items:[{id:'',col:0,row:0,w:1,h:1}]}}}),JSON.stringify({version:1,screens:{a:{cols:1.5,rows:2,items:[]}}})])assert.equal(L.readLayout(bad),null,bad);
for(const [w,h] of [[1920,996],[1280,636],[1107,1896],[3840,2076]]){const q=grid({x:0,y:0,width:w,height:h}),r=L.carry(sc['DP-8'].items,q),ok=[];r.items.forEach(t=>{assert.ok(free(q,ok,t.col,t.row,t.w,t.h));ok.push(t)});assert.equal(r.items.length+r.out.length,3)}
console.log('記録も合格');

// 大きさの 7 種
assert.deepStrictEqual(nearestSize(3, 2, 9, 15), { name: "small", w: 2, h: 2 }); // 同じ近さなら小さい方
assert.deepStrictEqual(nearestSize(4, 3, 9, 15).name, "medium");
assert.deepStrictEqual(nearestSize(5, 5, 9, 15).name, "large");
assert.deepStrictEqual(nearestSize(7, 2, 9, 15).name, "wide");
assert.deepStrictEqual(nearestSize(1, 5, 9, 15).name, "tall");
assert.deepStrictEqual(nearestSize(1, 1, 9, 15).name, "tiny");
assert.deepStrictEqual(nearestSize(7, 5, 9, 15).name, "huge");
assert.deepStrictEqual(nearestSize(6, 2, 5, 8).name, "medium"); // 横長が入らない画面
assert.deepStrictEqual(nearestSize(1, 1, 9, 15, ["2x2", "4x2"]).name, "small"); // 駒が使えない大きさは選ばない
assert.deepStrictEqual(nearestSize(9, 9, 9, 15, ["2x2", "4x2"]).name, "medium");
assert.deepStrictEqual(nearestSize(1, 1, 9, 15, ["6x4"]).name, "huge");
assert.deepStrictEqual(nearestSize(2, 2, 5, 3, ["6x4"]).name, "small"); // 入るものが無ければ全部から
assert.deepStrictEqual(knownSizes(["2x1", "4x2", "6x4"]), ["4x2", "6x4"]);
for (const s of SIZES) for (const [c, g] of [[112, 0], [112, 48], [128, 16], [152, 0], [152, 48]]) assert.strictEqual(sizeName(s.w * c - g, s.h * c - g), s.name, `${s.name} ${c} ${g}`);
console.log("大きさの試験 合格")

// 行の数だけ違う形にも写す。入らない形・列の違う形には写さない
{const it=[{id:'a',col:0,row:10,w:4,h:4}],sc={'9x15':{cols:9,rows:15,items:[]},'9x13':{cols:9,rows:13,items:[]},'8x16':{cols:8,rows:16,items:[]}};
 const r=L.share(sc,'9x16',9,16,it);assert.deepEqual(r['9x15'].items,it);assert.deepEqual(r['9x13'].items,[]);assert.deepEqual(r['8x16'].items,[]);assert.deepEqual(r['9x16'].items,it);assert.deepEqual(sc['9x15'].items,[]);console.log('share ok')}

// 決めた数に従う。大きさのずれは 3 まで同じ画面。合わなければ自動
{const G=new Function(fs.readFileSync(__dirname+'/grid.js','utf8')+';return{grid,fixedOf}')();
 const f=G.fixedOf('1969x1108=16x8, 1108x1969=9x16',1107,1969);assert.deepEqual(f,{cols:9,rows:16});
 assert.equal(G.fixedOf('1108x1969=9x16',1440,2560),null);assert.equal(G.fixedOf('壊れた',1,1),null);assert.equal(G.fixedOf('',1,1),null);
 for(const h of [1896,1910,1930]){const g=G.grid({x:0,y:0,width:1107,height:h},f);assert.equal(g.cols,8);assert.equal(g.rows,16);assert.ok(g.cell*16<=h&&g.cell*8<=1107)}  // 9 は偶数の 8 に切り下げる
 {const g=G.grid({x:0,y:0,width:1108,height:1829},G.fixedOf('1108x1969=10x16',1108,1969));assert.deepEqual([g.cols,g.rows,g.cell],[10,16,110])}
 for(const [w,h] of [[1280,580],[1920,940],[2560,1300],[3840,2020],[7680,4180]]){const g=G.grid({x:0,y:0,width:w,height:h});assert.ok(g.cols%2===0&&g.rows%2===0)}
 assert.equal(G.grid({x:0,y:0,width:300,height:300},{cols:50,rows:50}).cell>=112,true);console.log('決めた数 ok')}
