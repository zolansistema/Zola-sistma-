<%@page import="prova_2.GerenciadorArquivo"%>
<%@page import="prova_2.GerenciadorLogin"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%!
String paraNomeProprio(String nome) {
if (nome == null) return "";
nome = nome.trim().replaceAll("\\s+", " ").toLowerCase();
if (nome.isEmpty()) return "";
String[] partes = nome.split(" ");
StringBuilder sb = new StringBuilder();
for (int i = 0; i < partes.length; i++) {
if (partes[i].length() == 0) continue;
String p = partes[i];
String[] sub = p.split("-");
for (int j = 0; j < sub.length; j++) {
if (sub[j].length() > 0) {

sb.append(Character.toUpperCase(sub[j].charAt(0)));
if (sub[j].length() > 1) sb.append(sub[j].substring(1));
}
if (j < sub.length - 1) sb.append("-");
}
if (i < partes.length - 1) sb.append(" ");
}
return sb.toString();
}
%>
<%
request.setCharacterEncoding("UTF-8");
String nomeParam = "";
String msg = "";
boolean cadastrado = false;
String nomeCadastrado = "";
if ("POST".equalsIgnoreCase(request.getMethod())) {

String nome = request.getParameter("nome");
String curso = request.getParameter("curso");
String classe = request.getParameter("classe");
String turma = request.getParameter("turma");
String periodo = request.getParameter("periodo");
String senha = request.getParameter("senha");
String senha2 = request.getParameter("senha2");
if (nome == null || nome.trim().isEmpty()) {
msg = "Escreve o teu nome como está no BI.";
} else if (curso == null || curso.trim().isEmpty()) {
msg = "Selecciona o teu Curso.";
} else if (classe == null || classe.trim().isEmpty()) { msg = "Selecciona a tua Classe.";
} else if (turma == null || turma.trim().isEmpty()) {
msg = "Selecciona a tua Turma.";
} else if (periodo == null || periodo.trim().isEmpty()) {
msg = "Selecciona o teu Período: Manhã, Tarde ou Noite.";
} else if (senha == null || senha.trim().isEmpty()) {
msg = "Cria a tua senha. Não deixes vazio.";

} else if (!senha.equals(senha2)) {
msg = "As senhas não são iguais.";
} else if (GerenciadorLogin.getDadosAluno(nome.trim()) != null) {
msg = "Já estás cadastrado com esse nome exato. Faz login com a tua senha.";
} else if (GerenciadorLogin.alunoJaExistePrimeiroUltimo(nome.trim())) {
String nomeExistente = GerenciadorLogin.getNomeExistenteDuplicado(nome.trim());
msg = "Já existe cadastro com mesmo primeiro e último nome: " + nomeExistente + ". Não podes cadastrar duas vezes. Faz login.";
} else {
String nomeBI = paraNomeProprio(nome);
boolean ok = GerenciadorLogin.cadastrarAlunoComSenha(nomeBI, curso, classe, turma, periodo, 

senha.trim());
if (ok) {
cadastrado = true;
nomeCadastrado = nomeBI;
} else {
msg = "Erro ao cadastrar. Tenta de novo.";
}
}
nomeParam = nome != null ? nome : "";
}
List<String> cursos = new ArrayList<String>();
try {
// USA O GERENCIADOR ARQUIVO - sem bloco copiado
cursos = GerenciadorArquivo.ler(GerenciadorArquivo.FICHEIRO_CURSOS);
} catch (Exception e) {}
%>
<!DOCTYPE html>
<html>

