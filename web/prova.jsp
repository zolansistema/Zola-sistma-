<%@page import="java.nio.file.Path"%>
<%@page import="java.nio.file.Paths"%>
<%@page import="java.nio.file.Files"%>
<%@page import="java.time.format.DateTimeFormatter"%>
<%@page import="java.time.LocalDateTime"%>
<%@page import="java.time.LocalTime"%>
<%@page import="java.time.LocalDate"%>
<%@page import="java.util.List"%>
<%@page import="prova_2.GerenciadorFazerProva"%>
<%@page import="prova_2.Pergunta"%>
<%@page import="java.io.File"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
String nome = (String)session.getAttribute("alunoLogado");
if(nome==null) nome=(String)session.getAttribute("aluno_nome");
if(nome==null) nome=(String)session.getAttribute("nome");
if(nome==null) nome=request.getParameter("nome");
if(nome==null) nome="";
nome=nome.replace(";", " ").trim();
String caminho = request.getParameter("caminho");
if(caminho==null) caminho=(String)session.getAttribute("caminhoProvaAtual");
if(caminho==null){ response.sendRedirect("aluno.jsp"); return; }
session.setAttribute("caminhoProvaAtual",caminho);
String professorDaProva="geral";
try{ File f = new File(caminho); File pastaPai = f.getParentFile(); if(pastaPai!=null){ professorDaProva = pastaPai.getName().replaceAll("[^a-zA-Z0-9]","").toLowerCase(); 

if(professorDaProva.isEmpty()) professorDaProva="geral"; }}catch(Exception e){}
try{ String homeCheck=System.getProperty("user.home"); String pastaFeitasCheck=homeCheck+"/zolan-data/provas_feitas/"+professorDaProva; String nomeAluCheck=nome.replaceAll("[^a-zA-Z0-9]","").toLowerCase(); String nomeProvaCheck = new File(caminho).getName().replace(".txt",""); File arquivoDone = new File(pastaFeitasCheck, nomeAluCheck+""+nomeProvaCheck+".done"); if(arquivoDone.exists()){ response.sendRedirect("aluno.jsp?msg=JA_FEZ_PROVA&prova="+nomeProvaCheck); return; }}catch(Exception e){}
String dataProf="", horaProf="", tempo="30";
try{ List<String> linhas = Files.readAllLines(Paths.get(caminho)); for(String l: linhas){ if(l.startsWith("DATA=")) dataProf=l.substring(5).trim(); if(l.startsWith("HORA=")) 

horaProf=l.substring(5).trim(); if(l.startsWith("TEMPO=")) tempo=l.substring(6).trim().replaceAll("[^0-9]",""); }}catch(Exception e){}
if(dataProf.isEmpty()) dataProf=LocalDate.now().toString(); if(horaProf.isEmpty()) horaProf="08:00"; if(tempo.isEmpty()) tempo="30";
try{ String homeLock = System.getProperty("user.home"); Path pastaLock = Paths.get(homeLock, "zolan-data", "provas_em_andamento"); Files.createDirectories(pastaLock); boolean jaTem=false; String nomeP = new File(caminho).getName().replace(".txt",""); String nomeA = nome.replaceAll("[^a-zA-Z0-9]",""); if(Files.exists(pastaLock)){ File[] fs = pastaLock.toFile().listFiles();if(fs!=null) for(File lf: fs) if(lf.getName().contains(nomeA) && lf.getName().contains(nomeP)){ jaTem=true; break; }} if(!jaTem){ String nomeLock = 

nomeA+""+nomeP+"_"+System.currentTimeMillis()+".lock"; Files.write(pastaLock.resolve(nomeLock), (caminho+"\n"+nome+"\n"+LocalDateTime.now().toString()).getBytes()); }}catch(Exception e){}
List<Pergunta> perguntas = GerenciadorFazerProva.carregarPerguntas(caminho);
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8"><title><%= nome %> - Prova Oficial | Zolan</title><meta name="viewport" content="width=device-width,initial-scale=1">
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700;800;900&display=swap" rel="stylesheet">
<style>
*{box-sizing:border-box}

