<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<!doctype html>
<html lang="vi">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Quản trị — GiaPhả</title>
  <link rel="stylesheet" href="css/style.css">
</head>
<body>
  <header class="navbar small">
    <a class="brand" href="index.jsp">GiaPhả<span class="brand-dot">.</span></a>
    <nav class="breadcrumb">
      <a href="index.jsp">Trang chủ</a> / <span>Quản trị</span>
    </nav>
    <div class="nav-actions">
      <a class="btn ghost" href="index.jsp">Quay về</a>
    </div>
  </header>

  <main class="container">
    <section class="panel">
      <div class="panel-head">
        <h2>Quản trị hệ thống</h2>
        <div class="actions">
          <button class="btn" id="btnAddAdmin">Thêm quản trị</button>
        </div>
      </div>

      <div class="grid-2">
        <div class="card">
          <h4>Activity log (Nhật ký hoạt động)</h4>
          <div id="activityList" style="max-height:320px;overflow:auto;padding-top:8px"></div>
          <div style="margin-top:10px;text-align:right">
            <button class="btn ghost" id="btnClearActivity">Xóa nhật ký</button>
          </div>
        </div>

        <div class="card">
          <h4>Quản lý người dùng & phân quyền</h4>
          <div id="userList"></div>

          <div style="margin-top:12px">
            <form id="frmUser" onsubmit="return false;">
              <div class="form-row"><label>Tên</label><input id="u_name" required></div>
              <div class="form-row"><label>Vai trò</label>
                <select id="u_role"><option value="user">Người dùng</option><option value="admin">Quản trị</option></select>
              </div>
              <div style="display:flex;gap:8px">
                <button class="btn" id="btnCreateUser">Tạo</button>
                <button class="btn ghost" id="btnResetUser">Đặt lại</button>
              </div>
            </form>
          </div>
        </div>
      </div>

    </section>
  </main>

  <footer class="footer small">
    <div>© 2025 — GiaPhả</div>
  </footer>

  <script>
    function uid(){ return 'u-' + Math.random().toString(36).slice(2,10); }
    function pushActivity(text){
      const logs = JSON.parse(localStorage.getItem('gp_activity') || '[]');
      logs.unshift({ time: new Date().toLocaleString(), text });
      if(logs.length>500) logs.pop();
      localStorage.setItem('gp_activity', JSON.stringify(logs));
      renderActivity();
    }

    function renderActivity(){
      const logs = JSON.parse(localStorage.getItem('gp_activity') || '[]');
      const el = document.getElementById('activityList');
      el.innerHTML = logs.map(l=>`<div class="muted-small" style="padding:6px;border-bottom:1px solid rgba(2,6,23,0.04)"><strong>${l.time}</strong><div style="margin-top:4px">${l.text}</div></div>`).join('') || '<div class="muted">Chưa có hoạt động</div>';
    }

    function loadUsers(){
      const u = JSON.parse(localStorage.getItem('gp_users') || '[]');
      if(u.length===0){
        const admin = { id: uid(), name: 'admin', role: 'admin' };
        localStorage.setItem('gp_users', JSON.stringify([admin]));
        pushActivity('Tạo user admin mặc định');
        return [admin];
      }
      return u;
    }
    function renderUsers(){
      const users = loadUsers();
      const el = document.getElementById('userList');
      el.innerHTML = users.map(u=>`<div style="display:flex;justify-content:space-between;align-items:center;padding:6px;border-bottom:1px solid rgba(2,6,23,0.04)">
        <div><strong>${u.name}</strong><div class="muted-small">${u.role}</div></div>
        <div>
          <button class="btn ghost" onclick="toggleRole('${u.id}')">Đổi vai trò</button>
          <button class="btn" onclick="deleteUser('${u.id}')">Xóa</button>
        </div>
      </div>`).join('');
    }

    function toggleRole(id){
      const users = JSON.parse(localStorage.getItem('gp_users') || '[]');
      const u = users.find(x=>x.id===id);
      if(!u) return;
      u.role = u.role === 'admin' ? 'user' : 'admin';
      localStorage.setItem('gp_users', JSON.stringify(users));
      pushActivity('Đổi vai trò: ' + u.name + ' -> ' + u.role);
      renderUsers();
    }
    function deleteUser(id){
      if(!confirm('Xóa user?')) return;
      let users = JSON.parse(localStorage.getItem('gp_users') || '[]');
      users = users.filter(x=>x.id!==id);
      localStorage.setItem('gp_users', JSON.stringify(users));
      pushActivity('Xóa user (id=' + id + ')');
      renderUsers();
    }

    document.getElementById('btnCreateUser').addEventListener('click', ()=>{
      const name = document.getElementById('u_name').value.trim();
      const role = document.getElementById('u_role').value;
      if(!name) return alert('Nhập tên');
      const users = JSON.parse(localStorage.getItem('gp_users') || '[]');
      const u = { id: uid(), name, role };
      users.push(u);
      localStorage.setItem('gp_users', JSON.stringify(users));
      pushActivity('Tạo user: ' + name + ' (' + role + ')');
      renderUsers();
      document.getElementById('u_name').value = '';
    });

    document.getElementById('btnResetUser').addEventListener('click', ()=> {
      document.getElementById('u_name').value = '';
      document.getElementById('u_role').value = 'user';
    });

    document.getElementById('btnAddAdmin').addEventListener('click', ()=> {
      document.getElementById('u_name').value = 'quản trị mới';
      document.getElementById('u_role').value = 'admin';
    });

    document.getElementById('btnClearActivity').addEventListener('click', ()=>{
      if(!confirm('Xóa toàn bộ nhật ký hoạt động?')) return;
      localStorage.removeItem('gp_activity');
      pushActivity('Xóa nhật ký hoạt động (by admin)');
      renderActivity();
    });

    // init
    renderActivity();
    renderUsers();
  </script>
</body>
</html>
