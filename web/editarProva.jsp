<%@page import="prova_2.Prova"%>
<%@page import="prova_2.PerguntaComImagem"%>
<%@page import="prova_2.PerguntaDireta"%>
<%@page import="prova_2.PerguntaMultiplaEscolha"%>
<%@page import="prova_2.Pergunta"%>
<%@page import="java.nio.file.StandardCopyOption"%>
<%@page import="java.util.Random"%>
<%@page import="java.nio.file.Paths"%>
<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Path"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.util.Map"%>
<%@page import="java.util.Collection"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.List"%>
<%@page import="java.io.File"%>
<%@page import="prova_2.GerenciadorFazerProva"%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
String prof = (String) session.getAttribute("professorLogado");
if (prof == null) prof = (String) session.getAttribute("professor_nome");
if (prof == null) prof = (String) session.getAttribute("nome");
if (prof == null || prof.trim().isEmpty()) {response.sendRedirect("login.jsp");return;} prof = prof.trim();

String caminho = request.getParameter("caminho");
if (caminho == null || caminho.trim().isEmpty()) { response.sendRedirect("professor.jsp"); return; }

String msg = "";
List<Pergunta> perguntasAtuais = null;

Object[] infoProva = null;

// PEGA TODAS INFORMAÇÕES DA PROVA CRIADA
try{
List<Object[]> todas = Prova.listarProvasDoProfessor(prof, "");
if(todas!=null){
for(Object[] pv: todas){
if(pv[4]!=null && ((String)pv[4]).equals(caminho)){ infoProva = pv; break; }
}
}
perguntasAtuais = GerenciadorFazerProva.carregarPerguntas(caminho);
} catch(Exception e){ msg="❌Erro ao carregar: "+e.getMessage(); }

String disciplinaInfo = infoProva!=null && 

infoProva.length>1 ? (String)infoProva[1] : "";
String cursoInfo = infoProva!=null && infoProva.length>9 ? (String)infoProva[9] : "";
String classeTurmaInfo = infoProva!=null && infoProva.length>10 ? (String)infoProva[10] : "";
String dataInfo = ""; String horaIniInfo=""; String horaFimInfo=""; String tempoInfo=""; String trimestreInfo=""; String tipoAvalInfo=""; String qtdInfo=""; String capInfo="";
try{
if(infoProva!=null){
if(infoProva.length>5 && infoProva[5]!=null) dataInfo = infoProva[5].toString();
if(infoProva.length>6 && infoProva[6]!=null) horaIniInfo = infoProva[6].toString();
if(infoProva.length>7 && infoProva[7]!=null) horaFimInfo = infoProva[7].toString();
if(infoProva.length>8 && infoProva[8]!=null) tempoInfo = infoProva[8].toString();
if(infoProva.length>11 && infoProva[11]!=null) trimestreInfo = infoProva[11].toString();

if(infoProva.length>12 && infoProva[12]!=null) tipoAvalInfo = infoProva[12].toString();
if(infoProva.length>13 && infoProva[13]!=null) qtdInfo = infoProva[13].toString();
if(infoProva.length>14 && infoProva[14]!=null) capInfo = infoProva[14].toString();
}
}catch(Exception e){}

