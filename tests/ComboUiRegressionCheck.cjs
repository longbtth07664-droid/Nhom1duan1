// Compare observable behavior before/after refactoring using the same DOM fixtures.
const fs = require('fs');
const vm = require('vm');
const cp = require('child_process');
const assert = require('assert');
const path = 'src/main/webapp/quanLyCombo.jsp';
const previous = cp.execFileSync('git', ['show', 'a7c658b:' + path], {encoding:'utf8'});
const current = '<script>' + fs.readFileSync('src/main/webapp/assets/js/quan-ly-combo.js', 'utf8') + '</script>';
function run(source, rate) {
    const nodes = {
        addEmpty: {},
        addTongGiaLe: {},
        addGiaCombo: {dataset:{original:'123000'}},
        addGiamGia: {value:String(rate)}
    };
    const rows = [{textContent:'Bắp rang'}, {textContent:'Nước suối'}];
    const selected = [
        {dataset:{gia:'45000'}, closest:()=>({querySelector:()=>({value:'2'})})},
        {dataset:{gia:'15000'}, closest:()=>({querySelector:()=>({value:'1'})})}
    ];
    nodes.addPickerBody = {querySelectorAll:()=>selected};
    const context = {document:{addEventListener(){}, getElementById:id=>nodes[id], querySelectorAll:()=>rows}};
    vm.createContext(context);
    for (const match of source.matchAll(/<script>([\s\S]*?)<\/script>/g)) vm.runInContext(match[1],context);
    context.locSanPham('add',' BAP ');
    context.tinhTongGiaLe('add');
    return JSON.stringify({rows,empty:nodes.addEmpty,total:nodes.addTongGiaLe,price:nodes.addGiaCombo});
}
for (const rate of [-1,0,10,20,50]) assert.strictEqual(run(current,rate),run(previous,rate));
console.log('PASS: combo Vietnamese filtering, selected products, discount 0/10/20/50 and preserve-price behavior match baseline a7c658b.');

async function checkDetail() {
    const rows = [];
    const message = {};
    const tbody = {innerHTML:'', appendChild: row => rows.push(row), querySelector: () => message};
    const nodes = {detailComboBody:tbody, dtHinhAnh:{removeAttribute() {}}};
    let redirected = false;
    const context = {
        URL, console: {error() {}},
        window: {location:{href:'https://example.test/cinema/quan-ly-combo?action=search&page=2#list'}},
        document: {
            addEventListener() {},
            getElementById: id => nodes[id] || {},
            createElement: () => ({cells:[], appendChild(cell) { this.cells.push(cell); }})
        },
        openModal: id => assert.strictEqual(id, 'detailComboModal'),
        fetch: async (url, options) => {
            assert.strictEqual(url.href, 'https://example.test/cinema/quan-ly-combo?action=chiTiet&id=12');
            assert.strictEqual(options.cache, 'no-store');
            if (redirected) return {redirected:true, url:'https://example.test/cinema/login'};
            return {ok:true, headers:{get:() => 'application/json;charset=UTF-8'}, json:async () => [
                {maSP:'7', tenSP:'Bắp rang', donViTinh:'Hộp', soLuong:2, giaBan:45000}
            ]};
        }
    };
    vm.runInNewContext(fs.readFileSync('src/main/webapp/assets/js/quan-ly-combo.js', 'utf8'), context);
    const button = {getAttribute: name => name === 'data-ma' ? '12' : ''};
    context.xemChiTietCombo(button);
    await new Promise(setImmediate);
    assert.strictEqual(rows[0].cells[1].textContent, 'Bắp rang');
    redirected = true;
    context.xemChiTietCombo(button);
    await new Promise(setImmediate);
    assert.match(message.textContent, /Phiên đăng nhập đã hết hạn/);
    console.log('PASS: combo details under a Tomcat context without data-detail-url, plus login expiry.');
}

checkDetail().catch(error => { console.error(error); process.exitCode = 1; });
