<%@page import="java.util.TreeSet"%>
<%@page import="java.util.Set"%>
<%@page import="java.util.List"%>
<%@page import="prova_2.GerenciadorAdmin,prova_2.GerenciadorPagamentos"%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
HttpSession s=request.getSession(false);
if(s==null||s.getAttribute("adminLogado")==null&&s.getAttribute("isDev")==null){response.sendRedirect("login.jsp");return;}
GerenciadorAdmin.inicializarSistema();
String msg=(String)s.getAttribute("msg"); if(msg==null) msg=(String)s.getAttribute("msgAdmin");
s.removeAttribute("msg"); s.removeAttribute("msgAdmin");
int totA=GerenciadorAdmin.getTotalAlunos(), totP=GerenciadorAdmin.getTotalProfessores();
boolean logo=GerenciadorAdmin.temLogo();

List<String> profs=GerenciadorAdmin.getProfessores(), alunos=GerenciadorAdmin.getAlunos(), perms=GerenciadorAdmin.carregarPermissoes(), cursos=GerenciadorAdmin.carregarCursos();
String[] epoca=GerenciadorAdmin.getEpoca(); String hoje=java.time.LocalDate.now().toString();
Set<String> discSet=new TreeSet<String>(); for(String d:GerenciadorAdmin.getDisciplinasCadastradas()) if(d!=null&&!d.trim().isEmpty()) discSet.add(d.trim());
for(String cur:cursos){String[] p=cur.split(";",-1); String u=p.length>=5?p[4]:(p.length>=4?p[3]:""); for(String x:u.split(",")) if(!x.trim().isEmpty()) discSet.add(x.trim());}
String[] mesC=GerenciadorPagamentos.getMesACobrar(); java.time.LocalDate hd=java.time.LocalDate.now();
String[] mesE=mesC!=null?mesC:new String[]

{String.valueOf(hd.getMonthValue()),String.valueOf(hd.getYear())};
String[] nomes={"","Jan","Fev","Mar","Abr","Mai","Jun","Jul","Ago","Set","Out","Nov","Dez"};
String fCurso=request.getParameter("filtroCursoPag"); if(fCurso==null) fCurso=cursos.isEmpty()?"Enfermagem":cursos.get(0).split(";")[0].trim();
String fClasse=request.getParameter("filtroClassePag"); if(fClasse==null) fClasse="10";
String fTurma=request.getParameter("filtroTurmaPag"); if(fTurma==null) fTurma="A";
String mesNum=mesE[0], anoNum=mesE.length>1?mesE[1]:"2026"; int mesInt=11; try{mesInt=Integer.parseInt(mesNum);}catch(Exception e){}