if ("POST".equalsIgnoreCase(request.getMethod())) {
try {
boolean isMultipart = request.getContentType()!=null && request.getContentType().toLowerCase().contains("multipart");
Map<String,String> params = new HashMap<>();
Map<String,String> arquivosSalvos = new HashMap<>();
if(isMultipart){

Collection<Part> parts = request.getParts();
String home = System.getProperty("user.home");
Path pastaHome = Paths.get(home, "zolan-data", "figuras"); Files.createDirectories(pastaHome);
Path pastaWeb = Paths.get(application.getRealPath("/figuras/")); Files.createDirectories(pastaWeb);
for(Part p: parts){
String name = p.getName(); if(name==null) continue;
if(name.startsWith("arquivoImagem_") && p.getSize()>0){
String novoNome = "prof_"+prof.replaceAll("[^a-zA-Z0-9]","")+""+System.currentTimeMillis()+""+new Random().nextInt(9999)+".jpg";
Path destHome = pastaHome.resolve(novoNome); p.write(destHome.toString());
try{ Files.copy(destHome, pastaWeb.resolve(novoNome), StandardCopyOption.REPLACE_EXISTING); }catch(Exception e){}

try{ Path pm = Paths.get(Prova.PASTA_FIGURAS); Files.createDirectories(pm); Files.copy(destHome, pm.resolve(novoNome), StandardCopyOption.REPLACE_EXISTING); }catch(Exception e){}
arquivosSalvos.put(name, novoNome);
} else {
try{ String val = new String(p.getInputStream().readAllBytes(),"UTF-8"); params.put(name,val); }catch(Exception e){}
}
}
}
String caminhoPost = isMultipart ? params.get("caminho") : request.getParameter("caminho");
int total = 0; try{ total = Integer.parseInt(isMultipart ? params.get("totalPerguntas") : request.getParameter("totalPerguntas")); }

catch(Exception e){}

List<Pergunta> antigas = GerenciadorFazerProva.carregarPerguntas(caminhoPost);
String disciplinaBase = antigas!=null && !antigas.isEmpty() ? antigas.get(0).getDisciplina() : disciplinaInfo;

List<Pergunta> novas = new ArrayList<>();
for(int i=0;i<total;i++){
String tipo = isMultipart ? params.get("tipo_"+i) : request.getParameter("tipo_"+i);
String enunc = isMultipart ? params.get("enunciado_"+i) : request.getParameter("enunciado_"+i);
String resp = isMultipart ? params.get("resposta_"+i) : request.getParameter("resposta_"+i);
String op = isMultipart ? params.get("opcoes_"+i) : 

request.getParameter("opcoes_"+i);
String imgsAntigas = isMultipart ? params.get("imgsAntigas_"+i) : request.getParameter("imgsAntigas_"+i);
if(enunc==null || enunc.trim().isEmpty()) continue;

String imgsFinal = imgsAntigas==null ? "" : imgsAntigas.trim();
String apagar = isMultipart ? params.get("apagarImgs_"+i) : request.getParameter("apagarImgs_"+i);
if("on".equals(apagar) || "true".equals(apagar)) imgsFinal = "";

for(int k=0;k<3;k++){
String ns = arquivosSalvos.get("arquivoImagem_"+i+"_"+k);
if(ns!=null){ if(!imgsFinal.isEmpty()) imgsFinal+=","; imgsFinal+=ns; }
}


Pergunta pg=null;
if("MULTIPLA".equals(tipo)) pg = new PerguntaMultiplaEscolha(disciplinaBase, enunc, resp, op);
else if("IMAGEM".equals(tipo)) pg = new PerguntaComImagem(disciplinaBase, enunc, resp, op, imgsFinal, "escolha", prof, "", "");
else pg = new PerguntaDireta(disciplinaBase, enunc, resp);
novas.add(pg);
}

boolean ok = false;
try{
Path p = Paths.get(caminhoPost);
List<String> linhas = Files.readAllLines(p);
List<String> novasLinhas = new ArrayList<>();
if(!linhas.isEmpty() && linhas.get(0).length()>50) novasLinhas.add(linhas.get(0));
for(Pergunta pg: novas) novasLinhas.add(pg.toString());

Files.write(p, novasLinhas);
ok=true;
}catch(Exception ex){
try{
StringBuilder sb = new StringBuilder();
for(Pergunta pg: novas) sb.append(pg.toString()).append(System.lineSeparator());
Files.writeString(Paths.get(caminhoPost), sb.toString());
ok=true;
}catch(Exception ex2){ msg="❌Erro ao salvar: "+ex2.getMessage(); }
}
if(ok){ msg="✅Prova editada com sucesso! "+novas.size()+" perguntas"; perguntasAtuais = novas; }

} catch(Exception e){ msg="❌ERRO EDITAR: "+e.getMessage(); e.printStackTrace(); }
}

