
<%@page import="prova_2.Aluno"%>
<%@page import="prova_2.GerenciadorLogin"%>
<%@page import="prova_2.GerenciadorArquivo"%>
<%@page import="java.time.LocalDate"%>
<%@page import="java.time.LocalTime"%>
<%@page import="java.time.LocalDateTime"%>
<%@page import="java.io.FileReader"%>
<%@page import="java.io.BufferedReader"%>
<%@page import="java.io.File"%>
<%@page import="java.util.HashSet"%>
<%@page import="prova_2.GerenciadorPagamentos"%>
<%@page import="prova_2.GerenciadorFazerProva"%>
<%@page import="java.util.List"%>
<%@page import="prova_2.UtilProfessor"%>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ page import="java.time.format.*"%>
<%

String aluno = (String) session.getAttribute("alunoLogado");
if(aluno==null) aluno=(String) session.getAttribute("aluno");
if(aluno==null) aluno=(String) session.getAttribute("aluno_nome");
if(aluno==null) aluno=(String) session.getAttribute("nome");
if(aluno==null){ response.sendRedirect("login.jsp?erro=seguranca"); return; }

String[] dados = GerenciadorLogin.getDadosAluno(aluno);
if(dados==null){
try{ dados = Aluno.getDadosAluno(aluno); }catch(Exception e){}
}
if(dados==null){
response.sendRedirect("index.jsp"); return;
}
String curso=dados[1], classe=dados[2],

turmaLetra=UtilProfessor.getLetraTurma(dados[3]+" "+dados[4]), turmaCompleta=dados[3]+" "+dados[4];
List<Object[]> provas = UtilProfessor.listarProvasParaAluno(curso,classe,turmaCompleta);
String[] epocaGeral = GerenciadorFazerProva.getEpoca();
String epocaInicio = epocaGeral!=null && epocaGeral.length>0 && epocaGeral[0]!=null ? epocaGeral[0].trim() : "";
String epocaFim = epocaGeral!=null && epocaGeral.length>1 && epocaGeral[1]!=null ? epocaGeral[1].trim() : "";
boolean epocaDefinida = !epocaInicio.isEmpty() && !epocaFim.isEmpty() && !epocaInicio.equalsIgnoreCase("Não definida") && !epocaFim.equalsIgnoreCase("Não definida");
String[] mesCobrarArr = GerenciadorPagamentos.getMesACobrar();
String mesNum = mesCobrarArr!=null && 