<head>
<meta charset="UTF-8"><title>Cadastro Estudante - Zolan</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
*{box-sizing: border-box;font-family: 'Segoe UI', Arial, sans-serif;}
body {margin: 0;min-height: 100vh;background: linear-gradient(135deg,#0d2a54 0%,#1a56a8 55%,#0ea5e9 100%);display: flex;align-items: center;justify-content: center; padding: 16px;}
.card {background: #fff;width: 100%;max-width: 440px;border-radius: 18px;box-shadow: 0 20px 50px rgba(0,0,0,.25);overflow: hidden;}
.top {background: #0d2a54;color: #fff;text-align: center;padding: 26px 20px 20px;}
.logo {width: 66px;height: 66px;background: #fff;color: #0d2a54;border-radius: 50%;display: flex;align-items: center;justify-content: center;font-size: 32px;font-weight: 900;margin: 0 auto 10px;}

.top h1 {margin: 0; font-size: 22px;}
.body {padding: 24px;}
label.field {display: block;font-size: 13px;font-weight: 700;margin: 12px 0 5px;color: #333;}
input, select {width: 100%;padding: 13px 14px;border: 1px solid #ddd;border-radius: 10px;font-size: 15px;outline: none;}
.btn {width: 100%;padding: 14px;background: #0d2a54;color: #fff;border: none;border-radius: 10px;font-size: 16px;font-weight: 800;cursor: pointer; margin-top: 18px;}
.erro {background: #fde8e8;color: #9b1c1c;border: 1px solid #f8b4b4;padding: 11px;border-radius: 10px;font-size: 13px;text-align: center;}
.footer {text-align: center;font-size: 11px;color: #999;padding: 0 0 16px;}
.dica {font-size: 12px;color: #dc2626;background: #fef2f2;padding: 8px 10px;border-radius: 8px;margin-top: 4px;}
.overlay {position: fixed;inset: 0;background: rgba(0,0,0,.55);display: flex;align-items: center;justify-content: center;z-index: 9999;}
.modal {background: #fff;width: 90%;max-width: 360px;border-radius: 16px;padding: 24px;text-align: center;}
</style>
<script>
function paraBI(el) {
var v = el.value.toLowerCase();
v = v.replace(/(^|\s|-)([a-zà-ÿ])/g, function (m, p1, p2) {return p1 + p2.toUpperCase();});
v = v.replace(/\s+/g, ' ');
el.value = v;
}
function validar() {
var curso = document.getElementById('curso').value;
var classe = document.getElementById('classe').value;
var turma = document.getElementById('turma').value;

var periodo = document.getElementById('periodo').value;
var nome = document.getElementById('nome').value.trim();
var senha = document.getElementById('senha').value; var senha2 = document.getElementById('senha2').value;
if (nome.split(' ').length < 2) {alert('Escreve o nome COMPLETO como está no BI.');return false;}
if (!curso || !classe || !turma || !periodo) {alert('Preenche todos os campos!');return false;}
if (senha.length < 4 || senha !== senha2) {alert('Senha inválida!');return false;}
return true;
}
</script>
</head>
<body>
<% if (cadastrado) {%>

<div class="overlay"><div class="modal"><div style="font-size:48px">✅</div><h2 style="color:#166534">Cadastro Realizado!</h2><p><b><%=nomeCadastrado%></b> foi cadastrado com sucesso!</p><button class="btn" onclick="window.location = 'login.jsp?ok=cadastro&nome=<%=java.net.URLEncoder.encode(nomeCadastrado, "UTF-8")%>'">Ir para Login Agora</button></div></div>
<script>setTimeout(function () {window.location = 'login.jsp?ok=cadastro&nome=<%=java.net.URLEncoder.encode(nomeCadastrado, "UTF-8")%>'; }, 3000);</script>
<% } %>
<div class="card"> <div class="top"><div class="logo">Z</div><h1>SISTEMA ZOLAN</h1><p>Cadastro do Estudante</p></div>
<div class="body">
<% if (!msg.isEmpty()) {%><p class="erro">⚠️<%=msg%></p><% }%>
<form method="post" 

action="cadastroAluno.jsp" onsubmit="return validar()">
<label class="field">Nome Completo - como está no BI:</label>
<input id="nome" name="nome" value="<%=nomeParam%>" oninput="paraBI(this)" required>
<div class="dica">⚠️ Escreve IGUAL ao BI.</div>
<label class="field">Curso:</label>
<select id="curso" name="curso" required>
<option value="" disabled selected>-- Selecciona o teu Curso --</option>
<% for (String c : cursos) { if(c!=null && !c.trim().isEmpty()){ String val = c.split(";")[0].trim(); %>
<option value="<%=val%>"><%=val%></option>
<% }} %>
</select>
<label class="field">Classe:</label>
<select id="classe" name="classe" required><option value="" disabled selected>-- Classe --</option><option value="10">10ª</option><option value="11">11ª</option><option value="12">12ª</option><option value="13">13ª</option></select>
<div style="display:grid;grid-template-columns:1fr 1fr;gap:12px">
<div><label class="field">Turma:</label><select id="turma" name="turma" required><option value="" disabled selected>-- Turma --</option><option value="A">A</option><option value="B">B</option><option value="C">C</option><option value="D">D</option></select></div>
<div><label class="field">Período:</label><select id="periodo" name="periodo" required><option value="" disabled selected>-- Período --</option><option value="Manhã">Manhã</option><option value="Tarde">Tarde</option><option value="Noite">Noite</option></select></div>
</div>

<label class="field">Senha:</label><input type="password" id="senha" name="senha" required>
<label class="field">Repete:</label><input type="password" id="senha2" name="senha2" required>
<button class="btn">Cadastrar</button>
</form>
<p style="text-align:center;font-size:13px;margin-top:12px"><a href="login.jsp">Voltar ao Login</a></p> </div>
<div class="footer">Sistema Zolan Online © <%= java.time.Year.now()%></div>
</div>
</body>
</html>
