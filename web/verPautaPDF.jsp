<%@page contentType="text/html" pageEncoding="UTF-8" %>
<%@page import="prova_2.GerenciadorInstituto" %>
<%@page import="prova_2.GerenciadorResultados" %>
<%@page import="prova_2.UtilProfessor" %>
<%@page import="java.util.*" %>
<%@page import="java.nio.file.*" %>
<%
String prof = (String) session.getAttribute("professorLogado");
if (prof == null) { prof = (String) session.getAttribute("professor_nome"); }
if (prof == null) { prof = (String) session.getAttribute("nome"); }
String adminLogado = (String) session.getAttribute("adminLogado");
String tipoLogado = (String) session.getAttribute("tipoLogado");
boolean eAdmin = (adminLogado != null || 

"admin".equalsIgnoreCase(tipoLogado) || "administrador".equalsIgnoreCase(tipoLogado) || (prof != null && prof.equalsIgnoreCase("Professor Teste")));
if (prof == null) { prof = ""; }
prof = prof.trim();
if (!prof.isEmpty()) {
session.setAttribute("professorLogado", prof);
session.setAttribute("professor_nome", prof);
}
if (prof.isEmpty() && !eAdmin) {
response.sendRedirect("login.jsp?erro=seguranca");
return;
}
if (prof.isEmpty() && eAdmin) {prof = "Professor Teste"; }
boolean filtrarPorProf = !eAdmin && !"TODOS OS PROFESSORES".equalsIgnoreCase(prof);
String nomeInstituto = "";
try { nomeInstituto = 

GerenciadorInstituto.getNomeInstituto(); } catch (Exception e) {}
if (nomeInstituto == null || nomeInstituto.trim().isEmpty()) { nomeInstituto = "SISTEMA ZOLAN"; }
boolean temLogo = false;
try { temLogo = GerenciadorInstituto.temLogo(); } catch (Exception e) {}
String[] dadosProf = null;
if (filtrarPorProf) try { dadosProf = UtilProfessor.getDadosProfessor(prof); } catch (Exception ex) {}
Set<String> cursosDoProfSet = new LinkedHashSet<>();
Set<String> discsDoProfSet = new LinkedHashSet<>();
Set<String> classesDoProfSet = new LinkedHashSet<>();
Set<String> turmasDoProfSet = new LinkedHashSet<>();
if (dadosProf != null) {

if (dadosProf.length > 1 && dadosProf[1] != null) { for (String v : dadosProf[1].split("[,;]")) { if (!v.trim().isEmpty()) { cursosDoProfSet.add(v.trim()); } } }
if (dadosProf.length > 2 && dadosProf[2] != null) { for (String v : dadosProf[2].split("[,;]")) { if (!v.trim().isEmpty()) { discsDoProfSet.add(v.trim()); } } }
if (dadosProf.length > 3 && dadosProf[3] != null) { for (String v : dadosProf[3].split("[,;]")) { if (!v.trim().isEmpty()) { classesDoProfSet.add(v.trim()); } } }
if (dadosProf.length > 4 && dadosProf[4] != null) { for (String v : dadosProf[4].split("[,;]")) { if (!v.trim().isEmpty()) { turmasDoProfSet.add(v.trim()); } } }
}
String cursoProf = String.join(", ", cursosDoProfSet);
String discProf = String.join(", ", discsDoProfSet);
String classeProf = String.join(", ", 

classesDoProfSet);
String turmaProf = String.join(", ", turmasDoProfSet);
String filtroCurso = request.getParameter("curso");if (filtroCurso == null) { filtroCurso = ""; }
String filtroDisc = request.getParameter("disciplina"); if (filtroDisc == null) { filtroDisc = ""; }
String filtroClasse = request.getParameter("classe"); if (filtroClasse == null) { filtroClasse = ""; }
String filtroTurma = request.getParameter("turma"); if (filtroTurma == null) { filtroTurma = ""; }
List<Map<String, String>> todos = new ArrayList<>();
try {
String base = GerenciadorResultados.PASTA_RESULTADOS;
if (base == null || base.isEmpty()) { base = "zolan-data/resultados"; }
Path pBase = Paths.get(base);
if (Files.exists(pBase)) {
List<Path> fs = new ArrayList<>();
Files.walk(pBase).filter(f -> f.toString().endsWith(".txt") && !f.toString().contains("_parcial")).forEach(f -> fs.add(f));
for (Path f : fs) {
Map<String, String> d = new HashMap<>();
for (String l : Files.readAllLines(f)) { if (l.contains("=")) {String[] kv = l.split("=", 2); d.put(kv[0].trim().toUpperCase(), kv[1].trim()); } }
String aProf = d.getOrDefault("PROF", ""); if (aProf.isEmpty()) { aProf = d.getOrDefault("PROFESSOR", ""); }
String alu = d.getOrDefault("ESTUDANTE", ""); if (alu.isEmpty()) { alu = d.getOrDefault("NOME", ""); }
if (alu.isEmpty()) { continue; }
d.put("PROF", aProf); d.put("ESTUDANTE", alu);
String aCurso = d.getOrDefault("CURSO", ""); 

String aDisc = d.getOrDefault("DISCIPLINA", ""); String aClasse = d.getOrDefault("CLASSE", ""); String aTurma = d.getOrDefault("TURMA", "");
if (filtrarPorProf) {
if (!cursosDoProfSet.isEmpty() && !aCurso.isEmpty() && !cursosDoProfSet.contains(aCurso)) { continue; }
if (!discsDoProfSet.isEmpty() && !aDisc.isEmpty() && !discsDoProfSet.contains(aDisc)) { continue; }
if (!classesDoProfSet.isEmpty() && !aClasse.isEmpty() && !classesDoProfSet.contains(aClasse)) { continue; }
if (!turmasDoProfSet.isEmpty() && !aTurma.isEmpty() && !turmasDoProfSet.contains(aTurma)) { continue; }
}
boolean dup = false;
for (Map<String, String> x : todos) { if (x.get("ALUNO").equals(alu) && 

x.getOrDefault("DISCIPLINA", "").equals(d.getOrDefault("DISCIPLINA", "")) && x.getOrDefault("CURSO", "").equals(d.getOrDefault("CURSO", "")) && x.getOrDefault("CLASSE", "").equals(d.getOrDefault("CLASSE", "")) && x.getOrDefault("TURMA", "").equals(d.getOrDefault("TURMA", ""))) { dup = true; } }
if (!dup) { todos.add(d); }
}
}
} catch (Exception e) { e.printStackTrace(); }
TreeSet<String> cursosSet = new TreeSet<>(cursosDoProfSet);
TreeSet<String> discsSet = new TreeSet<>(discsDoProfSet);
TreeSet<String> classesSet = new TreeSet<>(classesDoProfSet);
TreeSet<String> turmasSet = new TreeSet<>(turmasDoProfSet);

