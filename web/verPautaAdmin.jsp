<%@page contentType="text/html" pageEncoding="UTF-8" %>
<%@page import="prova_2.GerenciadorMaterias" %>
<%@page import="java.util.*" %>
<%
String profParam = request.getParameter("prof");
String cursoParam = request.getParameter("curso");
String classeParam = request.getParameter("classe");
String turmaParam = request.getParameter("turma");
String periodoParam = request.getParameter("periodo");
String discParam = request.getParameter("disciplina");

String prof = profParam;
if (prof == null || prof.trim().isEmpty()) {
prof = (String) 

session.getAttribute("professorLogado");
if (prof == null) prof = (String) session.getAttribute("professor_nome");
}
boolean isAdmin = session.getAttribute("adminLogado") != null || session.getAttribute("isDev") != null;
if (isAdmin && profParam != null && !profParam.trim().isEmpty()) {
prof = profParam.trim();
}
if (prof == null || prof.trim().isEmpty()) {
if (!isAdmin) { response.sendRedirect("login.jsp?erro=seguranca"); return; }
prof = "";
}

GerenciadorMaterias.inicializarSistema();
List<String> listaProfs = GerenciadorMaterias.getProfessores();
List<String> cursosCadastrados = 

GerenciadorMaterias.carregarCursos();
Set<String> setCursos = new TreeSet<String>();
Set<String> setDisc = new TreeSet<String>();
Set<String> setPer = new TreeSet<String>();
for(String c: cursosCadastrados){
String[] p=c.split(";",-1);
if(p.length>0) setCursos.add(p[0].trim());
if(p.length>=5){
for(String d:p[4].split(",")) if(!d.trim().isEmpty()) setDisc.add(d.trim());
if(!p[3].trim().isEmpty()) setPer.add(p[3].trim());
}
}

List<String> todasPautas = new ArrayList<String>();
try{
if(cursoParam!=null || classeParam!=null || turmaParam!=null){
todasPautas = GerenciadorMaterias.carregarResultadosDoProfessor(prof, cursoParam, classeParam, turmaParam);
}else{
todasPautas = GerenciadorMaterias.carregarResultadosDoProfessor(prof, null, null, null);
if(todasPautas.isEmpty()){
List<String> todos = GerenciadorMaterias.carregarResultados();
if(prof.isEmpty()){
todasPautas = todos;
}else{
for(String l: todos){
String[] pp=l.split(";",-1);
if(pp.length>0 && pp[0].trim().equalsIgnoreCase(prof)) todasPautas.add(l);
}
}
}
}

}catch(Exception e){
todasPautas = GerenciadorMaterias.carregarResultados();
}

List<String[]> filtradas = new ArrayList<String[]>();
int aprov=0,reprov=0;
for(String linha: todasPautas){
if(linha==null||linha.trim().isEmpty()) continue;
String[] pa=linha.split(";",-1);
if(pa.length<7) continue;
String profL = pa[0].trim();
String aluno = pa[1].trim();
String disc = pa[2].trim();
String cur = pa[3].trim();
String cla = pa[4].trim();
String tur = pa[5].trim();
String nota = pa[6].trim();
String per = periodoParam!=null?periodoParam:"Manhã";

if(!prof.isEmpty() && !profL.equalsIgnoreCase(prof)) continue;
if(cursoParam!=null&&!cursoParam.isEmpty()&&!cur.equalsIgnoreCase(cursoParam)) continue;
if(classeParam!=null&&!classeParam.isEmpty()&&!cla.equals(classeParam)) continue;
if(turmaParam!=null&&!turmaParam.isEmpty()&&!tur.equalsIgnoreCase(turmaParam)) continue;
if(discParam!=null&&!discParam.isEmpty()&&!disc.equalsIgnoreCase(discParam)) continue;

String[] discSep = disc.contains(",")?disc.split(","):new String[]{disc};
String[] curSep = cur.contains(",")?cur.split(","):new String[]{cur};
for(String d1: discSep){
for(String c1: curSep){
filtradas.add(new String[]{aluno,d1.trim(),c1.trim(),cla,tur,per,nota,profL});
try{ double 

n=Double.parseDouble(nota.replace(",",".").trim()); if(n>=10) aprov++; else reprov++; }catch(Exception ex){}
}
}
}
String nomeInstituto = GerenciadorMaterias.getNomeInstituto();
boolean temLogo = GerenciadorMaterias.temLogo();
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8"><title>Pauta - <%= prof %></title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
<link rel="stylesheet" href="zolan-final.css">
<style>
*{margin:0;padding:0;box-sizing:border-box;font-family:Arial}