:root{--bg:#f8fafc;--card:#ffffff;--primary:#0f172a;--accent:#0ea5e9;--success:#10b981;--danger:#ef4444;--warn:#f59e0b;--border:#e2e8f0;--text:#0f172a;--muted:#64748b}
body{margin:0;font-family:'Inter',Arial,sans-serif;background:linear-gradient(180deg,#f1f5f9 0%, #eef2ff 100%);min-height:100vh;color:var(--text)}
.header-top{background:linear-gradient(90deg,#0f172a 0%, #1e293b 100%);color:#fff;padding:12px 20px;display:flex;justify-content:space-between;align-items:center;box-shadow:0 4px 20px rgba(0,0,0,0.15);position:sticky;top:0;z-index:50}
.header-top .brand{display:flex;align-items:center;gap:10px}
.brand-logo{width:36px;height:36px;background:linear-gradient(135deg,#0ea5e9,#10b981);border-radius:10px;display:flex;align-items:center;justify-

content:center;font-weight:900;font-size:14px}
.brand h1{margin:0;font-size:13px;font-weight:800;letter-spacing:0.8px}
.brand p{margin:0;font-size:10px;color:#93c5fd;letter-spacing:0.5px}
.user-chip{background:rgba(255,255,255,0.1);border:1px solid rgba(255,255,255,0.15);padding:6px 12px;border-radius:99px;font-size:12px;display:flex;align-items:center;gap:8px}
.user-chip b{color:#fbbf24}
.main{max-width:900px;margin:0 auto;padding:18px}
.status-grid{display:grid;grid-template-columns:1fr 1fr 1fr;gap:12px;margin-bottom:16px}
.status-card{background:var(--card);border:1px solid var(--border);border-radius:14px;padding:12px 14px;display:flex;align-items:center;gap:12px;box-shadow:0 2px 10px rgba(0,0,0,0.04)}

.status-icon{width:40px;height:40px;border-radius:10px;display:flex;align-items:center;justify-content:center;font-size:18px}
.icon-q{background:#e0f2fe;color:#0284c7}
.icon-t{background:#fef3c7;color:#d97706}
.icon-p{background:#dcfce7;color:#16a34a}
.status-card small{font-size:10px;color:var(--muted);text-transform:uppercase;font-weight:700;letter-spacing:0.6px;display:block}
.status-card b{font-size:16px;font-weight:800}
#timer{font-variant-numeric:tabular-nums;transition:color 0.3s}
.progress-wrap{background:var(--card);border:1px solid var(--border);border-radius:14px;padding:12px 16px;margin-bottom:16px;box-shadow:0 2px 10px rgba(0,0,0,0.03)}
.progress-head{display:flex;justify-content:space-between;font-size:11px;color:var(--muted);font-weight:700;margin-bottom:8px;letter-spacing:0.5px}

.progress{background:#e2e8f0;height:8px;border-radius:99px;overflow:hidden}
.progress-bar{height:100%;background:linear-gradient(90deg,var(--success),#06b6d4);width:0%;transition:width 0.5s cubic-bezier(0.4,0,0.2,1);border-radius:99px}
.card-pergunta{background:var(--card);border:1px solid var(--border);border-radius:18px;padding:22px;box-shadow:0 8px 30px rgba(15,23,42,0.06);animation:slideUp 0.4s ease}
@keyframes slideUp*{from{opacity:0;transform:translateY(10px)} to{opacity:1;transform:translateY(0)}}
.meta{font-size:11px;color:var(--muted);display:flex;gap:8px;flex-wrap:wrap;margin-bottom:14px}
.meta span{background:#f1f5f9;border:1px solid #e2e8f0;padding:4px 8px;border-radius:99px;font-weight:600}
.enunciado{font-weight:800;font-size:17px;line-

height:1.6;margin:12px 0 18px;color:#0f172a;letter-spacing:-0.2px}
.linha-opcao{position:relative;display:flex;align-items:stretch;margin-bottom:12px;cursor:pointer;border:2px solid #e2e8f0;background:#fff;min-height:78px;border-radius:14px;overflow:hidden;transition:all 0.25s ease;box-shadow:0 1px 3px rgba(0,0,0,0.03)}
.linha-opcao:hover{border-color:#94a3b8;transform:translateY(-1px);box-shadow:0 6px 20px rgba(15,23,42,0.08)}
.linha-opcao.selecionada{border-color:#0f172a !important;background:linear-gradient(180deg,#eff6ff 0%, #dbeafe 100%) !important;box-shadow:0 0 0 3px rgba(15,23,42,0.12), 0 8px 24px rgba(14,165,233,0.15) !important;transform:translateY(-1px)}
.letra-box{width:56px;min-width:56px;background:linear-gradient(180deg,#1e293b,#0f172a);color:#fff;display:flex;align-items:center;justify-

content:center;font-weight:900;font-size:15px;position:relative}
.letra-box.selecionada{background:linear-gradient(180deg,#0f172a,#020617)}
.letra-box.selecionada::after{content:'✓';position:absolute;top:4px;right:4px;font-size:9px;background:#10b981;width:16px;height:16px;border-radius:50%;display:flex;align-items:center;justify-content:center}
.conteudo-opcao{flex:1;display:flex;align-items:center;padding:12px 14px;gap:14px}
.img-pequena{width:132px;height:88px;object-fit:contain;border:1px solid #e2e8f0;border-radius:10px;background:#fff;box-shadow:0 2px 8px rgba(0,0,0,0.04);padding:4px}
.texto-opcao{flex:1;font-size:14px;line-height:1.5;font-weight:500;color:#334155}
.radio-grande{width:24px;height:24px;accent-color:#0f172a;margin-left:auto;flex-shrink:0}
.input-direta{width:100%;padding:16px 

18px;border:2px solid #e2e8f0;border-radius:12px;font-size:15px;margin-top:10px;transition:all 0.2s;background:#f8fafc;font-family:'Inter',sans-serif}
.input-direta:focus{outline:none;border-color:#0f172a;background:#fff;box-shadow:0 0 0 3px rgba(15,23,42,0.1)}
.btn-unico{width:100%;background:linear-gradient(90deg,#0f172a 0%, #1e293b 100%);color:#fff;border:none;padding:16px;font-weight:800;font-size:14px;cursor:pointer;margin-top:22px;border-radius:12px;letter-spacing:0.6px;text-transform:uppercase;box-shadow:0 8px 20px rgba(15,23,42,0.25);transition:all 0.2s;display:flex;align-items:center;justify-content:center;gap:10px}
.btn-unico:hover{transform:translateY(-1px);box-shadow:0 12px 28px rgba(15,23,42,0.3);background:linear-

gradient(90deg,#020617,#0f172a)}
.btn-unico:active{transform:translateY(0)}
#bloqueioTempo{display:none;position:fixed;top:0;left:0;width:100%;height:100%;background:rgba(15,23,42,0.92);backdrop-filter:blur(8px);z-index:9999;align-items:center;justify-content:center;color:#fff;text-align:center;padding:20px}
.bloqueio-card{background:#fff;color:#0f172a;padding:32px;border-radius:20px;max-width:420px;width:90%;box-shadow:0 20px 60px rgba(0,0,0,0.4)}
.seguranca{margin-top:14px;background:#fffbeb;border:1px solid #fde68a;border-radius:12px;padding:10px 12px;display:flex;gap:10px;font-size:11px;color:#92400e;line-height:1.4}
.seguranca b{color:#b45309}
@media(max-width:640px){.status-grid{grid-template-columns:1fr 

1fr}.main{padding:12px}.card-pergunta{padding:16px}.img-pequena{width:100px;height:70px}.enunciado{font-size:16px}}
</style>
</head>
<body>
<div id="bloqueioTempo"><div class="bloqueio-card"><div style="width:56px;height:56px;background:#fee2e2;border-radius:16px;display:flex;align-items:center;justify-content:center;margin:0 auto 14px;font-size:26px">⏰</div><h2 style="margin:0 0 8px;font-size:20px;font-weight:900">Tempo Esgotado</h2><p style="margin:0;color:#64748b;font-size:13px;line-height:1.5">Sua prova será guardada automaticamente com as questões já respondidas.</p><p id="countdownEntrega" style="margin-top:16px;font-weight:800;font-size:16px;color:#0f172a">Entregando em 3...</

p></div></div>

<div class="header-top">
<div class="brand"><div class="brand-logo">Z</div><div><h1>SISTEMA ZOLAN</h1><p>AVALIAÇÃO MONITORADA E SEGURA • ANTI-FRAUDE ATIVO</p></div></div>
<div class="user-chip">👨‍🎓 <b><%=nome%></b></div>
</div>

<div class="main">
<div class="status-grid">
<div class="status-card"><div class="status-icon icon-q">📝</div><div><small>Pergunta</small><b id="contadorPerg">1 / <%=perguntas!=null?perguntas.size():0%></b></div></div>
<div class="status-card"><div class="status-icon icon-t">⏱️</div><div><small>Tempo Restante</small><b id="timer">00:00</b></div></div>
<div class="status-card"><div class="status-icon icon-p">👨‍🏫</div><div><small>Professor</

small><b style="text-transform:capitalize;font-size:13px"><%=professorDaProva%></b></div></div>
</div>

<div class="progress-wrap"><div class="progress-head"><span>PROGRESSO DA PROVA</span><span id="percentTxt">0%</span></div><div class="progress"><div class="progress-bar" id="progressBar"></div></div></div>

<form method="post" action="finalizar.jsp" id="formProva">
<input type="hidden" name="caminho" value="<%=caminho%>">
<input type="hidden" name="nome" value="<%=nome%>">
<input type="hidden" name="fraude" id="inputFraude" value="false">
<input type="hidden" name="tempoEsgotado" 

id="inputTempo" value="false">
<%
if(perguntas==null || perguntas.isEmpty()){
%><div class="card-pergunta"><p style="color:#dc2626">Nenhuma pergunta em <%=caminho%></p></div><%
} else {
for(int i=0;i<perguntas.size();i++){
Pergunta p=perguntas.get(i);
String opTxt=""; String imgTxt="";
try{ opTxt = p.getOpcoesTexto(); }catch(Exception e){ try{ String[] arr=p.getOpcoes(); if(arr!=null) opTxt=String.join(";",arr);}catch(Exception e2){} }
try{ imgTxt = p.getImagens(); }catch(Exception e){ try{ imgTxt = p.getImagem(); }catch(Exception e2){} }
if(opTxt==null) opTxt=""; if(imgTxt==null) imgTxt="";
String[] listaOps = opTxt.split(";"); String[] listaImgs = imgTxt.split(",");
boolean temOpcoes=false; for(String o: listaOps)

{ if(o!=null && !o.trim().isEmpty() && !o.equalsIgnoreCase("null")){ temOpcoes=true; break; }} if(!temOpcoes && !imgTxt.trim().isEmpty()) temOpcoes=true;
%>
<div class="pergunta-bloco" id="perg_<%=i%>" style="display:<%=i==0?"block":"none"%>">
<div class="card-pergunta">
<div class="meta"><span>📄 <%= new File(caminho).getName().replace(".txt","") %></span><span>📅 <%=dataProf%> às <%=horaProf%></span><span>⏱️ <%=tempo%> min</span><span>🔒 Monitorada</span></div>
<div class="enunciado"><span style="color:#0ea5e9;margin-right:6px"><%=i+1%>.</span> <%=p.getEnunciado()%></div>
<% if(temOpcoes){ int max = Math.max(listaOps.length, listaImgs.length); if(max==0) max=1; for(int k=0;k<max;k++){ String fig=k<listaImgs.length?listaImgs[k].trim():""; 

String txtOp=k<listaOps.length?listaOps[k].trim():""; if((fig.isEmpty()||fig.equalsIgnoreCase("null")||fig.equalsIgnoreCase("escolha")) && txtOp.isEmpty()) continue; if(fig.equalsIgnoreCase("escolha")) fig=""; String letra = String.valueOf((char)('A'+k)); %>
<div class="linha-opcao" id="linha_<%=i%><%=k%>" onclick="selecionarOpcao(<%=i%>,<%=k%>)">
<div class="letra-box" id="letra<%=i%><%=k%>"><%=letra%></div>
<div class="conteudo-opcao">
<% if(!fig.isEmpty()){ %><img src="<%=request.getContextPath()%>/figuras/<%=fig%>" class="img-pequena" onerror="this.onerror=null; this.src='figuras/<%=fig%>';"><% } %>
<div class="texto-opcao"><%=txtOp.isEmpty()? "Imagem "+letra : txtOp%></div>
<input type="radio" id="radio<%=i%><%=k%>" 

name="resp<%=i%>" value="<%=!txtOp.isEmpty()?txtOp:letra%>" class="radio-grande">
</div>
</div>
<% } } else { %>
<input type="text" name="resp_<%=i%>" id="texto_<%=i%>" class="input-direta" placeholder="✍️ Digite sua resposta completa aqui..." oninput="marcarTextoRespondido(<%=i%>)">
<% } %>
<button type="button" class="btn-unico" id="btn_<%=i%>" onclick="acaoUnica(<%=i%>)"><span><%= i==perguntas.size()-1 ? "Finalizar Prova" : "Seguinte" %></span><span>→</span></button>
<div class="seguranca"><div>🔒</div><div><b>Permanência Obrigatória:</b> Você deve permanecer na página até a conclusão. Qualquer tentativa de evasão será registrada automaticamente e considerada infração.</div></div>

</div>
</div>
<% } } %>
</form>
</div>
</div>
<script>
let idxAtual=0; let total=<%=perguntas!=null?perguntas.size():0%>; let tempoTotalMin=parseInt("<%=tempo%>");
let fraudeCount=0; let tempoAcabou=false;
let nomeArquivo="<%= caminho!=null? new File(caminho).getName().replace("\"","") : "" %>";
let chaveDeadline="deadline_"+"<%=nome.replaceAll("[^a-zA-Z0-9]","")%>"+nomeArquivo;
let deadline=localStorage.getItem(chaveDeadline);
if(!deadline){ deadline=Date.now()+(tempoTotalMin601000); localStorage.setItem(chaveDeadline,deadline);} 

else deadline=parseInt(deadline);
function selecionarOpcao(i,k){
if(tempoAcabou) return;
for(let j=0;j<20;j++){ let l=document.getElementById('linha'+i+''+j); let lt=document.getElementById('letra'+i+''+j); if(l) l.classList.remove('selecionada'); if(lt) lt.classList.remove('selecionada'); }
document.getElementById('linha'+i+''+k).classList.add('selecionada');
document.getElementById('letra'+i+''+k).classList.add('selecionada');
document.getElementById('radio'+i+''+k).checked=true;
}
function marcarTextoRespondido(i){}
function atualizaContador(){
document.getElementById('contadorPerg').innerText=(idxAtual+1)+" / "+total;
let pct=Math.round(((idxAtual+1)/total)*100);
document.getElementById('progressBar').style.wi

dth=pct+"%";
document.getElementById('percentTxt').innerText=pct+"%";
}
function acaoUnica(i){
if(tempoAcabou) return;
let atual=document.getElementById('perg'+i);
let radio=atual.querySelector("input[type=radio]:checked");
let temOpcoes = atual.querySelector("input[type=radio]")!=null;
if(temOpcoes){ if(!radio){ alert("⚠️ Toque em qualquer parte da linha A, B, C ou D para escolher. A linha vai ficar AZUL quando selecionar."); return; } }
if(i < total-1){ atual.style.display="none"; document.getElementById('perg_'+(i+1)).style.display="block"; idxAtual=i+1; atualizaContador(); window.scrollTo({top:0,behavior:'smooth'}); }

else { if(confirm("🎓 Tem certeza que quer finalizar? Você não poderá voltar a esta prova.")){ localStorage.removeItem(chaveDeadline); document.getElementById('formProva').submit(); } }
}
function finalizarPorTempo(){
tempoAcabou=true; document.getElementById('inputTempo').value="true"; document.getElementById('bloqueioTempo').style.display="flex";
let count=3; let interval=setInterval(()=>{ count--; let el=document.getElementById('countdownEntrega'); if(el) el.innerText="Entregando em "+count+"..."; if(count<=0){ clearInterval(interval); localStorage.removeItem(chaveDeadline); document.getElementById('formProva').submit(); } },1000);
}

function finalizarPorFraude(){
tempoAcabou=true; document.getElementById('inputFraude').value="true";
document.getElementById('bloqueioTempo').innerHTML="<div class='bloqueio-card'><div style='width:56px;height:56px;background:#fee2e2;border-radius:16px;display:flex;align-items:center;justify-content:center;margin:0 auto 14px;font-size:26px'>🚨</div><h2 style='margin:0 0 8px;font-size:20px;font-weight:900;color:#991b1b'>Tentativa de Fraude Detectada</h2><p style='margin:0;color:#64748b;font-size:13px;line-height:1.5'>Você saiu da página 2 vezes.<br>Sua prova será encerrada com o que respondeu até agora.</p><p id='countdownEntrega' style='margin-top:16px;font-weight:800'>Entregando...</p></div>";
document.getElementById('bloqueioTempo').style.display="flex"; 

localStorage.removeItem(chaveDeadline); setTimeout(()=>{ document.getElementById('formProva').submit(); },2000);
}
function timer(){
let diff=deadline-Date.now();
if(diff<=0){ document.getElementById('timer').innerText="00:00"; document.getElementById('timer').style.color="#ef4444"; if(!tempoAcabou) finalizarPorTempo(); return; }
let seg=Math.floor(diff/1000); let m=Math.floor(seg/60); let s=seg%60;
let el=document.getElementById('timer'); if(el){ el.innerText=String(m).padStart(2,'0')+':'+String(s).padStart(2,'0'); if(seg<=60) el.style.color="#ef4444"; else if(seg<=300) el.style.color="#d97706"; else el.style.color="#0f172a"; }

setTimeout(timer,1000);
}
timer(); atualizaContador();
document.getElementById('formProva').addEventListener('submit',()=>{ localStorage.removeItem(chaveDeadline); });
document.addEventListener("visibilitychange", ()=>{ if(tempoAcabou) return; if(document.hidden){ fraudeCount++; if(fraudeCount>=2){ finalizarPorFraude(); } else { alert("⚠️ PERMANÊNCIA OBRIGATÓRIA\n\nVocê deve permanecer na página da prova até a conclusão.\n\nQualquer tentativa de evasão da página será registrada automaticamente pelo sistema e considerada infração.\n\nNa 2ª vez sua prova será encerrada e anulada automaticamente, sendo considerada apenas a pontuação das questões já respondidas."); } } });
</script>
</body>

</html>
