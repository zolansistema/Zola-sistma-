<%@page import="prova_2.GerenciadorLogin"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
String msg = "";
boolean recuperado = "1".equals(request.getParameter("recuperado"));
if ("POST".equalsIgnoreCase(request.getMethod())) {
String novoNome = request.getParameter("novoNome");
String novaSenha = request.getParameter("novaSenha");
String novaSenha2 = request.getParameter("novaSenha2");
if (novoNome == null || novoNome.trim().isEmpty() || novaSenha == null || novaSenha.trim().isEmpty()) msg = "Preenche nome e senha.";

else if (!novaSenha.equals(novaSenha2)) msg = "As senhas não são iguais.";
else if (novoNome.trim().equalsIgnoreCase("admin") && novaSenha.trim().equals("admin2026")) msg = "Não podes usar o mesmo nome e senha padrão. Mete outros.";
else {
GerenciadorLogin.trocarAdmin(novoNome, novaSenha);
session.setAttribute("tipoLogado", "admin");
session.setAttribute("adminLogado", novoNome.trim());
response.sendRedirect("admin.jsp"); return;
}
}
%>
<!DOCTYPE html><html><head><meta charset="UTF-8"><title>Trocar Admin</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link rel="stylesheet" href="zolan-final.css"><!-- comment --><style>body{font-family:Arial;background:#f4f4f4;padding:20px} 
.box{background:#fff;max-width:450px;margin:auto;padding:25px;border-radius:10px} input{width:100%;padding:12px;margin:8px 0;border:1px solid #ccc;border-radius:5px;box-sizing:border-box} button{width:100%;padding:13px;background:#0f172a;color:#fff;border:none;border-radius:5px;font-weight:bold;cursor:pointer}</style>
</head><body><div class="box"><h2>🔐 <%= recuperado ? "Recuperação do Admin" : "Primeira vez do Admin" %></h2>
<% if (recuperado) { %><p style="background:#fef9c3;padding:10px;border-radius:5px">Recuperaste o acesso com ZOLAN / RECUPERAR + ano. O Admin antigo foi apagado. Cria agora o teu novo nome e senha.</p><% } else { %>
<p>Entraste com o padrão <b>admin / admin2026</b>. Por segurança, tens que trocar 

o teu <b>nome</b> e a tua <b>senha</b> agora. Depois o padrão já não funciona.</p><% } %>
<% if(!msg.isEmpty()){ %><p style="color:red;background:#fee2e2;padding:10px;border-radius:5px"><%=msg%></p><% } %>
<form method="post" action="trocarAdmin.jsp">
<label>Teu Nome de Admin:</label><input name="novoNome" placeholder="Ex: Zolan Admin" required>
<label>Nova Senha:</label><input type="password" name="novaSenha" required>
<label>Repete a Nova Senha:</label><input type="password" name="novaSenha2" required>
<button>Salvar e Entrar</button>
</form></div></body></html>