%>
<!DOCTYPE html><html><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>🎓 Zolan Admin</title>
<style>*{margin:0;padding:0;box-sizing:border-box;font-family:Arial}body{background:#f1f5f9} .h{background:#0f172a;color:#fff;padding:12px 16px;display:flex;justify-content:space-between;position:sticky;top:0;z-index:9} .h a{background:#1e40af;color:#fff;padding:6px 10px;border-radius:20px;text-decoration:none} .c{background:#fff;border-radius:10px;padding:12px;margin:10px auto;max-width:1250px;border:1px solid #e2e8f0} .c h3{font-size:11px;border-left:3px solid #0ea5e9;padding-left:6px;margin-bottom:6px;text-transform:uppercase} input,select{width:100%;padding:7px;margin:3px 0;border:1px solid #e2e8f0;border-radius:6px;font-size:11px} 

.btn{width:100%;padding:8px;border:none;border-radius:6px;font-weight:700;cursor:pointer;font-size:10px;margin-top:4px} .b{background:#0ea5e9;color:#fff}.g{background:#059669;color:#fff}.r{background:#dc2626;color:#fff}.d{background:#0f172a;color:#fff}.o{background:#ea580c;color:#fff}.t{background:#0d9488;color:#fff} .m{padding:4px 6px;font-size:8px;width:auto;border-radius:20px;margin:1px;display:inline-block} .bdg{background:#e0f2fe;padding:2px 6px;border-radius:20px;font-size:9px;margin:1px;display:inline-flex;gap:3px;border:1px solid #bae6fd} .chk{display:flex;flex-wrap:wrap;gap:3px;border:1px solid #e2e8f0;border-radius:6px;padding:4px;margin:3px 0;background:#f8fafc} .chk label{background:#fff;border:1px solid #e2e8f0;border-radius:20px;padding:3px 

6px;font-size:9px;display:flex;align-items:center} table{width:100%;border-collapse:collapse;font-size:10px;border:1px solid #e2e8f0;border-radius:6px;overflow:hidden} th{background:#0f172a;color:#fff;padding:5px;font-size:8px} td{padding:5px;background:#fff;border-bottom:1px solid #f1f5f9} .msg{background:#dcfce7;padding:6px;border-radius:6px;text-align:center;font-weight:600;margin-bottom:6px} .edit{display:none;border:1px solid #0ea5e9;padding:8px;margin-top:6px;background:#f0f9ff;border-radius:6px} .box{background:#fde9c0;padding:6px;border-radius:6px;font-weight:700;font-size:11px;margin:4px 0} .pago td{background:#e0f2fe!important}</style></head><body>
<div class="h"><h3>🎓 Zolan - Painel Admin Completo</h3><a href="login?tipo=sair">🚪 Sair</a></div>

<div style="max-width:1250px;margin:8px auto;padding:0 8px">
<% if(msg!=null){%><div class="msg">💬 <%=msg%></div><% }%>
<div class="c">👨‍🏫 Prof: <b><%=totP%></b> | 👨‍🎓 Alunos: <b><%=totA%></b> | 🖼️ Logo: <b><%=logo?"SIM ✅":"NAO ❌"%></b> | 🗓️ Época: <b><%=epoca==null?"NÃO DEFINIDA":epoca[0]+" a "+epoca[1]%></b></div>

<div class="c"><h3>📚 Cursos Cadastrados pelo Admin</h3><% for(String cI:cursos){ String[] pc=cI.split(";",-1); String n=pc.length>0?pc[0].trim():"", cl=pc.length>1?pc[1].trim():"", tu=pc.length>2?pc[2].trim():"", pe=pc.length>=5?pc[3].trim():"", di=pc.length>=5?pc[4].trim():(pc.length==4?pc[3].trim():"");%><div style="border:1px solid #e2e8f0;padding:6px;border-radius:6px;margin:4px 0;background:#fafafa"><b>📚 <%=n%></b> - 

Classe: <b style="color:#0ea5e9"><%=cl%></b> Turma: <b style="color:#0ea5e9"><%=tu%></b> Período: <b style="background:#fef3c7;padding:2px 6px;border-radius:20px"><%=pe.isEmpty()?"SEM PERÍODO":pe%></b><br><span style="font-size:9px">📖 Disciplinas:</span><% for(String d:di.split(",")){ if(d.trim().isEmpty()) continue;%><span class="bdg">📖 <%=d.trim()%><form action="admin" method="post" style="display:inline"><input type="hidden" name="tipo" value="remover_do_curso"><input type="hidden" name="nomeCurso" value="<%=n%>"><input type="hidden" name="classeAlvo" value="<%=cl%>"><input type="hidden" name="turmaAlvo" value="<%=tu%>"><input type="hidden" name="periodoAlvo" value="<%=pe%>"><input type="hidden" name="campo" value="disciplina"><input type="hidden" name="valor" value="<%=d.trim()%>"><button 

style="background:red;color:#fff;border:none;border-radius:50%;width:12px;height:12px;font-size:8px">x</button></form></span><% }%></div><% }%></div>

<div class="c"><h3>1. 🗓️ ÉPOCA DE PROVAS</h3><form action="admin" method="post" style="display:flex;gap:4px"><input type="hidden" name="tipo" value="epoca"><input type="date" name="dataInicio" value="<%=epoca!=null?epoca[0]:hoje%>" required><input type="date" name="dataFim" value="<%=epoca!=null?epoca[1]:hoje%>" required><button class="btn b" style="width:auto">💾 Definir Época</button></form>
<% for(String pr:perms){%><div>⭐ <%=pr%> <form action="admin" method="post" style="display:inline"><input type="hidden" name="tipo" value="remover_permissao"><input type="hidden" name="permissao" value="<%=pr%>"><button class="btn r m">❌ 

Remover</button></form></div><% }%>
<form action="admin" method="post" style="display:flex;gap:4px;margin-top:4px"><input type="hidden" name="tipo" value="permissao"><select name="nomeProf"><% for(String p:profs){%><option><%=p.split(";")[0]%></option><% }%></select><input type="date" name="ateData" required><button class="btn o" style="width:auto">🔓 Dar Permissão Extra</button></form></div>

<div class="c"><h3>2. 💰 MÊS A COBRAR + PAGAMENTOS</h3><div class="box">📅 Mês: <%=nomes[mesInt]%> / <%=anoNum%> - Pasta: <%=fCurso%> / <%=fClasse%><%=fTurma%></div>
<form action="admin" method="post" style="display:flex;gap:4px"><input type="hidden" name="tipo" value="mes_cobrar"><select name="mesCobrar"><% for(int m=1;m<=12;m++){%><option value="<%=m%>" 

<%=String.valueOf(m).equals(mesNum)?"selected":""%>><%=m%> - <%=nomes[m]%></option><% }%></select><select name="anoCobrar"><option>2026</option><option>2027</option></select><button class="btn b" style="width:auto">💾 Definir</button></form>
<form action="admin.jsp" method="get" style="display:flex;gap:3px;margin-top:4px"><select name="filtroCursoPag"><% for(String c:cursos){%><option <%=c.split(";")[0].equals(fCurso)?"selected":""%>><%=c.split(";")[0]%></option><% }%></select><select name="filtroClassePag"><option>10</option><option>11</option><option>12</option><option>13</option></select><select name="filtroTurmaPag"><option>A</option><option>B</option><option>C</option><option>D</option></select><button class="btn b" style="width:auto">👁️ Mostrar Alunos</button></form>

<form action="admin" method="post"><input type="hidden" name="tipo" value="salvar_pagamentos"><input type="hidden" name="mesPago" value="<%=mesNum%>"><input type="hidden" name="anoPago" value="<%=anoNum%>"><input type="hidden" name="cursoPago" value="<%=fCurso%>"><input type="hidden" name="classePago" value="<%=fClasse%>"><input type="hidden" name="turmaPago" value="<%=fTurma%>"><div style="margin:4px 0"><input type="checkbox" id="ct" onchange="marcarTodos(this)"> <b>✅ MARCAR TODOS COMO PAGOS</b></div><input type="text" id="buscaPag" placeholder="🔍 Pesquisar Estudante..." onkeyup="filtrarPag()"><div style="max-height:250px;overflow:auto;border:1px solid #e2e8f0;border-radius:6px"><table><tr><th>👨‍🎓 Aluno</th><th>💰 Pagou?</th></tr><% for(String al:alunos){ String[] pa=al.split(";",-1); 

String aN=pa.length>0?pa[0].trim():"", aC=pa.length>1?pa[1].trim():"", aCl=pa.length>2?pa[2].trim():"", aT=pa.length>3?pa[3].trim():""; if(!aC.equalsIgnoreCase(fCurso)||!aCl.equals(fClasse)||!aT.equals(fTurma)) continue; boolean pag=GerenciadorPagamentos.pagouNaTurma(aN,fCurso,fClasse,fTurma);%><tr class="linhaPag <%=pag?"pago":""%>"><td><b><%=aN%></b></td><td style="text-align:center"><input type="checkbox" name="alunosPagos" value="<%=aN%>" <%=pag?"checked":""%>> <span><%=pag?"✅":"🔲"%></span></td></tr><% }%></table></div><button class="btn t" type="submit">💾 Salvar Vistos Desta Turma</button></form></div>

<div class="c"><h3>3. 🔑 PEDIDOS DE RESET DE SENHA</h3><table><% for(String ped:GerenciadorAdmin.carregarPedidosReset()){ String[] pp=ped.split(";");%><tr><td>👤 

<b><%=pp.length>1?pp[1]:pp[0]%></b></td><td><%=pp[0]%></td><td><form action="admin" method="post" style="display:flex;gap:3px"><input type="hidden" name="tipo" value="aprovar_reset"><input type="hidden" name="tipoReset" value="<%=pp[0]%>"><input type="hidden" name="nomeReset" value="<%=pp.length>1?pp[1]:pp[0]%>"><input name="senhaTemp" value="1234"><button class="btn r m">🔄 Resetar 1234</button></form></td></tr><% }%></table></div>

<div class="c"><h3>4. 📚 CADASTRAR CURSO - SEM BUG</h3><form id="formCurso" action="admin" method="post" onsubmit="return juntarCurso()"><input type="hidden" name="tipo" value="cadastrar_curso"><input type="hidden" name="classe"><input type="hidden" name="turma"><input type="hidden" name="periodo"><input name="nomeCurso" 

placeholder="📚 Ex: Enfermagem" required><input name="disciplina" placeholder="📖 Ex: Anatomia" required><div class="chk"><label><input type="checkbox" name="curso_classe" value="10">10</label><label><input type="checkbox" name="curso_classe" value="11">11</label><label><input type="checkbox" name="curso_classe" value="12">12</label><label><input type="checkbox" name="curso_classe" value="13">13</label></div><div class="chk"><label><input type="checkbox" name="curso_turma" value="A">A</label><label><input type="checkbox" name="curso_turma" value="B">B</label><label><input type="checkbox" name="curso_turma" value="C">C</label><label><input type="checkbox" name="curso_turma" value="D">D</label></div><div class="chk"><label><input type="checkbox" name="curso_periodo" value="Manhã">🌅 

Manhã</label><label><input type="checkbox" name="curso_periodo" value="Tarde">🌇 Tarde</label><label><input type="checkbox" name="curso_periodo" value="Noite">🌙 Noite</label></div><button class="btn g" type="submit">➕ Cadastrar Curso</button></form></div>

<div class="c"><h3>5. 👨‍🏫 CADASTRAR PROFESSOR</h3><form action="admin" method="post" onsubmit="return juntarMulti(this,'novo')"><input type="hidden" name="tipo" value="cadastrar_prof"><input type="hidden" name="curso"><input type="hidden" name="disciplina"><input type="hidden" name="classe"><input type="hidden" name="turma"><input type="hidden" name="periodo"><input name="nomeProf" placeholder="👨‍🏫 Nome" required><div class="chk"><% for(String c:cursos){%><label><input type="checkbox" 

name="novo_curso" value="<%=c.split(";")[0]%>">📚 <%=c.split(";")[0]%></label><% }%></div><div class="chk"><% for(String d:discSet){%><label><input type="checkbox" name="novo_disciplina" value="<%=d%>">📖 <%=d%></label><% }%></div><div class="chk"><label><input type="checkbox" name="novo_classe" value="10">10</label><label><input type="checkbox" name="novo_classe" value="11">11</label><label><input type="checkbox" name="novo_classe" value="12">12</label><label><input type="checkbox" name="novo_classe" value="13">13</label></div><div class="chk"><label><input type="checkbox" name="novo_turma" value="A">A</label><label><input type="checkbox" name="novo_turma" value="B">B</label><label><input type="checkbox" name="novo_turma" value="C">C</label><label><input 

type="checkbox" name="novo_turma" value="D">D</label></div><div class="chk"><label><input type="checkbox" name="novo_periodo" value="Manhã">🌅 Manhã</label><label><input type="checkbox" name="novo_periodo" value="Tarde">🌇 Tarde</label><label><input type="checkbox" name="novo_periodo" value="Noite">🌙 Noite</label></div><button class="btn g">➕ Cadastrar Professor Agrupado</button></form></div>

<div class="c"><h3>6. 🏛️ LOGO DO INSTITUTO</h3><form action="admin" method="post" enctype="multipart/form-data"><input type="hidden" name="tipo" value="uploadLogo"><input type="text" name="nomeInstituto" value="<%=GerenciadorAdmin.getNomeInstituto()%>" required><input type="file" name="logo" accept="image/*" required><button class="btn g">💾 Guardar Logo</button></form></div>


<div class="c"><h3>7. 👨‍🏫 PROFESSORES (<%=profs.size()%>)</h3><input type="text" id="buscaProf" placeholder="🔍 Pesquisar Professor..." onkeyup="filtrarProf()"><div style="overflow:auto"><table id="tabelaProf"><tr><th>👨‍🏫 Nome</th><th>📚 Curso/Disc</th><th>⚙️ Ações</th></tr><% for(int i=0;i<profs.size();i++){ String p=profs.get(i); String[] pp=p.split(";",-1); String n=pp.length>0?pp[0].trim():"", cu=pp.length>1?pp[1].trim():"", di=pp.length>2?pp[2].trim():"", cl=pp.length>3?pp[3].trim():"", tu=pp.length>4?pp[4].trim():"", pe=pp.length>5?pp[5].trim():"Manhã", se=pp.length>6?pp[6].trim():"1234";%><tr class="linhaProf"><td><b><%=n%></b><br><small>🔑 <%=se%></small></td><td>📚 <%=cu%><br>📖 <%=di%><br><%=cl%>|<%=tu%> <%=pe%></td><td><button class="btn b m" onclick="document.getElementById('ep<%=i%>').

style.display='block'">✏️ Editar</button><form action="admin" method="post" style="display:inline"><input type="hidden" name="tipo" value="eliminar_prof"><input type="hidden" name="profCompleto" value="<%=p%>"><button class="btn r m">🗑️ Eliminar</button></form><div id="ep<%=i%>" class="edit"><form action="admin" method="post"><input type="hidden" name="tipo" value="editar_prof"><input type="hidden" name="profAntigo" value="<%=n%>"><input name="nomeProf" value="<%=n%>" required><input name="curso" value="<%=cu%>"><input name="disciplina" value="<%=di%>"><input name="classe" value="<%=cl%>"><input name="turma" value="<%=tu%>"><input name="periodo" value="<%=pe%>"><input name="novaSenha" value="<%=se%>"><button class="btn g">💾 Guardar</button></form></div></td></tr><% }%></table></div></div>

<div class="c"><h3>8. 👨‍🎓 ALUNOS (<%=alunos.size()%>)</h3><input type="text" id="buscaAluno" placeholder="🔍 Pesquisar Estudante..." onkeyup="filtrarAluno()"><div style="overflow:auto"><table id="tabelaAluno"><tr><th>👨‍🎓 Nome</th><th>📚 Curso</th><th>⚙️ Ações</th></tr><% for(int j=0;j<alunos.size();j++){ String a=alunos.get(j); String[] pa=a.split(";",-1); String aN=pa.length>0?pa[0].trim():"", aC=pa.length>1?pa[1].trim():"", aCl=pa.length>2?pa[2].trim():"", aT=pa.length>3?pa[3].trim():"", aS=pa.length>4?pa[4].trim():"1234", aP=pa.length>5?pa[5].trim():"Manhã";%><tr class="linhaAluno"><td><b><%=aN%></b><br><small>🔑 <%=aS%></small></td><td>📚 <%=aC%> <%=aCl%><%=aT%> ⏰ <%=aP%></td><td><button class="btn b m" onclick="document.getElementById('ea<%=j%>').style.display='block'">✏️ Editar</button><form action="admin" method="post" 

style="display:inline"><input type="hidden" name="tipo" value="eliminar_aluno"><input type="hidden" name="alunoCompleto" value="<%=a%>"><button class="btn r m">🗑️ Eliminar</button></form><div id="ea<%=j%>" class="edit"><form action="admin" method="post"><input type="hidden" name="tipo" value="editar_aluno"><input type="hidden" name="alunoAntigo" value="<%=aN%>"><input name="nomeAluno" value="<%=aN%>" required><select name="curso"><% for(String c:cursos){%><option <%=c.split(";")[0].equalsIgnoreCase(aC)?"selected":""%>><%=c.split(";")[0]%></option><% }%></select><select name="classe"><option <%=aCl.equals("10")?"selected":""%>>10</option><option <%=aCl.equals("11")?"selected":""%>>11</option><option <%=aCl.equals("12")?"selected":""%>>12</

option><option <%=aCl.equals("13")?"selected":""%>>13</option></select><select name="turma"><option <%=aT.equals("A")?"selected":""%>>A</option><option <%=aT.equals("B")?"selected":""%>>B</option><option <%=aT.equals("C")?"selected":""%>>C</option><option <%=aT.equals("D")?"selected":""%>>D</option></select><select name="periodo"><option <%=aP.equals("Manhã")?"selected":""%>>🌅 Manhã</option><option <%=aP.equals("Tarde")?"selected":""%>>🌇 Tarde</option><option <%=aP.equals("Noite")?"selected":""%>>🌙 Noite</option></select><input name="novaSenha" value="<%=aS%>"><button class="btn g">💾 Guardar</button></form></div></td></tr><% }%></table></div></div>

</div>
<script>
function juntarMulti(f,p){var c=["curso","disciplina","classe","turma","periodo"];for(var k=0;k<c.length;k++){var n=c[k];var ch=f.querySelectorAll("input[name='"+p+"_"+n+"']:checked");var v=[];for(var q=0;q<ch.length;q++) v.push(ch[q].value);if(f.elements[n]) f.elements[n].value=v.join(", ");}return true;}
function juntarCurso(){var f=document.getElementById("formCurso");var c=f.querySelectorAll("input[name='curso_classe']:checked"),t=f.querySelectorAll("input[name='curso_turma']:checked"),p=f.querySelectorAll("input[name='curso_periodo']:checked");var vc=[],vt=[],vp=[];for(var i=0;i<c.length;i++) vc.push(c[i].value);for(var i=0;i<t.length;i++) vt.push(t[i].value);for(var i=0;i<p.length;i++) vp.push(p[i].value);if(vc.length0||vt.length0||vp.length0){alert("⚠️ Escolhe Classe, Turma e Periodo");return false;}f.elements['classe'].value=vc.join(", ");f.elements['turma'].value=vt.join(", ");f.elements['periodo'].value=vp.join(", ");return true;}
function filtrarProf(){var t=document.getElementById('buscaProf').value.toLowerCase();var ls=document.querySelectorAll('#tabelaProf tr.linhaProf');for(var i=0;i<ls.length;i++) ls[i].style.display=ls[i].innerText.toLowerCase().indexOf(t)-1?'none':'';}
function filtrarAluno(){var t=document.getElementById('buscaAluno').value.toLowerCase();var ls=document.querySelectorAll('#tabelaAluno tr.linhaAluno');for(var i=0;i<ls.length;i++) ls[i].style.display=ls[i].innerText.toLowerCase().indexOf(t)-1?'none':'';}
function filtrarPag(){var t=document.getElementById('buscaPag').value.toLowerCase();var ls=document.querySelectorAll('.linhaPag');for(var

 i=0;i<ls.length;i++) ls[i].style.display=ls[i].innerText.toLowerCase().indexOf(t)-1?'none':'';}
function marcarTodos(chk){var l=document.querySelectorAll('input[name="alunosPagos"]');for(var i=0;i<l.length;i++) l[i].checked=chk.checked;}
</script>
</body></html>