mesCobrarArr.length>0 ? mesCobrarArr[0] : "";
String anoNum = mesCobrarArr!=null && mesCobrarArr.length>1 ? mesCobrarArr[1] : "";
String[] nomesMeses = {"","Jan","Fev","Mar","Abr","Mai","Jun","Jul","Ago","Set","Out","Nov","Dez"};
int mesInt=0;
try{mesInt=Integer.parseInt(mesNum);}catch(Exception e){}
String mesNome = mesInt>=1 && mesInt<=12 ? nomesMeses[mesInt] : mesNum;
boolean emAtraso=false;
if(!aluno.toLowerCase().equals("aluno teste") && !GerenciadorPagamentos.pagouMesACobrar(aluno)) emAtraso=true;
HashSet<String> vistos = new HashSet<String>();
int pendentes=0;
for(Object[] pr2: provas){
String cam2 = (String)pr2[4];
if(cam2==null) continue;

String nome2 = new File(cam2).getName();
if(vistos.contains(nome2)) continue;
try{ if(!GerenciadorFazerProva.alunojaFezEssaProva(aluno, cam2)) pendentes++; }catch(Exception e){ pendentes++; }
}
vistos.clear();
%>
<!DOCTYPE html>
<html><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Minhas Provas</title><style>body{margin:0;font-family:Arial;background:#eef2ff;padding:12px}.main{max-width:860px;margin:0 auto}.header{background:#0f172a;color:#fff;padding:16px;border-radius:12px;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px}.card{background:#fff;border-radius:12px;padding:16px;margin-top:12px;box-

shadow:0 2px 8px #0001}.badge{padding:5px 12px;border-radius:20px;font-size:11px;font-weight:900;color:#fff;display:inline-block}.perdeu{border-left:6px solid #dc2626;background:#fff5f5}.futuro{border-left:6px solid #f59e0b;background:#fffbeb}.hoje{border-left:6px solid #16a34a;background:#f0fdf4}.bloq{border-left:6px solid #64748b;background:#f8fafc}.salaCheia{border-left:6px solid #dc2626;background:#fff1f2;border:2px solid #fca5a5}.profBox{background:#f1f5f9;border:1px solid #cbd5e1;padding:10px;border-radius:8px;margin-top:10px;line-height:1.7;font-size:13px}.epocaBox{background:#1e3a8a;color:#fff;padding:14px;border-radius:10px;margin-top:12px}.epocaExtra{background:#065f46;color:#fff;padding:14px;border-radius:10px;margin-top:12px;border:2px solid #10b981}.btnAcao{padding:14px 28px;border-

radius:10px;text-decoration:none;font-weight:900;display:inline-block;color:#fff}</style></head><body>
<div class="main">
<div class="header">
<div><b style="font-size:16px"><%=aluno%></b><br><span style="font-size:12px;color:#cbd5e1"><%=curso%> | <%=classe%>ª | <%=turmaCompleta%></span></div>
<div style="text-align:right"><span style="font-size:11px;color:#cbd5e1">Mês cobrado</span><br><span style="font-size:13px;color:#fbbf24;font-weight:900"><%=mesNome%>/<%=anoNum%></span><br><span style="font-size:11px;color:#cbd5e1">Provas: <%=pendentes%></span> <% if(emAtraso){ %><span class="badge" style="background:#dc2626">ATRASO</span><% } else { %><span class="badge" 

style="background:#16a34a">PAGO</span><% } %></div></div>
<% if(epocaDefinida){ %><div class="epocaBox"><div style="font-size:11px;color:#bfdbfe;letter-spacing:1px">ÉPOCA DEFINIDA PELA ÁREA PEDAGÓGICA</div><div style="font-size:18px;font-weight:900;margin-top:6px">📅De: <%=epocaInicio%> Até: <%=epocaFim%></div><div style="font-size:11px;color:#93c5fd;margin-top:4px">Todas as provas devem ser feitas neste período.</div></div><% } else { %><div class="epocaExtra"><div style="font-size:11px;color:#a7f3d0;letter-spacing:1px">ÁREA PEDAGÓGICA - AUTORIZAÇÃO ESPECIAL</div><div style="font-size:18px;font-weight:900;margin-top:6px">✅Tempo Extra - Autorizado pela Área Pedagógica</div><div style="font-size:11px;color:#6ee7b7;margin-top:4px">Este 

professor recebeu tempo extra para marcar prova fora da época geral.</div></div><% } %>
<% if(emAtraso){ %><div style="background:#fee2e2;border:2px solid #dc2626;color:#991b1b;padding:12px;border-radius:10px;margin-top:12px;font-size:13px;line-height:1.6">⛔Atraso <%=mesNome%>/<%=anoNum%> - Tem <b><%=pendentes%> prova(s)</b> elaboradas pelos professores na época <%=epocaDefinida?epocaInicio+" a "+epocaFim:"de tempo extra"%>. Se perder, paga taxa na secretaria.</div><% } %>
<h3 style="margin:16px 0 8px">📚Provas marcadas pelos Professores</h3>
<%
for(Object[] pr: provas){
String disc=(String)pr[1]; if(disc==null) disc="Prova";String caminho=(String)pr[4]; if(caminho==null) continue;
File fDup = new File(caminho);
String nomeArq = fDup.getName();

if(vistos.contains(nomeArq)) continue;vistos.add(nomeArq);
try{ if(GerenciadorFazerProva.alunojaFezEssaProva(aluno, caminho)) continue; }catch(Exception e){}
String val=UtilProfessor.validarAcessoProva(caminho,curso,classe,turmaLetra,"");
String[] sp=val.split("\\|");
String dataProf=sp.length>1?sp[1]:"", horaProf=sp.length>2?sp[2]:"", tempo=sp.length>3?sp[3]:"30";
String capStr=sp.length>4?sp[4]:"40";
int capacidade=40; int fazendo=0;
try{ capacidade=Integer.parseInt(capStr.replaceAll("[^0-9]","")); }catch(Exception e){}
try{ if(sp.length>5) fazendo=Integer.parseInt(sp[5].replaceAll("[^0-9]","")); else fazendo=UtilProfessor.qtdAlunosFazendoProva(caminho, nomeArq); }catch(Exception e){ 

fazendo=UtilProfessor.qtdAlunosFazendoProva(caminho, nomeArq); }
if(capacidade==40){
try{
java.nio.file.Path pp = java.nio.file.Paths.get(caminho);
if(java.nio.file.Files.exists(pp)){
for(String ll: java.nio.file.Files.readAllLines(pp)){
if(ll.startsWith("CAPACIDADE=")) capacidade=Integer.parseInt(ll.substring(11).replaceAll("[^0-9]",""));
if(ll.startsWith("TEMPO=")) tempo=ll.substring(6).replaceAll("[^0-9]","");}
}
}catch(Exception e){}
}
if(dataProf==null || dataProf.trim().isEmpty() || horaProf==null || horaProf.trim().isEmpty()){
try{BufferedReader br = new BufferedReader(new FileReader(fDup));String l;
while((l=br.readLine())!=null){

if(l.startsWith("DATA=")) dataProf=l.substring(5).trim();
if(l.startsWith("HORA=")) horaProf=l.substring(5).trim();
if(l.startsWith("TEMPO=")) tempo=l.substring(6).trim();
if(l.startsWith("CAPACIDADE=")) capacidade=Integer.parseInt(l.substring(11).replaceAll("[^0-9]",""));}
br.close();}catch(Exception e){}
}
String dataFimCalc=dataProf, horaFimCalc=horaProf;
try{
LocalDate d = LocalDate.parse(dataProf);
LocalTime h = LocalTime.parse(horaProf);
LocalDateTime ini = LocalDateTime.of(d,h);
LocalDateTime fim = ini.plusMinutes(Integer.parseInt(tempo.replaceAll("[^0-9]","")));
horaFimCalc = 

fim.format(DateTimeFormatter.ofPattern("HH:mm"));
dataFimCalc = fim.toLocalDate().toString();
}catch(Exception e){ horaFimCalc=horaProf+" + "+tempo+"min"; }
if(emAtraso){%><div class="card bloq"><span class="badge" style="background:#64748b">BLOQUEADA - <%=mesNome%>/<%=anoNum%></span><div style="font-size:17px;font-weight:900;margin:10px 0"><%=disc%></div><div class="profBox"><% if(epocaDefinida){ %><b>Época definida pela Área Pedagógica:</b> <%=epocaInicio%> a <%=epocaFim%><br><% } else { %><b>Autorização:</b> Tempo Extra - Autorizado pela Área Pedagógica<br><% } %><b>Data marcada pelo Professor:</b><br>➡️De: <b><%=dataProf%> às <%=horaProf%></b><br>➡️Até: <b><%=dataFimCalc%> às <%=horaFimCalc%></b> - <%=tempo%> min | 🚪Cap: 

<%=capacidade%></div></div><% } else {
if(val.startsWith("AVISO_PASSOU")){
%><div class="card perdeu"><span class="badge" style="background:#991b1b">PERDEU</span><div style="font-size:17px;font-weight:900;margin:10px 0;color:#991b1b"><%=disc%></div><div class="profBox"><% if(epocaDefinida){ %><b>Época definida pela Área Pedagógica:</b> <%=epocaInicio%> a <%=epocaFim%><br><% } else { %><b>Autorização:</b> Tempo Extra - Autorizado pela Área Pedagógica<br><% } %><b>Data do Professor:</b> De <b><%=dataProf%> às <%=horaProf%></b> Até <b><%=dataFimCalc%> às <%=horaFimCalc%></b> - <%=tempo%> min | 🚪<%=capacidade%><br><span style="color:#dc2626;font-weight:bold">Perdeu - Paga taxa na secretaria.</span></div></div><% } else if(val.startsWith("AVISO_SALA_CHEIA")){ 

%><div class="card salaCheia"><span class="badge" style="background:#dc2626">⛔SALA CHEIA - <%=fazendo%>/<%=capacidade%></span><div style="font-size:17px;font-weight:900;margin:10px 0;color:#991b1b"><%=disc%> - SALA LOTADA</div><div class="profBox"><b>Capacidade definida pelo professor:</b> <%=capacidade%> alunos ao mesmo tempo<br><b>Agora fazendo:</b> <%=fazendo%>/<%=capacidade%><br><b>Data:</b> De <b><%=dataProf%> às <%=horaProf%></b> Até <b><%=dataFimCalc%> às <%=horaFimCalc%></b> - <%=tempo%> min<br><span style="color:#991b1b;font-weight:900">Aguarde 1 aluno terminar - quando terminar libera vaga automaticamente. Página atualiza sozinha a cada 10s.</span></div></div><% } else if(val.startsWith("AVISO_FUTURO")){ %><div class="card futuro"><span class="badge" style="background:#d97706">AGENDADA PELO PROFESSOR</span><div style="font-

size:17px;font-weight:900;margin:10px 0;color:#92400e"><%=disc%></div><div class="profBox"><% if(epocaDefinida){ %><b>Época definida pela Área Pedagógica:</b> <%=epocaInicio%> a <%=epocaFim%><br><% } else { %><b>Autorização:</b> Tempo Extra - Autorizado pela Área Pedagógica<br><% } %><b>Data marcada pelo Professor:</b> De <b><%=dataProf%> às <%=horaProf%></b> Até <b><%=dataFimCalc%> às <%=horaFimCalc%></b> - <%=tempo%> min | 🚪Cap: <%=capacidade%> (<%=fazendo%>/<%=capacidade%>)<br><b>Falta:</b> <span class="countdown" data-data="<%=dataProf%>" data-hora="<%=horaProf%>">--</span><br><small>Libera 10 minutos antes</small></div></div><% } else { %><div class="card hoje"><span class="badge" style="background:#16a34a">PODE FAZER AGORA - <%=tempo%>min - <%=fazendo%>/<%=capacidade%></span><div style="font-

size:18px;font-weight:900;margin:10px 0;color:#166534"><%=disc%></div><div class="profBox"><% if(epocaDefinida){ %><b>Época definida pela Área Pedagógica:</b> <%=epocaInicio%> a <%=epocaFim%><br><% } else { %><b>Autorização:</b> Tempo Extra - Autorizado pela Área Pedagógica<br><% } %><b>Data marcada pelo Professor:</b> De <b><%=dataProf%> às <%=horaProf%></b> Até <b><%=dataFimCalc%> às <%=horaFimCalc%></b> - <%=tempo%> min | 🚪Capacidade: <%=capacidade%> - Vaga: <%=fazendo+1%>/<%=capacidade%></div><a href="registrarFraude.jsp?caminho=<%=java.net.URLEncoder.encode(caminho,"UTF-8")%>" style="background:#16a34a;color:#fff;padding:13px 22px;border-radius:8px;text-decoration:none;font-weight:900;display:inline-block;margin-top:10px">▶Entrar na prova (<%=tempo%> min)</a></div><% } } }

if(pendentes==0){
%><div style="background:#fff;padding:30px;border-radius:12px;text-align:center;margin-top:12px;color:#64748b"><div style="font-size:40px">✅</div><div style="font-size:16px;font-weight:900;margin-top:10px;color:#166534">Nenhuma prova pendente</div><div style="font-size:13px;margin-top:6px">Você já fez todas as provas marcadas. Quando o professor marcar nova, aparece aqui.</div></div><% } %>
<div style="text-align:center;margin-top:28px;display:flex;gap:10px;justify-content:center;flex-wrap:wrap;padding-bottom:40px">
<a href="index.jsp" class="btnAcao" style="background:#0f172a">⬅Voltar ao Início</a>
<a href="aluno.jsp" class="btnAcao" style="background:#1e40af">🔄Atualizar</a>

<a href="login.jsp?tipo=sair" class="btnAcao" style="background:#dc2626">🚪Sair</a>
</div>
</div>
<script>
function atualiza(){
var lista = document.querySelectorAll('.countdown');
for(var i=0; i<lista.length; i++){
try{
var el = lista[i];
var d = el.getAttribute('data-data');
var h = el.getAttribute('data-hora');
if(!d || !h) continue;
var alvo = new Date(d + 'T' + h + ':00');
var diff = alvo - new Date();
if(diff <= 0){ location.reload(); return; }
var hh = Math.floor(diff/3600000);
var mm = Math.floor((diff%3600000)/60000);
var ss = Math.floor((diff%60000)/1000);
el.innerText = hh + 'h ' + mm + 'm ' + ss + 's';

}catch(e){}}
}
if(document.querySelector('.salaCheia')){
setTimeout(function(){ location.reload(); }, 10000);
}
setInterval(atualiza,1000);
atualiza();
</script></body>
</html>
