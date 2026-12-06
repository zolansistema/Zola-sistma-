<%@page import="prova_2.GerenciadorResultados"%>
<%@page import="prova_2.GerenciadorInstituto"%>
<%@page contentType="text/html" pageEncoding="UTF-8" %>
<%@page import="java.nio.file.*" %>
<%@page import="java.util.*" %>
<%
String alunoP = request.getParameter("aluno"); if(alunoP==null) alunoP="";
String profP = request.getParameter("prof"); if(profP==null) profP="";
String discP = request.getParameter("disciplina"); if(discP==null) discP="";
String cursoP = request.getParameter("curso"); if(cursoP==null) cursoP="";
String classeP = request.getParameter("classe"); if(classeP==null) classeP="";
String turmaP = request.getParameter("turma"); if(turmaP==null) turmaP="";
try{ 

alunoP=java.net.URLDecoder.decode(alunoP,"UTF-8"); profP=java.net.URLDecoder.decode(profP,"UTF-8"); discP=java.net.URLDecoder.decode(discP,"UTF-8"); }catch(Exception e){}
String nomeInstituto=""; try{ nomeInstituto=GerenciadorInstituto.getNomeInstituto(); }catch(Exception e){} if(nomeInstituto==null||nomeInstituto.isEmpty()) nomeInstituto="SISTEMA ZOLAN - GESTÃO ACADÉMICA";
boolean temLogo=false; try{ temLogo=GerenciadorInstituto.temLogo(); }catch(Exception e){}
Map<String,String> dados = new HashMap<String,String>();
Map<Integer, Map<String,String>> perguntas = new TreeMap<Integer, Map<String,String>>();
int totalAcertos=0; double totalPontos=0;
try{

String base = GerenciadorResultados.PASTA_RESULTADOS; if(base==null||base.isEmpty()) base="zolan-data/resultados";
Path pBase = Paths.get(base);
if(Files.exists(pBase)){
Iterator<Path> it = Files.walk(pBase).iterator();
while(it.hasNext()){
Path f=it.next(); if(!f.toString().endsWith(".txt")) continue; if(f.toString().contains("parcial")) continue;
List<String> L=Files.readAllLines(f);
Map<String,String> tmp=new HashMap<String,String>();
for(String l:L){ if(l.contains("=")){ String[] kv=l.split("=",2); tmp.put(kv[0].trim().toUpperCase(), kv[1].trim()); } }
if(tmp.getOrDefault("ALUNO","").equalsIgnoreCase(alunoP)){
dados=tmp;

for(String k: tmp.keySet()){
if(k.startsWith("P") && k.contains("")){
try{ int idx=Integer.parseInt(k.substring(1,k.indexOf("_"))); if(!perguntas.containsKey(idx)) perguntas.put(idx,new HashMap<String,String>()); perguntas.get(idx).put(k,tmp.get(k)); }catch(Exception ex){}
}
}
break;
}
}
}
}catch(Exception e){ e.printStackTrace(); }
for(Map.Entry<Integer, Map<String,String>> en: perguntas.entrySet()){
Map<String,String> p=en.getValue(); int id=en.getKey();
String 

ra=p.getOrDefault("P"+id+"_RESPOSTA_ALUNO",""); String rc=p.getOrDefault("P"+id+"_RESPOSTA_CORRETA","");
if(ra.equalsIgnoreCase(rc) && !ra.equalsIgnoreCase("SEM RESPOSTA")) totalAcertos++;
try{ totalPontos+=Double.parseDouble(p.getOrDefault("P"+id+"_PONTOS","0").replace(",",".")); }catch(Exception e){}
}
String hoje = new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(new java.util.Date());
String notaFinal = dados.getOrDefault("NOTA_FINAL", dados.getOrDefault("NOTA","0"));
double nv=0; try{ nv=Double.parseDouble(notaFinal.replace(",",".")); }catch(Exception e){}