if (eAdmin) {
for (Map<String, String> r : todos) {
String c = r.getOrDefault("CURSO", ""); if (!c.isEmpty()) { cursosSet.add(c); }
String d = r.getOrDefault("DISCIPLINA", ""); if (!d.isEmpty()) { discsSet.add(d); }
String cl = r.getOrDefault("CLASSE", ""); if (!cl.isEmpty()) { classesSet.add(cl); }
String t = r.getOrDefault("TURMA", ""); if (!t.isEmpty()) { turmasSet.add(t); }
}
}
List<Map<String, String>> pauta = new ArrayList<>();
for (Map<String, String> r : todos) {
if (!filtroCurso.isEmpty() && !r.getOrDefault("CURSO", "").equalsIgnoreCase(filtroCurso)) { continue; }
if (!filtroDisc.isEmpty() && !r.getOrDefault("DISCIPLINA", "").equalsIgnoreCase(filtroDisc)) { continue; }

if (!filtroClasse.isEmpty() && !r.getOrDefault("CLASSE", "").equalsIgnoreCase(filtroClasse)) {continue; }
if (!filtroTurma.isEmpty() && !r.getOrDefault("TURMA", "").equalsIgnoreCase(filtroTurma)) { continue; }
pauta.add(r);
}
pauta.sort(( a, b)->a.get("ESTUDANTE").compareToIgnoreCase(b.get("ESTUDANTE")));
int aprov = 0;
for (Map<String, String> r : pauta) { try { if (Double.parseDouble(r.getOrDefault("NOTA_FINAL", "0").replace(",", ".")) >= 10) { aprov++; } } catch (Exception e) {} }
String hoje = new java.text.SimpleDateFormat("dd/MM/yyyy").format(new java.util.Date());
%>
<!DOCTYPE html>
<html>

