const fs=require('fs'),vm=require('vm'),assert=require('assert');
const events={},stockA={textContent:10,getAttribute:()=>1},stockB={textContent:10,getAttribute:()=>2},combo={textContent:0,getAttribute:()=>3};
const badge={textContent:'',getAttribute:k=>k==='data-sp-status'?'1':'Đang kinh doanh',classList:{toggle(){}}};
const stopped={textContent:'',getAttribute:k=>k==='data-sp-status'?'2':'Ngừng kinh doanh',classList:{toggle(){}}};
const comboBadges=[['3','Đang bán'],['4','Ngừng bán']].map(([id,status])=>({
 textContent:'',classes:new Set(),getAttribute:k=>k==='data-combo-status'?id:status,
 classList:{toggle(name,on){if(on)this.owner.classes.add(name);else this.owner.classes.delete(name);}}
}));
comboBadges.forEach(node=>node.classList.owner=node);
let snapshot={sanPham:{1:10,2:10},combo:{3:0}},notified=false;
const oldBox={value:'1',checked:false,defaultChecked:true,dataset:{active:'true'},closest:()=>({id:'editPickerBody'})};
const newBox={...oldBox,defaultChecked:false,dataset:{active:'true'}};
const context={document:{hidden:false,currentScript:{getAttribute:()=>'/quan-ly-combo?action=tonKho'},querySelectorAll:s=>s==='input[name="ctMaSP"]'?[oldBox,newBox]:s==='[data-sp-status]'?[badge,stopped]:s==='[data-sp-stock]'?[stockA,stockB]:s==='[data-combo-stock]'?[combo]:s==='[data-combo-status]'?comboBadges:[],addEventListener(){}},window:{addEventListener:(k,fn)=>events[k]=fn},location:{search:'?msg=add_ok'},localStorage:{setItem:(k)=>{notified=k==='cinemax-stock-change';}},URLSearchParams,setInterval:()=>{},fetch:async()=>({ok:true,headers:{get:()=> 'application/json'},json:async()=>snapshot}),Date,Math};
vm.runInNewContext(fs.readFileSync('src/main/webapp/assets/js/dong-bo-ton-kho.js','utf8'),context);
const flush=()=>new Promise(setImmediate);
function checkCombo(index,text,available){
 assert.equal(comboBadges[index].textContent,text);
 assert.equal(comboBadges[index].classes.has('badge-success'),available);
 assert.equal(comboBadges[index].classes.has('badge-danger'),!available);
}
(async()=>{
 await flush();assert(notified);assert.equal(stockA.textContent,10);
 checkCombo(0,'Hết hàng',false);
 snapshot={sanPham:{1:9,2:9},combo:{3:1,4:0}};
 events.storage({key:'cinemax-stock-change'});await flush();
 assert.equal(stockA.textContent,9);assert.equal(stockB.textContent,9);assert.equal(combo.textContent,1);
 checkCombo(0,'Đang bán',true);checkCombo(1,'Ngừng bán',false);
 snapshot={sanPham:{1:0,2:0},combo:{3:0,4:2}};
 events.storage({key:'cinemax-stock-change'});await flush();
 assert.equal(oldBox.disabled,false);assert.equal(newBox.disabled,true);
 assert.equal(badge.textContent,'Hết hàng');assert.equal(stopped.textContent,'Ngừng kinh doanh');
 checkCombo(0,'Hết hàng',false);checkCombo(1,'Ngừng bán',false);
 snapshot={sanPham:{1:1,2:1},combo:{3:1}};
 events.storage({key:'cinemax-stock-change'});await flush();
 assert.equal(badge.textContent,'Đang kinh doanh');assert.equal(stopped.textContent,'Ngừng kinh doanh');
 checkCombo(0,'Đang bán',true);
 snapshot.trangThai={1:'Ngừng kinh doanh'};
 snapshot.trangThaiCombo={3:'Ngừng bán'};
 events.focus();await flush();
 assert.equal(newBox.disabled,true);assert.equal(badge.textContent,'Ngừng kinh doanh');
 checkCombo(0,'Ngừng bán',false);
 snapshot.combo[3]=0;events.focus();await flush();checkCombo(0,'Ngừng bán',false);
 snapshot.trangThaiCombo[3]='Đang bán';events.focus();await flush();checkCombo(0,'Hết hàng',false);
 console.log('PASS: product and combo stock depletion, replenishment, stopped status, badge colors and cross-tab updates.');
})().catch(e=>{console.error(e);process.exitCode=1;});