%>
<!DOCTYPE html>
<html><head><meta charset="UTF-8"><title>Editar Prova - Zolan FINAL</title><meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>*{box-sizing:border-box;font-family:Arial}body{margin:0;background:#f0f9ff}.header{background:#0f172a;color:#fff;padding:14px 20px;display:flex;justify-content:space-between;align-items:center;position:sticky;top:0;z-index:100}.container{max-width:1100px;margin:20px auto;padding:0 14px;display:flex;flex-direction:column;gap:20px}.card{background:#fff;border-radius:16px;padding:20px;box-shadow:0 8px 30px rgba(0,0,0,.07);border:1px solid #e2e8f0}.card h3{border-left:5px solid #3b82f6;padding-left:10px;margin:0 0 14px;font-size:12px;text-

transform:uppercase;color:#1e40af}label.field{font-size:11px;font-weight:800;color:#475569;display:block;margin:12px 0 5px;text-transform:uppercase}input,select,textarea{width:100%;padding:11px;border:2px solid #e2e8f0;border-radius:10px}.grid2{display:grid;grid-template-columns:1fr 1fr;gap:12px}.grid3{display:grid;grid-template-columns:1fr 1fr 1fr;gap:12px}.btn{width:100%;padding:12px;border:none;border-radius:10px;font-weight:800;color:#fff;cursor:pointer;margin-top:12px}.btn-save{background:#10b981}.pergunta-bloco{background:#f8fafc;border:2px solid #3b82f6;border-radius:14px;padding:20px;margin-bottom:20px}.img-preview{display:flex;gap:8px;flex-wrap:wrap;margin-top:8px}.img-preview img{width:130px;height:130px;object-

fit:cover;border-radius:8px;border:2px solid #e2e8f0}@media(max-width:800px){.grid2,.grid3{grid-template-columns:1fr}}</style>
</head>
<body>
<div class="header"><div><b>✏️Editar Prova - <%= prof %></b></div><div><a href="professor.jsp" style="background:#3b82f6;color:#fff;padding:8px 14px;border-radius:10px;text-decoration:none;font-weight:800">⬅️Voltar</a></div></div>
<div class="container">
<% if(!msg.isEmpty()){ %><div style="padding:12px;border-radius:10px;text-align:center;font-weight:800;background:<%= msg.contains("✅") ? "#dcfce7" : "#fee2e2" %>"><%= msg %></div><% } %>

<div class="card" style="border:2px solid #10b981"><h3>📋Informações da Prova Criada - TODAS INFORMAÇÕES</h3>
<div class="grid2"><div><label class="field">Nome Arquivo</label><input value="<%= new File(caminho).getName() %>" readonly style="background:#e2e8f0"></div><div><label class="field">Caminho Completo</label><input value="<%= caminho %>" readonly style="background:#e2e8f0;font-size:10px"></div></div>
<div class="grid3" style="margin-top:8px"><div><label class="field">Disciplina</label><input value="<%= disciplinaInfo %>" readonly></div><div><label class="field">Curso</label><input value="<%= cursoInfo %>" readonly></div><div><label class="field">Classe / Turma</label><input value="<%= classeTurmaInfo %>" readonly></div></div>
<div class="grid3" style="margin-top:8px"><div><label class="field">Data</label><input value="<%= dataInfo %>" readonly></div><div><label class="field">Hora Início</label><input value="<%= horaIniInfo %>" 

readonly></div><div><label class="field">Hora Fim</label><input value="<%= horaFimInfo %>" readonly></div></div>
<div class="grid3" style="margin-top:8px"><div><label class="field">Trimestre</label><input value="<%= trimestreInfo %>" readonly></div><div><label class="field">Tipo Avaliação</label><input value="<%= tipoAvalInfo %>" readonly></div><div><label class="field">Tempo / Capacidade / Qtd</label><input value="<%= tempoInfo %> min | <%= capInfo %> alunos | <%= qtdInfo %> perguntas" readonly></div></div>
</div>

<div class="card"><h3>✏️ Perguntas - Editar Tudo (<%= perguntasAtuais!=null ? perguntasAtuais.size() : 0 %> perguntas)</h3>
<% if(perguntasAtuais!=null && !perguntasAtuais.isEmpty()){ %>
<form method="post" enctype="multipart/form-data">
<input type="hidden" name="caminho" value="<%= caminho %>">
<input type="hidden" name="totalPerguntas" value="<%= perguntasAtuais.size() %>">
<% for(int i=0;i<perguntasAtuais.size();i++){ Pergunta pg = perguntasAtuais.get(i); String tipo = "DIRETA"; if(pg instanceof PerguntaMultiplaEscolha) tipo="MULTIPLA"; if(pg instanceof PerguntaComImagem) tipo="IMAGEM"; String enunc = pg.getEnunciado(); String resp = pg.getResposta(); String opcoes = ""; String imgs = ""; try{ opcoes = pg.getOpcoes()!=null ? pg.getOpcoes() : ""; }catch(Exception e){} try{ imgs = pg.getImagens()!=null ? pg.getImagens() : ""; }catch(Exception e){} %>
<div class="pergunta-bloco">
<h4 style="margin:0 0 10px 0">📌Pergunta <%= i+1 %> / <%= perguntasAtuais.size() %> - <span style="color:#7c3aed"><%= tipo %></span></h4>

<label class="field">Tipo</label><input type="text" name="tipo_<%= i %>" value="<%= tipo %>" readonly style="background:#e2e8f0;font-weight:800">
<label class="field">Enunciado *</label><textarea name="enunciado_<%= i %>" rows="4" required><%= enunc %></textarea>
<label class="field">Opções (A;B;C;D) - Para MULTIPLA e IMAGEM</label><input type="text" name="opcoes_<%= i %>" value="<%= opcoes %>">

<% if("IMAGEM".equals(tipo)){ %>
<div style="border:2px dashed #f59e0b;padding:12px;border-radius:10px;background:#fffbeb;margin-top:10px">
<label class="field">🖼️Imagens atuais - Carregadas da prova</label>
<input type="hidden" name="imgsAntigas_<%= i %>" value="<%= imgs %>">

<% if(imgs!=null && !imgs.trim().isEmpty() && !imgs.equalsIgnoreCase("null")){ %>
<div class="img-preview">
<% for(String fig: imgs.split(",")){ fig=fig.trim(); if(fig.isEmpty() || fig.equalsIgnoreCase("null")) continue; %>
<div style="text-align:center"><img src="figuras/<%= fig %>" onerror="this.onerror=null;this.src='<%= request.getContextPath() %>/figuras/<%= fig %>';"><br><small style="font-size:9px;word-break:break-all"><%= fig %></small></div>
<% } %>
</div>
<div style="margin-top:8px"><label style="font-size:11px"><input type="checkbox" name="apagarImgs_<%= i %>"> Apagar imagens atuais</label></div>
<% } else { %><p style="color:#92400e;font-weight:800;font-size:12px">⚠️Sem imagem</p><% } %>

<label class="field" style="margin-top:10px">Adicionar novas imagens (até 3)</label>
<input type="file" accept="image/" name="arquivoImagem_<%= i %>_0"><input type="file" accept="image/" name="arquivoImagem_<%= i %>1" style="margin-top:5px"><input type="file" accept="image/*" name="arquivoImagem<%= i %>2" style="margin-top:5px">
</div>
<% } else { %><input type="hidden" name="imgsAntigas<%= i %>" value=""><% } %>
<label class="field">Resposta Correta *</label><input type="text" name="resposta_<%= i %>" value="<%= resp %>" required>
</div>
<% } %>
<button class="btn btn-save" type="submit">💾 Salvar Edição Completa - <%= perguntasAtuais.size() %> Perguntas</button>
</form>

<% } else { %><p>❌Nenhuma pergunta encontrada. Arquivo: <%= caminho %></p><% } %>
</div>
</div>
</body>
</html>
