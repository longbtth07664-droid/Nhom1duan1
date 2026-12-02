// Mỗi form có mã giữ chỗ riêng, kể cả các tab cùng phiên đăng nhập.
(function () {
    document.addEventListener('DOMContentLoaded', function () {
        document.querySelectorAll('form[enctype="multipart/form-data"]').forEach(function (form) {
            if (!form.elements.soLuongTao) return;
            var endpoint=form.getAttribute('action');
            var modal=form.closest('.modal-backdrop'), pending=Promise.resolve(), submitting=false, revision=0;
            var id=document.createElement('input');
            id.type='hidden';id.name='banNhap';id.value=typeof crypto.randomUUID==='function'?crypto.randomUUID():Array.from(crypto.getRandomValues(new Uint8Array(16)),function(n){return n.toString(16).padStart(2,'0');}).join('').replace(/(.{8})(.{4})(.{4})(.{4})(.{12})/,'$1-$2-$3-$4-$5');form.appendChild(id);
            var note=document.createElement('p');note.setAttribute('role','status');note.setAttribute('data-combo-message','');form.prepend(note);
            function showError(message){note.className='alert-error';note.setAttribute('role','alert');note.textContent=message;note.scrollIntoView({block:'nearest'});}
            function notify() {
                try { localStorage.setItem('cinemax-stock-change',Date.now()+':'+Math.random()); } catch(e) {}
                window.dispatchEvent(new Event('focus'));
            }
            function payload(release) {
                var data=new URLSearchParams();
                data.set('action',release?'huyGiuCho':'giuCho');data.set('token',form.elements.token.value);
                if(form.elements.maCombo)data.set('maCombo',form.elements.maCombo.value);
                if(form.elements.version)data.set('version',form.elements.version.value);
                data.set('thuTu',String(++revision));data.set('banNhap',id.value);data.set('soLuongTao',form.elements.soLuongTao.value);
                if(!release) form.querySelectorAll('input[name="ctMaSP"]:checked').forEach(function(box){
                    data.append('ctMaSP',box.value);
                    data.set('ctSoLuong_'+box.value,form.elements['ctSoLuong_'+box.value].value);
                });
                return data;
            }
            function send(release,background) {
                var data=payload(release);
                pending=pending.catch(function(){}).then(async function(){
                    var controller=new AbortController(),timer=setTimeout(function(){controller.abort();},15000);
                    var r;
                    try { r=await fetch(endpoint,{method:'POST',body:data,cache:'no-store',signal:controller.signal}); }
                    finally { clearTimeout(timer); }
                    if(!r.ok || r.redirected) throw Error(r.status===409?await r.text():'Không giữ được nguyên liệu. Hãy thử lại.');
                    if(background && note.className==='alert-error'){notify();return;}
                    note.className='';note.setAttribute('role','status');
                    note.textContent=release?'':'Đã giữ chỗ nguyên liệu; tồn khả dụng ở tab khác đã cập nhật.';
                    notify();
                }).catch(function(e){showError(e.name==='AbortError'?'Kết nối quá lâu. Vui lòng bấm lưu để thử lại.':e.message);throw e;});
                pending.catch(function(){});return pending;
            }
            form.addEventListener('invalid',function(e){showError(e.target.validationMessage || 'Hãy kiểm tra các ô bắt buộc.');},true);
            form.addEventListener('input',function(e){
                if(e.target.name==='ctMaSP'||e.target.name==='soLuongTao'||e.target.name.startsWith('ctSoLuong_'))send(false);
            });
            // Chờ máy chủ xác nhận lựa chọn cuối rồi mới gửi form lưu combo.
            form.addEventListener('submit',function(e){
                e.preventDefault();e.stopImmediatePropagation();
                if(submitting)return;
                var mode=form.elements.action.value==='add'?'add':'edit';
                if(!validateComboForm(mode))return;
                submitting=true;
                send(false).then(function(){HTMLFormElement.prototype.submit.call(form);})
                    .catch(function(e){submitting=false;showError(e.name==='AbortError'?'Kết nối quá lâu. Vui lòng thử lưu lại.':e.message);});
            },true);
            new MutationObserver(function(){
                if(!submitting)send(!modal.classList.contains('open'));
            }).observe(modal,{attributes:true,attributeFilter:['class']});
            setInterval(function(){if(!submitting&&modal.classList.contains('open'))send(false,true);},30000);
            window.addEventListener('pagehide',function(){
                if(!submitting) navigator.sendBeacon(endpoint,payload(true));
            });
            if(modal.classList.contains('open'))send(false);
        });
    });
})();
