<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
String erro = request.getParameter("erro");
String ok = request.getParameter("ok");
String nomeOk = request.getParameter("nome");
if (erro == null) {
String qs = request.getQueryString();
if (qs != null && qs.contains("nao_pagou")) erro = "nao_pagou";
if (qs != null && qs.contains("seguranca")) erro = "seguranca";
}
if (erro != null) erro = erro.trim();
if ("nao_pagou".equals(erro)) {
erro = "Não pagaste o mês de referência";
}
if ("seguranca".equals(erro)) {
erro = "Sessão expirada ou acesso negado. Faz login de novo.";
}

%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Entrar - Zolan</title>
<style>
*{box-sizing:border-box;font-family:'Segoe UI',Arial,sans-serif}
body{margin:0;min-height:100vh;display:flex;align-items:center;justify-content:center;padding:16px;background: linear-gradient(135deg, #0a1a4a 0%, #1a4fa8 25%, #0e7490 70%, #06b6a8 100%);}
.card{width:100%;max-width:420px;background:#f8faf7;border-radius:18px;overflow:hidden;box-shadow:0 25px 60px rgba(0,0,0,.35)}
.top{background:linear-gradient(180deg,#131a3a,#1e284e);color:#fff;text-align:center;padding:28px 22px 22px}
.z-logo{width:64px;height:64px;background:#f4f1e8;border-radius:50%;display:flex;align-items:center;justify-content:center;margin:0 auto 14px;font-size:32px;font-weight:900;color:#1e284e}
.top h1{margin:0;font-size:20px;font-weight:800}
.top p{margin:6px 0 0;font-size:12px;opacity:.8}
.body{padding:22px 24px 18px;background:#f8faf7}
.alerta{background:#fde8e8;border:1px solid #f8b4b4;color:#7a1a1a;padding:10px 12px;border-radius:10px;font-size:12px;text-align:center;margin-bottom:14px}
.sucesso{background:#dcfce7;border:1px solid #86efac;color:#166534;padding:12px;border-radius:10px;font-size:13px;text-align:center;margin-bottom:14px;font-weight:700}
.tabs{display:flex;gap:6px;margin-bottom:18px;justify-content:center}
.tabs label{flex:1;cursor:pointer} .tabs input{display:none}
.tabs span{display:block;text-align:center;padding:9px 6px;border-radius:10px;font-size:12px;font-weight:600;color:#5b657a;background:#eef2ff}
.tabs input:checked+span{background:#1e3a8a;color:#fff}
label.field{display:block;font-size:12px;font-weight:700;color:#3a4255;margin:14px 0 6px}
.input{width:100%;padding:13px 14px;border:1.5px solid #e3e6e0;border-radius:10px;background:#fff;font-size:14px}
.btn{width:100%;padding:13px;border:none;border-radius:12px;background:linear-gradient(135deg,#1e3a8a,#2a5cc0);color:#fff;font-weight:800;font-size:13px;cursor:pointer;margin-top:18px}
.bottom-links{text-align:center;margin-top:14px;font-size:11px;color:#7a8192} .bottom-links a{color:#7a304e;text-decoration:none;font-weight:700}
.footer{text-align:center;font-size:9px;color:#a8adb8;margin-top:14px}
.mostrar{float:right;font-size:11px;color:#5b657a;cursor:pointer}
</style>
<script>
function mostrarSenha(){
var s=document.getElementById('senha');
s.type=s.type==='password'?'text':'password';
}
</script>
</head>
<body>
<div class="card">
<div class="top"><div class="z-logo">Z</div><h1>SISTEMA ZOLAN</h1><p>Provas Online • Escola</p></div>

<div class="body">
<% if (ok != null && "cadastro".equals(ok)) { %>
<div class="sucesso">✅ Cadastro feito com sucesso<%= nomeOk != null && !nomeOk.isEmpty() ? ", " + nomeOk : "" %>! Faz login agora.</div>
<% } %>
<% if(erro!=null && !erro.isEmpty()){ %><div class="alerta">⚠️ <%= erro %></div><% } %>
<form method="post" action="login">
<div class="tabs">
<label><input type="radio" name="tipo" value="aluno" checked><span>👨‍🎓 Estudante</span></label>
<label><input type="radio" name="tipo" value="professor"><span>👨‍🏫 Professor</span></label>
<label><input type="radio" name="tipo" value="admin"><span>👮 Admin</span></label>
</div>
<label class="field">Nome completo</label>
<input class="input" type="text" name="usuario" value="<%= nomeOk != null ? nomeOk : "" %>" placeholder="Digite seu nome completo" required>
<label class="field">Senha <span class="mostrar" onclick="mostrarSenha()">👁 Mostrar</span></label>
<input class="input" type="password" id="senha" name="senha" required placeholder="••••••••">
<button class="btn" type="submit">ENTRAR →</button>
<div class="bottom-links">Estudante novo? <a href="cadastroAluno.jsp">Cadastro</a> | <a href="esqueciSenha.jsp">Esqueci a senha</a></div>
<div class="footer">Sistema Zolan Online © <%= java.time.Year.now() %></div>
</form>
</div>
</div>
</body>
</html>

