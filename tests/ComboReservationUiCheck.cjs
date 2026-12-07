const fs=require('fs'),vm=require('vm'),assert=require('assert');
let ready,observer,tick,note,failNext=false,open=true,selected=true,submitted=0;
const events={},listeners={},requests=[],beacons=[];
const form={
 action:{value:'update',toString:()=> '[object HTMLInputElement]'},
 getAttribute:name=>name==='action'?'/ctx/quan-ly-combo':null,
 elements:{soLuongTao:{value:'1'},token:{value:'csrf'},action:{value:'add'},ctSoLuong_1:{value:'1'}},
 closest:()=>({classList:{contains:()=>open}}),
 appendChild:el=>form.elements[el.name]=el,prepend:n=>note=n,
 querySelectorAll:()=>selected?[{value:'1'}]:[],
 addEventListener:(name,fn)=>listeners[name]=fn
};
const context={document:{addEventListener:(_,fn)=>ready=fn,querySelectorAll:()=>[form],createElement:()=>({setAttribute(){},scrollIntoView(){}})},
 window:{addEventListener:(name,fn)=>events[name]=fn,dispatchEvent(){}},
 crypto:{randomUUID:()=> '12345678-1234-1234-1234-123456789abc'},
 MutationObserver:class{constructor(fn){observer=fn;}observe(){}},
 HTMLFormElement:{prototype:{submit(){submitted++;}}},
 navigator:{sendBeacon:(url,data)=>{assert.equal(url,'/ctx/quan-ly-combo');beacons.push(new URLSearchParams(data));}},
 localStorage:{setItem(){}},Event:class{},URLSearchParams,Date,Math,Promise,AbortController,setTimeout,clearTimeout,
 setInterval:fn=>tick=fn,validateComboForm:()=>true,
 fetch:async(url,opts)=>{assert.equal(url,'/ctx/quan-ly-combo','Hidden action input must not override request URL');requests.push(new URLSearchParams(opts.body));if(failNext){failNext=false;return {ok:false,status:409,text:async()=> 'Không đủ tồn khả dụng.'};}return {ok:true};}
};
vm.runInNewContext(fs.readFileSync('src/main/webapp/assets/js/giu-cho-combo.js','utf8'),context);
const flush=()=>new Promise(setImmediate);
(async()=>{
 ready();await flush();
 assert.equal(note.hidden,true,'Successful reservation stays silent');
 assert.equal(note.textContent,'');
 assert.equal(requests[0].get('action'),'giuCho');
 assert.equal(requests[0].get('ctMaSP'),'1');
 form.elements.ctSoLuong_1.value='2';
 listeners.input({target:{name:'ctSoLuong_1'}});await flush();
 assert.equal(requests.at(-1).get('ctSoLuong_1'),'2');
 selected=false;listeners.input({target:{name:'ctMaSP'}});await flush();
 assert.equal(requests.at(-1).get('ctMaSP'),null);
 open=false;observer();await flush();assert.equal(requests.at(-1).get('action'),'huyGiuCho');
 events.pagehide();assert.equal(beacons[0].get('action'),'huyGiuCho');
 assert(+beacons[0].get('thuTu')>+requests.at(-1).get('thuTu'));
 form.elements.maCombo={value:'2'};form.elements.version={value:'version-original'};form.elements.action.value='update';
 form.elements.soLuongTao.value='0';form.elements.ctSoLuong_1.value='40';
 open=true;selected=true;observer();await flush();
 assert.equal(requests.at(-1).get('maCombo'),'2');assert.equal(requests.at(-1).get('version'),'version-original');
 assert.equal(requests.at(-1).get('ctSoLuong_1'),'40');
 listeners.invalid({target:{validationMessage:'Thiếu tên'}});tick();await flush();assert.equal(note.textContent,'Thiếu tên');assert.equal(note.className,'alert-error');assert.equal(note.hidden,false);
 failNext=true;
 listeners.submit({preventDefault(){},stopImmediatePropagation(){}});await flush();
 assert.equal(submitted,0);assert.equal(note.className,'alert-error');assert.equal(note.textContent,'Không đủ tồn khả dụng.');
 listeners.submit({preventDefault(){},stopImmediatePropagation(){}});assert.equal(submitted,0);
 await flush();assert.equal(submitted,1);assert.equal(note.hidden,true);assert.equal(note.textContent,'');
 const count=beacons.length;events.pagehide();assert.equal(beacons.length,count,'submit keeps hold until server commits');
 console.log('PASS: masked form.action regression, red server error, retry saves update.');
 console.log('PASS: selection and quantity POST before save, uncheck, cancel, unload revision, await hold before submit.');
})().catch(e=>{console.error(e);process.exitCode=1;});