body{background:#eef2f7;padding:12px;color:#0f172a}
.top-bar{max-width:1350px;margin:0 auto 12px auto;display:flex;gap:8px;flex-wrap:wrap}
.btn{padding:10px 16px;border-radius:10px;border:none;font-weight:800;font-size:12px;cursor:pointer;text-decoration:none;display:inline-flex;gap:6px}
.btn-back{background:#fff;border:1px solid #e2e8f0;color:#0f172a}
.btn-print{background:#0f172a;color:#fff}
.btn-pdf{background:#dc2626;color:#fff}
.card{background:#fff;border-radius:18px;padding:22px;border:1px solid #e2e8f0;box-shadow:0 8px 30px rgba(0,0,0,.06);max-width:1350px;margin:0 auto}
.pauta-header{display:grid;grid-template-columns:140px 1fr 200px;gap:16px;align-items:center;border:2px solid #0f172a;padding:16px;border-radius:12px}
.logo-box{text-align:center;border-right:2px 

dashed #cbd5e1;padding-right:12px}
.logo-box img{max-width:90px;max-height:70px}
.titulo-centro{text-align:center}
.titulo-centro h1{font-size:26px;font-weight:900}
.stats-row{display:flex;justify-content:center;gap:20px;margin:12px 0;background:#f8fafc;border-radius:12px;padding:10px}
.stats-row b{font-size:20px;display:block;text-align:center}
.filtros{background:#f8fafc;border:1px solid #e2e8f0;border-radius:12px;padding:12px;margin:14px 0;display:grid;grid-template-columns:repeat(6,1fr);gap:8px}
@media(max-width:1000px){.pauta-header{grid-template-columns:1fr}.filtros{grid-template-columns:repeat(2,1fr)}}
label{font-size:9px;font-weight:800;text-transform:uppercase;color:#64748b;display:block;margin-bottom:3px}

select{width:100%;padding:9px;border:1.5px solid #e2e8f0;border-radius:8px;font-size:12px}
table{width:100%;border-collapse:collapse;margin-top:10px}
th{background:#0f172a;color:#fff;padding:10px 6px;font-size:10px;text-transform:uppercase}
td{padding:9px 6px;border-bottom:1px solid #eef2f7;font-size:12px}
.badge-curso{background:#e0f2fe;color:#075985;padding:4px 8px;border-radius:999px;font-size:10px;font-weight:700}
.badge-periodo{background:#fef9c3;color:#713f12;padding:4px 8px;border-radius:999px;font-size:10px;font-weight:700}
.badge-aprov{background:#dcfce7;color:#166534;padding:5px 10px;border-radius:999px;font-weight:800;font-size:10px}
.badge-reprov{background:#fee2e2;color:#991b1b;paddi

ng:5px 10px;border-radius:999px;font-weight:800;font-size:10px}
.btn-mini{padding:6px 10px;border-radius:999px;font-size:10px;font-weight:700;border:none;cursor:pointer;text-decoration:none;display:inline-block;margin:1px}
.btn-ver{background:#0ea5e9;color:#fff}
.btn-imp{background:#475569;color:#fff}
.empty{padding:30px;text-align:center;color:#64748b;background:#f8fafc;border-radius:12px;border:1px dashed #cbd5e1}
.assinaturas{display:grid;grid-template-columns:1fr 1fr;gap:40px;margin-top:50px;padding-top:16px;border-top:3px double #0f172a}
.assin{text-align:center;font-size:11px}
@media print{.no-print{display:none !important} body{background:#fff;padding:0} .card{box-shadow:none;border:none}}
</style>
</head>

<body>
<div class="top-bar no-print">
<a class="btn btn-back" href="admin.jsp">Voltar Admin</a>
<button class="btn btn-print" onclick="window.print()">Imprimir Pauta Oficial</button>
<a class="btn btn-pdf" href="verPautaPDF.jsp?prof=<%= prof %>" target="_blank">Exportar PDF</a>
</div>

<div class="card">
<div class="pauta-header">
<div class="logo-box"><% if(temLogo){ %><img src="logo.jsp"><br><% } %><b style="font-size:11px"><%= nomeInstituto %></b></div>
<div class="titulo-centro"><h1>PAUTA DE NOTAS</h1><small>Professor: <b><%= prof.isEmpty()?"TODOS":prof %></b></small>
<div class="stats-row"><div><b><%= 

filtradas.size() %></b><small>Total</small></div><div><b style="color:#059669"><%= aprov %></b><small>Aprov.</small></div><div><b style="color:#dc2626"><%= reprov %></b><small>Reprov.</small></div></div>
</div>
<div style="text-align:right;font-size:11px"><b>Curso:</b> <%= cursoParam!=null?cursoParam:"Todos" %><br><b>Classe:</b> <%= classeParam!=null?classeParam:"-" %> <b>Turma:</b> <%= turmaParam!=null?turmaParam:"-" %></div>
</div>

<form method="get" action="verPautaAdmin.jsp" class="no-print">
<div class="filtros">
<input type="hidden" name="prof" value="<%= prof %>">
<div><label>Curso (1 por 1)</label><select name="curso"><option value="">-- Todos --</

option><% for(String c: setCursos){ %><option value="<%= c %>" <%= c.equalsIgnoreCase(cursoParam)?"selected":"" %>><%= c %></option><% } %></select></div>
<div><label>Disciplina (1 por 1)</label><select name="disciplina"><option value="">-- Todas --</option><% for(String d: setDisc){ %><option value="<%= d %>" <%= d.equalsIgnoreCase(discParam)?"selected":"" %>><%= d %></option><% } %></select></div>
<div><label>Classe</label><select name="classe"><option value="">--</option><option value="10" <%= "10".equals(classeParam)?"selected":"" %>>10</option><option value="11" <%= "11".equals(classeParam)?"selected":"" %>>11</option><option value="12" <%= "12".equals(classeParam)?"selected":"" %>>12</option><option value="13" <%= "13".equals(classeParam)?"selected":"" %>>13</option></select></div>

<div><label>Turma</label><select name="turma"><option value="">--</option><option value="A" <%= "A".equalsIgnoreCase(turmaParam)?"selected":"" %>>A</option><option value="B" <%= "B".equalsIgnoreCase(turmaParam)?"selected":"" %>>B</option><option value="C" <%= "C".equalsIgnoreCase(turmaParam)?"selected":"" %>>C</option><option value="D" <%= "D".equalsIgnoreCase(turmaParam)?"selected":"" %>>D</option></select></div>
<div><label>Periodo</label><select name="periodo"><option value="">--</option><option value="Manhã" <%= "Manhã".equalsIgnoreCase(periodoParam)?"selected":"" %>>Manha</option><option value="Tarde" <%= "Tarde".equalsIgnoreCase(periodoParam)?"selected":"" %>>Tarde</option><option value="Noite" <%= "Noite".equalsIgnoreCase(periodoParam)?"selected":"" %>>Noite</option></select></div>

<div><label>Acao</label><button style="width:100%;background:#0f172a;color:#fff;padding:9px;border-radius:8px;border:none;font-weight:700;cursor:pointer">Filtrar</button></div>
</div>
</form>

<% if(filtradas.isEmpty()){ %>
<div class="empty">Pauta vazia para <b><%= prof.isEmpty()?"todos":prof %></b><br>Verifica se o professor finalizou a prova em <b>finalizar.jsp</b>.</div>
<% } else { %>
<div style="overflow-x:auto">
<table>
<tr><th>No</th><th>Aluno</th><th>Disciplina</th><th>Curso</th><th>Classe</th><th>Turma</th><th>Periodo</th><th>Nota /20</th><th>Estado</th><th class="no-print">Prova do Aluno</th></tr>
<% int n=1; for(String[] pa: filtradas){ String 

aluno=pa[0]; String disc=pa[1]; String cur=pa[2]; String cla=pa[3]; String tur=pa[4]; String per=pa[5]; String nota=pa[6]; String profL=pa[7]; String est=""; try{ double v=Double.parseDouble(nota.replace(",",".").trim()); est=v>=10?"APROVADO":"REPROVADO"; }catch(Exception e){ est=nota; } %>
<tr>
<td><%= n++ %></td>
<td><b><%= aluno %></b></td>
<td><%= disc %></td>
<td><span class="badge-curso"><%= cur %></span></td>
<td style="text-align:center"><b><%= cla %></b></td>
<td style="text-align:center"><%= tur %></td>
<td><span class="badge-periodo"><%= per %></span></td>
<td style="text-align:center"><b><%= nota %></b></td>
<td><span class="<%= 

est.equals("APROVADO")?"badge-aprov":"badge-reprov" %>"><%= est %></span></td>
<td class="no-print"><a class="btn-mini btn-ver" href="verProvaAdmin.jsp?aluno=<%= aluno %>&prof=<%= profL %>&disciplina=<%= disc %>&curso=<%= cur %>&classe=<%= cla %>&turma=<%= tur %>" target="_blank">Ver Prova</a><a class="btn-mini btn-imp" href="verPautaPDF.jsp?aluno=<%= aluno %>&prof=<%= profL %>" target="_blank">Imprimir</a></td>
</tr>
<% } %>
</table>
</div>
<% } %>

<div class="assinaturas"><div class="assin">O Professor<br><br><br><b><%= prof %></b><br>___________________________</div><div class="assin">A Direccao<br><br><br>Carimbo / 

Assinatura<br>___________________________</div></div>
</div>
</body>
</html>  