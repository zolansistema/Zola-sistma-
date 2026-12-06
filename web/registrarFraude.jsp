<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%
String aluno = (String)session.getAttribute("alunoLogado");
if(aluno==null) aluno=(String)session.getAttribute("aluno_nome");
if(aluno==null) aluno=(String)session.getAttribute("nome");
if(aluno==null){ response.sendRedirect("index.jsp"); return; }
String caminho = request.getParameter("caminho");
if(caminho==null) caminho=(String)session.getAttribute("caminhoProvaAtual");
if(caminho==null){ response.sendRedirect("aluno.jsp"); return; }
session.setAttribute("caminhoProvaAtual", caminho);

%>
<!DOCTYPE html>
<html><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Termo de Compromisso</title>
<style>
body{margin:0;background:#0f172a;font-family:Arial;display:flex;justify-content:center;align-items:center;min-height:100vh;padding:12px}
.box{background:#fff;max-width:620px;width:100%;border-radius:20px;overflow:hidden;box-shadow:0 20px 40px #0006}
.top{background:linear-gradient(135deg,#991b1b,#dc2626);color:#fff;padding:22px;text-align:center}
.top h2{margin:0;font-size:18px;font-weight:900;letter-spacing:0.5px}
.top span{font-

size:11px;opacity:0.9;display:block;margin-top:4px}
.mid{padding:22px}
.card-icon{display:flex;gap:12px;background:#f8fafc;border:1px solid #e2e8f0;border-radius:12px;padding:16px;margin-bottom:14px}
.icon{font-size:24px;flex-shrink:0;width:44px;height:44px;background:#fff;border-radius:10px;display:flex;align-items:center;justify-content:center;box-shadow:0 2px 6px #0001}
.txt{font-size:13.5px;line-height:1.7;color:#334155}
.txt b{color:#0f172a}
.warn{background:linear-gradient(135deg,#fffbeb,#fef3c7);border:1.5px solid #fbbf24;padding:16px;border-radius:12px;margin-top:16px}
.warn b{color:#92400e;font-size:13.5px;display:flex;align-

items:center;gap:6px}
.warn p{margin:8px 0 0;font-size:13px;color:#78350f;line-height:1.7}
.termo{margin-top:18px;background:#ecfdf5;border:1.5px solid #6ee7b7;border-radius:12px;padding:14px;display:flex;gap:10px}
.termo input{width:20px;height:20px;margin-top:2px;accent-color:#059669}
.termo label{font-size:13px;line-height:1.6;color:#14532d}
.btn-verde{width:100%;background:linear-gradient(135deg,#059669,#10b981);color:#fff;border:none;padding:16px;border-radius:12px;font-weight:900;font-size:14px;margin-top:18px;cursor:pointer;box-shadow:0 4px 12px #05966944}
.btn-verde:disabled{background:#94a3b8;box-shadow:none;cursor:not-allowed}
.btn-voltar{display:block;text-align:center;margin-top:16px;color:#64748b;text-

decoration:none;font-size:13px;font-weight:700}
</style>
</head><body>
<div class="box">
<div class="top">
<h2>🛡 SISTEMA ANTI-FRAUDE</h2>
<span>📚 Sistema Zolan - Avaliação Monitorada e Segura</span>
</div>
<div class="mid">

<div class="card-icon">
<div class="icon">🚫</div>
<div class="txt"><b>🔒 Permanência Obrigatória:</b><br>O estudante deve permanecer na página da prova até a sua conclusão. Qualquer tentativa de evasão da página será registrada automaticamente pelo sistema e considerada infração.</div>
</div>

<div class="warn">
<b>⚠ 📋 Consequência em caso de descumprimento:</b>
<p>📌 A prova será <b>encerrada e anulada automaticamente</b>, sendo considerada apenas a pontuação das questões já respondidas até o momento da ocorrência.<br><br>
📝 <b>Exemplo:</b> Se o estudante respondeu 2 questões antes da infração, será atribuída a nota referente a essas 2 questões, com o registro de <b>🚨 OCORRÊNCIA: TENTATIVA DE FRAUDE - SAÍDA DA ABA</b>.</p>
</div>

<div class="termo">
<input type="checkbox" id="ok" onchange="document.getElementById('btn').disabled=!this.checked">
<label for="ok">✅ Eu, <b><%=aluno%></b>, declaro que li e compreendi o regulamento acima. Estou ciente de que o descumprimento 

resultará no encerramento automático da minha prova, com atribuição da nota correspondente às questões já respondidas.</label>
</div>

<button id="btn" disabled class="btn-verde" onclick="entrar()">✅ CONCORDO - ENTRAR NA PROVA AGORA 🚀</button>
<a href="aluno.jsp" class="btn-voltar">⬅ Voltar ao Menu de Provas</a>

</div>
</div>
<script>
function entrar(){
location.href="prova.jsp?caminho=<%=java.net.URLEncoder.encode(caminho,"UTF-8")%>";
}
</script>
</body></html>  RRR

