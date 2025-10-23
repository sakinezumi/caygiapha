<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<!doctype html>
<html lang="vi">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Phả đồ — GiaPhả</title>
  <link rel="stylesheet" href="css/style.css">
</head>
<body>
  <header class="navbar small">
    <a class="brand" href="index.jsp">GiaPhả<span class="brand-dot">.</span></a>
    <nav class="breadcrumb">
      <a href="index.jsp">Trang chủ</a> / <span>Phả đồ</span>
    </nav>
    <div class="nav-actions">
      <a class="btn ghost" href="index.jsp">Quay về</a>
    </div>
  </header>

  <main class="container">
    <section class="panel">
      <div class="panel-head">
        <h2>Phả đồ</h2>
        <div class="actions">
          <button class="btn ghost" id="btnToggleAddRoot">Thêm đời đầu</button>
          <button class="btn" id="btnShare">Chia sẻ</button>
        </div>
      </div>

      <div class="layout-row">
        <!-- Sidebar: Controls -->
        <aside class="side">
          <div class="card small">
            <input id="searchInput" placeholder="Tìm tên / năm..." class="search-input">
            <button class="btn" id="btnSearch" style="width:100%;margin-top:8px">Tìm</button>
          </div>

          <div class="card small">
            <h4>Thêm thành viên</h4>
            <button class="btn" id="btnAddChild" style="width:100%">Thêm con cho thành viên đang chọn</button>
            <button class="btn ghost" id="btnAddSpouse" style="width:100%;margin-top:8px">Thêm vợ/chồng</button>
            <button class="btn ghost" id="btnDelete" style="width:100%;margin-top:8px">Xóa thành viên</button>
          </div>

          <div class="card small">
            <h4>Hiển thị</h4>
            <label><input type="checkbox" id="chkShowSpouse" checked> Hiện đường hôn phối</label><br>
            <label><input type="checkbox" id="chkShowIds"> Hiện ID (debug)</label>
          </div>
        </aside>

        <!-- Main tree area -->
        <section class="main-area">
          <div id="treeToolbar" class="tree-toolbar">
            <button class="btn ghost" id="btnZoomIn">+</button>
            <button class="btn ghost" id="btnZoomOut">-</button>
            <button class="btn ghost" id="btnFit">Fit</button>
          </div>

          <div id="familyTree" class="family-tree" aria-label="Cây gia phả"></div>

          <div class="details-card card" id="memberDetails">
            <h4>Chi tiết thành viên</h4>
            <div id="detailsContent"><em>Chọn một thành viên để xem chi tiết...</em></div>
            <div style="margin-top:10px">
              <button class="btn ghost" id="btnEditMember">Chỉnh sửa</button>
            </div>
          </div>
        </section>
      </div>
    </section>
  </main>

  <!-- Add / Edit modal -->
  <div id="modal" class="modal hidden" role="dialog" aria-modal="true">
    <div class="modal-card">
      <h3 id="modalTitle">Thêm thành viên</h3>
      <form id="frmMember">
        <input type="hidden" id="memberId">
        <div class="form-row"><label>Họ và tên</label><input id="name" required></div>
        <div class="form-row"><label>Năm sinh</label><input id="year" type="number" min="1800" max="2100"></div>
        <div class="form-row"><label>Giới tính</label>
          <select id="gender"><option value="male">Nam</option><option value="female">Nữ</option><option value="other">Khác</option></select>
        </div>
        <div class="form-row"><label>Quan hệ (ghi chú)</label><input id="relation"></div>
        <div style="display:flex;gap:8px;margin-top:10px;">
          <button class="btn" type="submit">Lưu</button>
          <button class="btn ghost" id="btnCancel" type="button">Hủy</button>
        </div>
      </form>
    </div>
  </div>

  <!-- Share modal -->
  <div id="modalShare" class="modal hidden">
    <div class="modal-card">
      <h3>Chia sẻ phả đồ</h3>
      <p class="muted">Bạn có thể sao chép JSON hoặc tạo link share (cấu hình demo — lưu vào localStorage).</p>
      <textarea id="shareJson" rows="8" style="width:100%;border-radius:8px;padding:8px"></textarea>
      <div style="display:flex;gap:8px;margin-top:8px;justify-content:flex-end">
        <button class="btn" id="btnCopyShare">Sao chép</button>
        <button class="btn ghost" id="btnCloseShare">Đóng</button>
      </div>
    </div>
  </div>

  <footer class="footer small">
    <div>© 2025 — GiaPhả</div>
  </footer>

  <script>
    function uid(){ return 'id-' + Math.random().toString(36).slice(2,10); }
    function nowStr(){ return new Date().toLocaleString(); }
    function saveFamily(data){
      localStorage.setItem('gp_family', JSON.stringify(data));
      localStorage.setItem('gp_last_update', nowStr());
      pushActivity('Lưu gia phả (local) — thành viên: ' + data.members.length);
      renderTree();
    }
    function loadFamily(){
      const s = localStorage.getItem('gp_family');
      if(!s) return { members: [] };
      try { return JSON.parse(s); } catch(e){ return { members: [] }; }
    }
    function pushActivity(text){
      const logs = JSON.parse(localStorage.getItem('gp_activity') || '[]');
      logs.unshift({ time: nowStr(), text });
      if(logs.length > 200) logs.pop();
      localStorage.setItem('gp_activity', JSON.stringify(logs));
    }

    (function initDemo(){
      const f = loadFamily();
      if(!f.members || f.members.length === 0){
        const a = { id: uid(), name: 'Ông A (Tổ tiên)', year: 1880, gender:'male', parentId:null, spouseId: null, notes:''};
        const b1 = { id: uid(), name: 'B1', year: 1905, gender:'male', parentId: a.id, spouseId: null, notes:'' };
        const b2 = { id: uid(), name: 'B2', year: 1908, gender:'female', parentId: a.id, spouseId: null, notes:'' };
        const c1 = { id: uid(), name: 'C1', year: 1935, gender:'male', parentId: b1.id, spouseId: null, notes:'' };
        const pt = { id: uid(), name: 'Phước Thành', year: 1998, gender:'male', parentId: c1.id, spouseId: null, notes:'Demo member' };
        f.members = [a,b1,b2,c1,pt];
        saveFamily(f);
        pushActivity('Khởi tạo demo phả đồ');
      }
    })();

    function renderTree(){
      const f = loadFamily();
      const container = document.getElementById('familyTree');
      container.innerHTML = '';

      const members = f.members.slice();
      const idMap = Object.fromEntries(members.map(m=>[m.id,m]));
      function depthOf(m){
        let d = 0, cur = m;
        while(cur && cur.parentId){ d++; cur = idMap[cur.parentId]; if(!cur) break; }
        return d;
      }
      const byDepth = {};
      members.forEach(m=>{
        const d = depthOf(m);
        byDepth[d] = byDepth[d] || [];
        byDepth[d].push(m);
      });

      const depths = Object.keys(byDepth).map(Number).sort((a,b)=>a-b);
      depths.forEach(d=>{
        const row = document.createElement('div');
        row.className = 'tree-row';
        byDepth[d].forEach(m=>{
          const node = document.createElement('div');
          node.className = 'node';
          node.dataset.id = m.id;
          let html = `<div class="node-title">${m.name}</div>`;
          html += `<div class="meta">${m.year || ''}${document.getElementById('chkShowIds') && document.getElementById('chkShowIds').checked ? ' — ' + m.id : ''}</div>`;
          if(m.spouseId && document.getElementById('chkShowSpouse').checked){
            const sp = idMap[m.spouseId];
            if(sp) html += `<div class="spouse">❤ ${sp.name}</div>`;
          }
          node.innerHTML = html;
          node.addEventListener('click', function(e){
            e.stopPropagation();
            selectMember(m.id);
          });
          row.appendChild(node);
        });
        container.appendChild(row);
      });

    }

    function findMember(id){ return loadFamily().members.find(m=>m.id===id); }

    let selectedId = null;
    function selectMember(id){
      selectedId = id;
      document.querySelectorAll('.node').forEach(n=>n.classList.remove('active'));
      const el = document.querySelector('.node[data-id="'+id+'"]');
      if(el) el.classList.add('active');
      renderDetails(id);
    }

    function renderDetails(id){
      const m = findMember(id);
      const container = document.getElementById('detailsContent');
      if(!m){ container.innerHTML = '<em>Chọn một thành viên để xem chi tiết...</em>'; return; }
      const spouseName = m.spouseId ? (findMember(m.spouseId)?.name || '—') : '—';
      container.innerHTML = `
        <div><strong>${m.name}</strong></div>
        <div class="muted">Năm sinh: ${m.year || '—'}</div>
        <div class="muted">Giới tính: ${m.gender}</div>
        <div class="muted">Quan hệ: ${m.relation || '—'}</div>
        <div class="muted">Vợ/Chồng: ${spouseName}</div>
        <div class="muted">ID: ${m.id}</div>
      `;
    }

    document.getElementById('btnToggleAddRoot').addEventListener('click', ()=>{
      openModal('Thêm đời đầu', {isRoot:true});
    });

    document.getElementById('btnAddChild').addEventListener('click', ()=>{
      if(!selectedId){ alert('Vui lòng chọn 1 thành viên làm cha/mẹ trước khi thêm con.'); return; }
      openModal('Thêm con', {parentId: selectedId});
    });

    document.getElementById('btnAddSpouse').addEventListener('click', ()=>{
      if(!selectedId){ alert('Vui lòng chọn 1 thành viên để thêm vợ/chồng.'); return; }
      openModal('Thêm vợ/chồng', {asSpouseOf: selectedId});
    });

    document.getElementById('btnDelete').addEventListener('click', ()=>{
      if(!selectedId){ alert('Chưa chọn thành viên để xóa.'); return; }
      if(!confirm('Xóa thành viên sẽ xóa toàn bộ con cháu của họ (demo). Bạn có chắc?')) return;
      deleteMember(selectedId);
    });

    document.getElementById('btnEditMember').addEventListener('click', ()=>{
      if(!selectedId){ alert('Chưa chọn thành viên.'); return; }
      openModal('Chỉnh sửa thành viên', {editId: selectedId});
    });

    const modal = document.getElementById('modal');
    function openModal(title, opts){
      document.getElementById('modalTitle').textContent = title;
      modal.classList.remove('hidden');
      document.getElementById('memberId').value = '';
      document.getElementById('name').value = '';
      document.getElementById('year').value = '';
      document.getElementById('gender').value = 'male';
      document.getElementById('relation').value = '';

      modal.dataset.opts = JSON.stringify(opts || {});
      if(opts && opts.editId){
        const m = findMember(opts.editId);
        if(m){
          document.getElementById('memberId').value = m.id;
          document.getElementById('name').value = m.name || '';
          document.getElementById('year').value = m.year || '';
          document.getElementById('gender').value = m.gender || 'male';
          document.getElementById('relation').value = m.relation || '';
        }
      }
    }
    document.getElementById('btnCancel').addEventListener('click', ()=> modal.classList.add('hidden'));
    document.getElementById('frmMember').addEventListener('submit', function(e){
      e.preventDefault();
      const opts = JSON.parse(modal.dataset.opts || '{}');
      const id = document.getElementById('memberId').value;
      const name = document.getElementById('name').value.trim();
      const year = parseInt(document.getElementById('year').value) || null;
      const gender = document.getElementById('gender').value;
      const relation = document.getElementById('relation').value;

      const f = loadFamily();
      if(id){
        const m = f.members.find(x=>x.id===id);
        if(m){ m.name = name; m.year = year; m.gender = gender; m.relation = relation; pushActivity('Chỉnh sửa thành viên: ' + name); saveFamily(f); }
      } else {
        const newM = { id: uid(), name, year, gender, parentId: null, spouseId: null, relation };
        if(opts.isRoot){
          f.members.push(newM);
          pushActivity('Thêm đời đầu: ' + name);
        } else if(opts.parentId){
          newM.parentId = opts.parentId;
          f.members.push(newM);
          pushActivity('Thêm con cho ' + findMember(opts.parentId).name + ': ' + name);
        } else if(opts.asSpouseOf){
          newM.parentId = findMember(opts.asSpouseOf).parentId || null;
          newM.spouseId = opts.asSpouseOf;
          f.members.push(newM);
          const m0 = f.members.find(x=>x.id===opts.asSpouseOf);
          if(m0) m0.spouseId = newM.id;
          pushActivity('Thêm vợ/chồng cho ' + (m0?m0.name:'?') + ': ' + name);
        } else {
          f.members.push(newM);
          pushActivity('Thêm thành viên: ' + name);
        }
        saveFamily(f);
      }
      modal.classList.add('hidden');
      saveFamily(f);
    });

    function deleteMember(id){
      const f = loadFamily();
      const toDelete = new Set();
      function collect(curr){
        toDelete.add(curr.id);
        f.members.filter(m=>m.parentId===curr.id).forEach(collect);
      }
      const root = f.members.find(m=>m.id===id);
      if(!root) return;
      collect(root);
      f.members.forEach(m=>{ if(m.spouseId && toDelete.has(m.spouseId)) m.spouseId = null; });
      f.members = f.members.filter(m=>!toDelete.has(m.id));
      saveFamily(f);
      pushActivity('Xóa thành viên: ' + root.name + ' và ' + (toDelete.size-1) + ' con cháu');
      selectedId = null;
      renderDetails(null);
    }

    document.getElementById('btnSearch').addEventListener('click', ()=>{
      const q = document.getElementById('searchInput').value.trim().toLowerCase();
      if(!q) return renderTree();
      const f = loadFamily();
      const found = f.members.filter(m=> (m.name||'').toLowerCase().includes(q) || String(m.year||'').includes(q) );
      if(found.length===0){ alert('Không tìm thấy'); return; }
      renderTree();
      selectMember(found[0].id);
    });

    document.getElementById('btnShare').addEventListener('click', ()=>{
      const f = loadFamily();
      document.getElementById('shareJson').value = JSON.stringify(f, null, 2);
      document.getElementById('modalShare').classList.remove('hidden');
    });
    document.getElementById('btnCloseShare').addEventListener('click', ()=> document.getElementById('modalShare').classList.add('hidden'));
    document.getElementById('btnCopyShare').addEventListener('click', ()=>{
      const t = document.getElementById('shareJson');
      t.select();
      document.execCommand('copy');
      alert('JSON đã được sao chép vào clipboard (demo).');
      pushActivity('Chia sẻ phả đồ (sao chép JSON)');
    });

    document.getElementById('btnZoomIn').addEventListener('click', ()=> alert('Zoom in (demo)'));
    document.getElementById('btnZoomOut').addEventListener('click', ()=> alert('Zoom out (demo)'));
    document.getElementById('btnFit').addEventListener('click', ()=> alert('Fit to screen (demo)'));

    renderTree();

    window.addEventListener('storage', function(e){
      if(e.key === 'gp_family' || e.key === 'gp_last_update'){
        renderTree();
      }
    });
  </script>

  <style>
    /* small file-scoped tweaks for phado page */
    .node .spouse{margin-top:6px;color:#c026d3;font-weight:600}
    .modal{position:fixed;inset:0;display:flex;align-items:center;justify-content:center;background:rgba(2,6,23,0.45);z-index:60}
    .modal.hidden{display:none}
    .modal-card{background:white;padding:18px;border-radius:12px;max-width:720px;width:90%;box-shadow:0 18px 50px rgba(2,6,23,0.18)}
    .card-mini{background:white;padding:12px;border-radius:10px;box-shadow:0 6px 18px rgba(2,6,23,0.04)}
  </style>
</body>
</html>