<head>
<meta charset="UTF-8">
<title>Pauta - <%= prof%></title>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<link rel="stylesheet" href="zolan-final.css">
<style>
*{ box-sizing:border-box; font-family:'Segoe UI',Arial,sans-serif }
body{ margin:0; background:#e8edf3; padding:14px; color:#1e293b }
.pagina{ background:#fff; max-width:900px; margin:0 auto; padding:28px 30px }
.topo{ display:flex; justify-content:space-between; align-items:center; border-bottom:3px solid #0d2a54; padding-bottom:12px }
.logo{ width:52px; height:52px; background:#0d2a54; color:#fff; border-radius:50%; display:flex; align-items:center; justify-content:center; font-size:22px; font-weight:900 }

.escola{ flex:1; padding-left:12px }
.escola h1{ margin:0; font-size:18px; color:#0d2a54 }
.escola p{ margin:2px 0 0; font-size:11px; color:#64748b; text-transform:uppercase; letter-spacing:1px }
.doc{ text-align:right }
.doc span{ background:#0d2a54; color:#fff; padding:6px 12px; border-radius:20px; font-size:11px; font-weight:700 }
.titulo{ text-align:center; margin:16px 0 6px }
.titulo h2{ margin:0; font-size:24px; color:#0d2a54 }
.titulo p{ margin:4px 0; color:#64748b; font-size:13px }
.info{ display:grid; grid-template-columns:1fr 1fr 1fr 1fr; gap:0; border:1px solid #e2e8f0; border-radius:10px; overflow:hidden; margin:14px 0 }
.info div{ padding:10px; text-align:center; font-size:13px; border-right:1px solid #e2e8f0 }
.info b{ display:block; color:#0d2a54; font-

size:14px }
.stats{ display:flex; gap:10px; margin:12px 0 }
.stats div{ flex:1; text-align:center; padding:12px; border-radius:10px; font-size:13px }
.stats b{ display:block; font-size:22px }
table{ width:100%; border-collapse:collapse; margin-top:10px; font-size:14px }
th{ background:#0d2a54; color:#fff; padding:11px 8px; text-align:left }
td{ padding:10px 8px; border-bottom:1px solid #e2e8f0 }
tr:nth-child(even) td{ background:#f8fafc }
.badge{ padding:5px 10px; border-radius:20px; font-size:12px; font-weight:700; color:#fff }
.assin{ margin-top:34px; display:grid; grid-template-columns:1fr 1fr; gap:30px; text-align:center; font-size:13px }
.assin .lin{ border-top:1px solid #334155; margin:44px 20px 6px }.rodape{ margin-top:16px; text-align:center; font-size:11px; color:#94a3b8; border-top:1px solid #e2e8f0; 

padding-top:10px }
label{ display:block; font-size:13px; font-weight:700; margin:12px 0 5px }
select{ width:100%; padding:12px; border:1px solid #ddd; border-radius:10px }
.grid2{ display:grid; grid-template-columns:1fr 1fr; gap:12px }
.btn{ width:100%; padding:16px; border:none; border-radius:12px; font-weight:800; font-size:16px; cursor:pointer; margin-top:12px }
.btn-print{ background:#16a34a; color:#fff }
.btn-back{ background:#e2e8f0; color:#0d2a54; display:inline-block; padding:12px 18px; border-radius:10px; text-decoration:none; font-weight:700 }
.btn-view{ background:#0284c7; color:#fff; padding:7px 12px; border-radius:8px; text-decoration:none; font-size:12px; font-weight:700; white-space:nowrap }
@media print{ body{ background:#fff; padding:0 } .pagina{ box-shadow:none; max-width:100%; 

padding:0 } .no-print{ display:none!important } @page{ margin:12mm } }
@media(max-width:600px){ .pagina{ padding:18px 14px } .info{ grid-template-columns:1fr 1fr } .grid2{ grid-template-columns:1fr } }
</style>
</head>
<body>
<div class="pagina">
<div class="no-print" style="margin-bottom:12px">
<a class="btn-back" href="professor.jsp">⬅Voltar para Painel Professor</a>
<a class="btn-back" href="verProvasAlunos.jsp" style="background:#0d2a54;color:#fff">Ver Provas</a></div>
<div class="topo">
<div style="display:flex;align-items:center">
<% if (temLogo) { %><img src="logo.jsp" style="width:52px;height:52px;object-fit:contain;border-radius:50%;background:#fff;border:1px solid #e2e8f0"><% } else { %><div class="logo">Z</div><% }%>
<div class="escola"><h1><%= nomeInstituto%></h1><p>Gestão de Provas & Pautas</p></div>
</div>
<div class="doc"><span>DOC. OFICIAL</span><p style="font-size:11px;color:#64748b;margin:6px 0 0">Data: <%= hoje%></p></div>
</div>
<div class="titulo"><h2>PAUTA DE NOTAS</h2><p>Mapa oficial de classificações</p></div>
<div class="info">
<div>Professor<b><%= prof%></b></div>
<div>Disciplina<b><%= filtroDisc.isEmpty() ? discProf : filtroDisc%></b></div>
<div>Curso / Classe<b><%= filtroCurso.isEmpty() ? cursoProf : filtroCurso%> / <%= filtroClasse.isEmpty() ? classeProf : 

filtroClasse%>ª</b></div>
<div>Turma<b><%= filtroTurma.isEmpty() ? turmaProf : filtroTurma%></b></div>
</div>
<div class="stats">
<div style="background:#f0f9ff">Total<b><%= pauta.size()%> alunos</b></div><div style="background:#f0fdf4">Aprovados<b style="color:#16a34a"><%= aprov%></b></div>
<div style="background:#fef2f2">Reprovados<b style="color:#dc2626"><%= pauta.size() - aprov%></b></div>
</div>
<form method="get" class="no-print" id="formFiltro">
<label>1. Curso (só teu curso):</label>
<select name="curso" onchange="document.getElementById('formFiltro').submit()">
<option value="">-- Todos os meus cursos --</option>

<% for (String c : cursosSet) {%><option value="<%= c%>" <%= c.equalsIgnoreCase(filtroCurso) ? "selected" : ""%>><%= c%></option><% } %>
</select>
<div class="grid2">
<div><label>2. Disciplina (só tua):</label><select name="disciplina" onchange="document.getElementById('formFiltro').submit()"><option value="">-- Todas as minhas disciplinas --</option><% for (String d : discsSet) {%><option value="<%= d%>" <%= d.equalsIgnoreCase(filtroDisc) ? "selected" : ""%>><%= d%></option><% } %></select></div>
<div><label>3. Classe (só tua):</label><select name="classe" onchange="document.getElementById('formFiltro').submit()"><option value="">-- Todas as minhas classes --</option><% for (String cl : classesSet) {%><option value="<%= cl%>" <%= cl.equalsIgnoreCase(filtroClasse) ? "selected" : 

""%>><%= cl%>ª Classe</option><% } %></select></div>
</div>
<label>4. Turma (só tua):</label><select name="turma" onchange="document.getElementById('formFiltro').submit()"><option value="">-- Todas as minhas turmas --</option><% for (String t : turmasSet) {%><option value="<%= t%>" <%= t.equalsIgnoreCase(filtroTurma) ? "selected" : ""%>>Turma <%= t%></option><% } %></select>
<a href="verPautaPDF.jsp" style="display:block;text-align:center;color:#dc2626;font-size:13px;margin-top:10px">Limpar filtros</a>
</form>
<table>
<tr><th style="width:40px">Nº</th><th>Aluno</th><th>Professor</th><th>Disciplina</th><th>Curso / Classe / Turma</th><th style="width:80px">Nota / 20</th><th 

style="width:110px">Estado</th><th class="no-print">Prova</th></tr>
<% int n = 1; for (Map<String, String> r : pauta) { String nota = r.getOrDefault("NOTA_FINAL", "-"); double nv = 0;try { nv = Double.parseDouble(nota.replace(",", ".")); } catch (Exception e) {} String pAluno = r.get("ESTUDANTE"); String pProf = r.getOrDefault("PROF", r.getOrDefault("PROFESSOR", "")); %>
<tr>
<td><%= n++%></td>
<td><b><%= pAluno%></b></td>
<td><%= pProf%></td>
<td><%= r.getOrDefault("DISCIPLINA", "-")%></td>
<td><%= r.getOrDefault("CURSO", "-")%> / <%= r.getOrDefault("CLASSE", "-")%>ª / <%= r.getOrDefault("TURMA", "-")%></td>
<td><b><%= nota%></b></td>
<td><span class="badge" style="background:<%= nv >= 10 ? "#16a34a" : "#dc2626"%>"><%= nv >= 10 ? "APROVADO" : 

"REPROVADO"%></span></td>
<td class="no-print"><a class="btn-view" href="verProvaPDF.jsp?aluno=<%= java.net.URLEncoder.encode(pAluno, "UTF8")%>&prof=<%=java.net.URLEncoder.encode(pProf, "UTF-8")%>&disciplina=<%= java.net.URLEncoder.encode(r.getOrDefault("DISCIPLINA", ""), "UTF-8")%>&curso=<%= java.net.URLEncoder.encode(r.getOrDefault("CURSO", ""), "UTF-8")%>&classe=<%= java.net.URLEncoder.encode(r.getOrDefault("CLASSE", ""), "UTF-8")%>&turma=<%= java.net.URLEncoder.encode(r.getOrDefault("TURMA", ""), "UTF-8")%>">VER PROVA</a></td>
</tr>
<% } %>
</table>
<% if (pauta.isEmpty()) { %><p style="text-align:center;color:#dc2626">Pauta vazia.</p><% }%><div class="assin"><div><div class="lin"></div><b>O Professor</b><br><span 

style="color:#64748b"><%= prof%></span></div><div><div class="lin"></div><b>Direção da Escola</b><br><span style="color:#64748b">Carimbo / Assinatura</span></div></div>
<div class="rodape">Documento gerado pelo Sistema Zolan • <%= hoje%></div>
<div class="no-print"><button class="btn btn-print" onclick="window.print()">🖨️IMPRIMIR / GUARDAR EM PDF</button></div>
</div>
</body>
</html>
