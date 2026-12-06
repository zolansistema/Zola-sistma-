<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="prova_2.GerenciadorLogin"%>
<%
String profSessao = (String) session.getAttribute("professorLogado");
String msg = "";
if ("POST".equalsIgnoreCase(request.getMethod())) {
String nome = request.getParameter("nome");
String senhaAtual = request.getParameter("senhaAtual");
String novaSenha = request.getParameter("novaSenha");
String novaSenha2 = request.getParameter("novaSenha2");
if (nome == null) nome = profSessao != null ? profSessao : "";

if (novaSenha == null || novaSenha2 == null || !novaSenha.equals(novaSenha2)) {
msg = "As senhas novas não são iguais.";
} else if (!GerenciadorLogin.verificarSenhaProfessor(nome, senhaAtual)) {
msg = "Senha atual errada.";
} else {
GerenciadorLogin.trocarSenhaProfessor(nome, novaSenha);
session.setAttribute("msgSenha", "Senha trocada com sucesso!");
session.setAttribute("tipoLogado", "professor");
session.setAttribute("professorLogado", nome);
response.sendRedirect("professor.jsp");
return;
}
}
if (profSessao == null) profSessao = "";
%>
<!DOCTYPE html><html><head><meta charset="UTF-8">

<meta name="viewport" content="width=device-width, initial-scale=1.0">
<link rel="stylesheet" href="zolan-final.css">
<style>body{font-family:Arial;background:#f4f4f4;padding:20px}
.box{background:#fff;max-width:450px;margin:auto;padding:25px;border-radius:10px}
input{width:100%;padding:12px;margin:8px 0;border:1px solid #ccc;border-radius:5px;box-sizing:border-box}
button{width:100%;padding:13px;background:#ca8a04;color:#fff;border:none;border-radius:5px;font-weight:bold;cursor:pointer}</style>
</head><body><div class="box"><h2>🔑 Trocar a Minha Senha</h2>
<p>Olá <b><%= profSessao %></b>. É a tua primeira sessão. Troca a senha temporária <b>1234</b> pela tua.</p>
<p style="font-size:13px;color:#666">Só podes trocar a senha. Curso / Disciplina / Classe / Turma ficam travados.</p>
<% if(!msg.isEmpty()){ %><p style="color:red;background:#fee2e2;padding:10px;border-radius:5px"><%=msg%></p><% } %>
<form method="post" action="trocarSenha.jsp">
<input type="hidden" name="nome" value="<%= profSessao %>">
<label>Senha Atual (1234):</label><input type="password" name="senhaAtual" required>
<label>Nova Senha:</label><input type="password" name="novaSenha" required>
<label>Repete a Nova Senha:</label><input type="password" name="novaSenha2" required>
<button>Trocar Senha</button>
</form></div></body></html>