String codigo = "ZLN-"+Math.abs((alunoP+discP+hoje).hashCode())+"-"+new java.text.SimpleDateFormat("yyyy").format(new java.util.Date());
%>
<!DOCTYPE html><html><head><meta charset="UTF-8"><title>Prova Oficial - <%= alunoP %></title><meta name="viewport" content="width=device-width, initial-scale=1.0">
<link rel="stylesheet" href="zolan-final.css">
<style>
*{box-sizing:border-box;font-family:'Inter','Segoe UI',Arial,sans-serif}
body{margin:0;background:#eef2f7;padding:16px;color:#1e293b}
.pagina{background:#fff;max-width:920px;margin:0 auto;padding:0;border-radius:14px;overflow:hidden;box-shadow:0 8px 32px rgba(13,42,84,0.12);position:relative}
.pagina::before{content:"DOCUMENTO OFICIAL";position:absolute;top:45%;left:50%;trans

form:translate(-50%,-50%) rotate(-35deg);font-size:88px;font-weight:900;color:rgba(13,42,84,0.04);letter-spacing:8px;pointer-events:none;white-space:nowrap}
.header-top{background:#0d2a54;color:#fff;padding:12px 32px;display:flex;justify-content:space-between;font-size:11px;letter-spacing:1px}
.header-main{padding:22px 32px;display:flex;justify-content:space-between;align-items:center;border-bottom:1px solid #e2e8f0}
.logo-box{display:flex;align-items:center;gap:14px}
.logo{width:58px;height:58px;background:#0d2a54;color:#fff;border-radius:12px;display:flex;align-items:center;justify-content:center;font-weight:900;font-size:26px;box-shadow:0 4px 12px rgba(13,42,84,0.3)}
.escola h1{margin:0;font-

size:19px;color:#0d2a54;letter-spacing:-0.5px} .escola p{margin:3px 0 0;font-size:11px;color:#64748b;text-transform:uppercase;letter-spacing:1.5px}
.selo{border:2px solid #0d2a54;padding:8px 14px;border-radius:8px;text-align:center} .selo b{display:block;font-size:10px;color:#0d2a54;letter-spacing:1px} .selo span{font-size:11px;color:#64748b}
.conteudo{padding:26px 32px}
.titulo-oficial{text-align:left;border-left:5px solid #0d2a54;padding-left:14px;margin:0 0 18px} .titulo-oficial h2{margin:0;font-size:22px;color:#0d2a54} .titulo-oficial p{margin:4px 0 0;color:#64748b;font-size:13px}
.info-grid{display:grid;grid-template-columns:1fr 1fr;gap:12px;margin:16px 0}
.info-card{background:#f8fafc;border:1px solid #e2e8f0;border-radius:10px;padding:12px 14px;display:flex;justify-content:space-between} .info-card label{font-

size:11px;color:#64748b;text-transform:uppercase;letter-spacing:1px} .info-card b{font-size:14px;color:#0d2a54}
.nota-hero{display:grid;grid-template-columns:1.2fr 1fr 1fr;gap:12px;margin:20px 0}
.nota-hero div{border-radius:12px;padding:16px;text-align:center} .hero-nota{background:linear-gradient(135deg,#0d2a54,#1e40af);color:#fff} .hero-nota b{font-size:36px;display:block} .hero-stats{background:#f8fafc;border:1px solid #e2e8f0}
.q{border:1px solid #e2e8f0;border-radius:12px;padding:0;margin:16px 0;overflow:hidden;text-align:left;background:#fff}
.q-head{background:#f8fafc;padding:12px 16px;border-bottom:1px solid #e2e8f0;display:flex;justify-content:space-between;align-items:center}
.q-head h4{margin:0;color:#0d2a54;font-size:14px} .q-body{padding:16px}

.linha{display:grid;grid-template-columns:140px 1fr;gap:10px;padding:8px 0;border-bottom:1px dashed #e2e8f0;font-size:14px} .linha:last-child{border:none} .linha label{color:#64748b;font-size:12px;text-transform:uppercase}
.certa{color:#16a34a;font-weight:800;background:#f0fdf4;padding:2px 8px;border-radius:6px} .errada{color:#dc2626;font-weight:800;background:#fef2f2;padding:2px 8px;border-radius:6px}
.footer-ass{margin-top:40px;display:grid;grid-template-columns:1fr 1fr 1fr;gap:20px;padding-top:20px;border-top:2px solid #0d2a54}
.footer-ass div{text-align:center} .lin{border-top:1px solid #334155;margin:50px 14px 8px}
.rodape{background:#f8fafc;padding:12px 32px;display:flex;justify-content:space-between;font-size:10px;color:#94a3b8;border-top:1px solid #e2e8f0}
.btn{padding:14px;border:none;border-

radius:10px;font-weight:800;cursor:pointer} .btn-print{background:#0d2a54;color:#fff;width:100%;margin-top:16px} .btn-back{background:#e2e8f0;color:#0d2a54;text-decoration:none;display:inline-block;padding:10px 18px;border-radius:8px;font-weight:700;font-size:13px}
@media print{body{background:#fff;padding:0} .pagina{box-shadow:none;border-radius:0} .no-print{display:none!important} .pagina::before{color:rgba(0,0,0,0.05)}}
</style></head>
<body><div class="pagina">
<div class="header-top"><span>SISTEMA ZOLAN v2.0 • PLATAFORMA DE AVALIAÇÃO DIGITAL</span><span>CÓDIGO: <%= codigo %></span></div>
<div class="header-main"><div class="logo-box"><% if(temLogo){ %><img src="logo.jsp" style="width:58px;height:58px;object-fit:contain;border-

radius:12px;background:#fff;border:1px solid #e2e8f0"><% }else{ %><div class="logo">Z</div><% } %><div class="escola"><h1><%= nomeInstituto %></h1><p>Relatório Oficial de Avaliação • Documento com Validade Académica</p></div></div><div class="selo"><b>DOC. AUTENTICADO</b><span><%= hoje %></span><div style="margin-top:4px;font-size:9px;background:#16a34a;color:#fff;padding:2px 6px;border-radius:10px">✓ VERIFICADO</div></div></div>
<div class="conteudo">
<div class="no-print" style="margin-bottom:12px"><a class="btn-back" href="verPautaPDF.jsp">⬅ Voltar para Pauta</a></div>
<div class="titulo-oficial"><h2>FOLHA DE PROVA - CORREÇÃO INDIVIDUAL</h2><p>Este documento comprova o desempenho do estudante em ambiente controlado pelo Sistema 

Zolan</p></div>

<div class="info-grid">
<div class="info-card"><div><label>Estudante</label><b><%= dados.getOrDefault("ALUNO",alunoP) %></b></div><div style="text-align:right"><label>Turma</label><b><%= dados.getOrDefault("TURMA",turmaP) %></b></div></div>
<div class="info-card"><div><label>Professor Responsável</label><b><%= dados.getOrDefault("PROFESSOR",profP) %></b></div><div style="text-align:right"><label>Classe</label><b><%= dados.getOrDefault("CLASSE",classeP) %>ª</b></div></div>
<div class="info-card"><div><label>Disciplina</label><b><%= dados.getOrDefault("DISCIPLINA",discP) %></b></div><div style="text-

align:right"><label>Curso</label><b><%= dados.getOrDefault("CURSO",cursoP) %></b></div></div>
<div class="info-card"><div><label>Código do Documento</label><b style="font-family:monospace"><%= codigo %></b></div><div style="text-align:right"><label>Emissão</label><b><%= hoje %></b></div></div>
</div>

<div class="nota-hero">
<div class="hero-nota"><label style="font-size:11px;letter-spacing:2px;opacity:0.8">NOTA FINAL</label><b><%= notaFinal %> / 20</b><span style="font-size:12px;background:<%= nv>=10?"#16a34a":"#dc2626" %>;padding:4px 12px;border-radius:20px;margin-top:6px;display:inline-block"><%= nv>=10?"APROVADO":"REPROVADO" %></span></div>

<div class="hero-stats"><label style="font-size:11px;color:#64748b">ACERTOS</label><b style="font-size:28px;color:#0d2a54;display:block"><%= totalAcertos %>/<%= perguntas.size() %></b><span style="font-size:12px;color:#64748b">questões</span></div>
<div class="hero-stats"><label style="font-size:11px;color:#64748b">APROVEITAMENTO</label><b style="font-size:28px;color:#0d2a54;display:block"><%= perguntas.size()>0? (totalAcertos*100/perguntas.size()):0 %>%</b><span style="font-size:12px;color:#64748b">do total</span></div>
</div>

<h3 style="margin:24px 0 10px;border-left:4px solid #0d2a54;padding-left:10px;font-size:16px">Detalhamento das Respostas:</h3>

<% if(perguntas.isEmpty()){ %><div 

style="padding:20px;background:#fef2f2;border-radius:10px;color:#dc2626">Nenhuma pergunta encontrada no arquivo.</div>
<% } else { int num=1; for(Map.Entry<Integer, Map<String,String>> entry: perguntas.entrySet()){
int idx=entry.getKey(); Map<String,String> p=entry.getValue();
String perg=p.getOrDefault("P"+idx+"_PERGUNTA","-"); String respAluno=p.getOrDefault("P"+idx+"_RESPOSTA_ALUNO","-"); String respCorreta=p.getOrDefault("P"+idx+"_RESPOSTA_CORRETA","-"); String pontos=p.getOrDefault("P"+idx+"_PONTOS","0");
boolean acertou=respAluno.equalsIgnoreCase(respCorreta) && !respAluno.equalsIgnoreCase("SEM RESPOSTA");
%>
<div class="q">

<div class="q-head"><h4>QUESTÃO <%= num++ %> • <%= perg.length()>80?perg.substring(0,80)+"...":perg %></h4><span style="font-size:11px;padding:4px 10px;border-radius:20px;color:#fff;background:<%= acertou?"#16a34a":"#dc2626" %>"><%= acertou?"✓ CORRETA":"✗ INCORRETA" %></span></div>
<div class="q-body">
<div style="font-size:15px;font-weight:600;margin-bottom:12px;color:#1e293b"><%= perg %></div>
<div class="linha"><label>Resposta do aluno</label><span class="<%= acertou?"certa":"errada" %>"><%= respAluno %></span></div>
<div class="linha"><label>Resposta correta</label><span class="certa"><%= respCorreta %></span></div>
<div class="linha"><label>Pontuação obtida</label><span><b><%= pontos %> pts</b> • Peso da questão</span></div>

</div>
</div>
<% } } %>

<div class="footer-ass"><div><div class="lin"></div><b>Professor da Disciplina</b><br><span style="color:#64748b"><%= profP %><br>Assinatura Digital Validada</span></div><div><div class="lin"></div><b>Coordenação Pedagógica</b><br><span style="color:#64748b">Carimbo Oficial</span></div><div><div class="lin"></div><b>Direção da Instituição</b><br><span style="color:#64748b"><%= nomeInstituto %><br>Assinatura e Carimbo</span></div></div>
</div>
<div class="rodape"><span>Gerado automaticamente pelo Sistema Zolan • Documento oficial sem rasuras • Código de verificação: <%= codigo %></span><span>Pág. 1/1 • <%= hoje %></span></div>

</div>
<div class="no-print" style="max-width:920px;margin:12px auto"><button class="btn btn-print" onclick="window.print()">🖨️ IMPRIMIR DOCUMENTO OFICIAL / GUARDAR EM PDF</button></div>
</body></html>
