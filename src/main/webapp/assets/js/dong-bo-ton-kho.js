(function(){
 var url=document.currentScript.getAttribute('data-stock-url'),busy=false;
 function refresh(){
  if(busy||document.hidden)return;busy=true;
  fetch(url,{cache:'no-store'}).then(function(r){if(!r.ok||!(r.headers.get('Content-Type')||'').includes('application/json'))throw Error('stock');return r.json();})
  .then(function(data){
   [['sanPham','data-sp-stock'],['combo','data-combo-stock']].forEach(function(pair){
    document.querySelectorAll('['+pair[1]+']').forEach(function(node){var n=data[pair[0]][node.getAttribute(pair[1])];if(Number.isInteger(n))node.textContent=n;});
   });
   document.querySelectorAll('[data-sp-status]').forEach(function(node){
    var n=data.sanPham[node.getAttribute('data-sp-status')];
    if(!Number.isInteger(n))return;
    var status=data.trangThai?.[node.getAttribute('data-sp-status')] ?? node.getAttribute('data-business-status'),active=status==='Đang kinh doanh';
    node.textContent=active && n<=0?'Hết hàng':status;
    node.classList.toggle('badge-success',active && n>0);
    node.classList.toggle('badge-danger',!active || n<=0);
   });
   document.querySelectorAll('[data-combo-status]').forEach(function(node){
    var id=node.getAttribute('data-combo-status'),n=data.combo[id];
    if(!Number.isInteger(n))return;
    var status=data.trangThaiCombo?.[id] ?? node.getAttribute('data-business-status'),active=status==='Đang bán';
    node.textContent=active && n<=0?'Hết hàng':status;
    node.classList.toggle('badge-success',active && n>0);
    node.classList.toggle('badge-danger',!active || n<=0);
   });
   document.querySelectorAll('input[name="ctMaSP"]').forEach(function(box){
    var n=data.sanPham[box.value];if(!Number.isInteger(n))return;
    var draft=box.form && box.form.elements.banNhap;
    var own=draft && data.giuCho && data.giuCho[draft.value];
    var usable=n+(own && own[box.value] || 0);
    if(data.trangThai && box.value in data.trangThai)box.dataset.active=String(data.trangThai[box.value]==='Đang kinh doanh');
    box.dataset.stock=usable;
    if(!box.checked)box.disabled=!box.defaultChecked && (usable<=0 || box.dataset.active!=='true');
    if(box.closest('tbody').id==='addPickerBody')box.closest('tr').querySelector('input[type="number"]').max=usable;
   });
  }).catch(function(){}).finally(function(){busy=false;});
 }
 window.addEventListener('storage',function(e){if(e.key==='cinemax-stock-change')refresh();});
 window.addEventListener('focus',refresh);document.addEventListener('visibilitychange',refresh);
 var msg=new URLSearchParams(location.search).get('msg');
 if(msg==='add_ok'||msg==='update_ok'){try{localStorage.setItem('cinemax-stock-change',Date.now()+':'+Math.random());}catch(e){}}
 setInterval(refresh,5000);refresh();
})();
