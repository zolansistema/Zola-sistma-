<%@page import="prova_2.GerenciadorAdmin"%>
<%@page import="prova_2.GerenciadorArquivo"%>
<%@page import="prova_2.GerenciadorLogin"%>
<%@page import="prova_2.PerguntaDireta"%>
<%@page import="prova_2.PerguntaComImagem"%>
<%@page import="prova_2.PerguntaMultiplaEscolha"%>
<%@page import="java.util.ArrayList"%>
<%@page import="prova_2.Pergunta"%>
<%@page import="java.nio.file.StandardCopyOption"%>
<%@page import="java.util.Random"%>
<%@page import="java.nio.file.Paths"%>
<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Path"%>
<%@page import="java.io.File"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.util.Map"%>
<%@page import="java.util.Collection"%>
<%@page import="java.time.LocalDate"%>
<%@page import="prova_2.GerenciadorFazerProva"%>
<%@page import="prova_2.UtilProfessor"%>
<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%!
public int qtdAlunosFazendoProva(String caminhoProva, String nomeArquivo){
try{
Path pasta = Paths.get(GerenciadorArquivo.PASTA_BASE, "provas_em_andamento");
if(!Files.exists(pasta)) return 0;
File[] locks = pasta.toFile().listFiles(); if(locks==null) return 0;int qtd=0; String nomeTxt = nomeArquivo.replace(".txt","");
for(File lock: locks){ try{ String conteudo = new String(Files.readAllBytes(lock.toPath()));

if(conteudo.contains(caminhoProva) || conteudo.contains(nomeTxt) || lock.getName().contains(nomeTxt)) qtd++; }catch(Exception e){} }return qtd;
}catch(Exception e){ return 0; }
}
public void apagarFiguras(String listaImgs, ServletContext app){
if(listaImgs==null) return;
for(String fig: listaImgs.split(",")){
fig=fig.trim(); if(fig.isEmpty() || fig.equalsIgnoreCase("null")) continue;
try{ Files.deleteIfExists(Paths.get(GerenciadorAdmin.PASTA_FIGURAS, fig)); }catch(Exception e){}
try{ String real=app.getRealPath("/figuras/"+fig); if(real!=null) Files.deleteIfExists(Paths.get(real)); }catch(Exception e){}
}
}
%>

<%
String prof = (String) session.getAttribute("professorLogado");
if (prof == null) prof = (String) session.getAttribute("professor_nome");
if (prof == null) prof = (String) session.getAttribute("nome");
if (prof == null || prof.trim().isEmpty()) {response.sendRedirect("login.jsp");return;}
prof = prof.trim();

// ===== BLOQUEIO BLINDADO ZOLAN - PROF SÓ VÊ O DELE =====
String cParam = request.getParameter("caminho");
String cApagar = request.getParameter("caminhoApagar");
String cCheck = cParam != null ? cParam : cApagar;
if(cCheck != null && !cCheck.trim().isEmpty()){
List<Object[]> minhasCheck = GerenciadorFazerProva.listarProvasDoProfessor(prof, "");
boolean ehMinha = false;
if(minhasCheck != null) for(Object[] o: minhasCheck) if(((String)o[4]).equals(cCheck)) ehMinha = true;
if(!ehMinha && cParam != null){
out.println("<div style='background:#fee2e2;border:3px solid red;padding:30px;text-align:center;margin:50px;border-radius:20px'><h1>🔒 ACESSO NEGADO</h1><h3>Prova não pertence a "+prof+"</h3><a href='professor.jsp' style='background:#0f172a;color:#fff;padding:12px 20px;border-radius:10px;text-decoration:none'>Voltar</a></div>");
return;
}
}

String homeDir = System.getProperty("user.home");
List<String> tiposGlobal = new ArrayList<>();
List<String> trimestresGlobal = new ArrayList<>();
List<String> tiposExtraProf = new ArrayList<>();
List<String> trimestresExtraProf = new ArrayList<>();
try{
Path pastaConfig = Paths.get(GerenciadorArquivo.PASTA_BASE, "config");Files.createDirectories(pastaConfig);
Path arqTipos = pastaConfig.resolve("tipos_permitidos.txt");
Path arqTrims = pastaConfig.resolve("trimestres_permitidos.txt");
Path arqExtras = pastaConfig.resolve("extras_professores.txt");
if(Files.exists(arqTipos)) for(String l : Files.readAllLines(arqTipos)){ l=l.trim(); if(!l.isEmpty() && !tiposGlobal.contains(l)) tiposGlobal.add(l); }

if(Files.exists(arqTrims)) for(String l : Files.readAllLines(arqTrims)){ l=l.trim(); if(!l.isEmpty() && !trimestresGlobal.contains(l)) trimestresGlobal.add(l); }
if(Files.exists(arqExtras)){
LocalDate hoje = LocalDate.now();
for(String linha : Files.readAllLines(arqExtras)){
if(linha==null || !linha.contains(";")) continue;
String[] p = linha.split(";"); if(p.length < 4) continue;
String nomeExtra = p[0].trim(); String trimExtra = p[1].trim(); String tipoExtra = p[2].trim(); String dataExtra = p[3].trim();
if(dataExtra.length()>=10) dataExtra = dataExtra.substring(0,10);
try{
LocalDate dt = LocalDate.parse(dataExtra); if(hoje.isAfter(dt)) continue;
boolean paraEsteProf = nomeExtra.equalsIgnoreCase(prof) || nomeExtra.equalsIgnoreCase("TODOS") || nomeExtra.equals("*");
if(!paraEsteProf) continue;
if(!trimExtra.isEmpty() && !trimestresExtraProf.contains(trimExtra)) trimestresExtraProf.add(trimExtra);
if(!tipoExtra.isEmpty() && !tiposExtraProf.contains(tipoExtra)) tiposExtraProf.add(tipoExtra);
}catch(Exception e){}
}
}
}catch(Exception e){}

List<String> tiposAdmin = new ArrayList<>(); List<String> trimestresAdmin = new ArrayList<>();
for(String s : tiposGlobal) if(!tiposAdmin.contains(s)) tiposAdmin.add(s);
for(String s : tiposExtraProf) if(!tiposAdmin.contains(s)) tiposAdmin.add(s);
for(String s : trimestresGlobal) if(!

trimestresAdmin.contains(s)) trimestresAdmin.add(s);
for(String s : trimestresExtraProf) if(!trimestresAdmin.contains(s)) trimestresAdmin.add(s);

List<String> letrasTurma = UtilProfessor.getLetrasTurmaDoProfessor(prof);
List<String> periodosProf = UtilProfessor.getPeriodosDoProfessor(prof);
List<String> cursosProfRaw = UtilProfessor.getCursos(prof);
List<String> classesProf = UtilProfessor.getClasses(prof);
List<String> disciplinasProfRaw = UtilProfessor.getDisciplinas(prof);
List<String> cursosProf = new ArrayList<>();
for (String c : cursosProfRaw) { if (c==null) continue; for (String p : c.split(",")) { String t=p.trim(); if(!t.isEmpty() && !cursosProf.contains(t)) cursosProf.add(t); } }
List<String> disciplinasProf = new ArrayList<>();
for (String d : disciplinasProfRaw) { if (d==null) continue; for (String p : d.split(",")) { String t=p.trim(); if(!t.isEmpty() && !disciplinasProf.contains(t)) disciplinasProf.add(t); } }
if (cursosProf.isEmpty()) cursosProf.add("Informatica");
if (classesProf.isEmpty()) { classesProf.add("10"); classesProf.add("11"); classesProf.add("12"); }
if (letrasTurma.isEmpty()) letrasTurma.add("A");
if (periodosProf.isEmpty()) { periodosProf.add("Manhã"); periodosProf.add("Tarde"); periodosProf.add("Noite"); }
if (disciplinasProf.isEmpty()) disciplinasProf.add("Informatica");

String[] epoca = GerenciadorFazerProva.getEpoca();
List<String> permissoes = GerenciadorFazerProva.carregarPermissoes();
boolean temPermissaoExtra = false; String dataPermissaoFormatada = ""; LocalDate dataPermExtra = null; LocalDate hojeCheck = LocalDate.now();
for (String pr : permissoes) {
if (pr == null || !pr.contains(";")) continue;
String linhaLimpa = pr.replace("\uFEFF","").trim(); if(linhaLimpa.isEmpty()) continue;
String[] pp = linhaLimpa.split(";",2); if (pp.length < 2) continue;
String nomeNoArquivo = pp[0].trim().replaceAll("[^a-zA-Z0-9_ ]","").trim();
String dataNoArquivo = pp[1].trim(); if(dataNoArquivo.length()>=10) dataNoArquivo = dataNoArquivo.substring(0,10).trim();
if(!nomeNoArquivo.equalsIgnoreCase(prof.trim())) continue;
try { LocalDate dt = LocalDate.parse(dataNoArquivo); if 

(dataPermExtra == null || dt.isAfter(dataPermExtra)) {dataPermExtra = dt; dataPermissaoFormatada = dataNoArquivo;} } catch (Exception e) {}
}
if (dataPermExtra != null && (hojeCheck.isEqual(dataPermExtra) || hojeCheck.isBefore(dataPermExtra))) {temPermissaoExtra = true;} else {if (dataPermExtra != null) dataPermissaoFormatada = dataPermExtra.toString() + " (VENCIDA)";}
boolean epocaAtiva = false; String statusEpoca = "NÃO DEFINIDA";
if (epoca != null && epoca[0] != null) { try { LocalDate inicio = LocalDate.parse(epoca[0]); LocalDate fim = LocalDate.parse(epoca[1]); LocalDate hoje = LocalDate.now(); statusEpoca = epoca[0] + " a " + epoca[1]; if ((hoje.isEqual(inicio) || hoje.isAfter(inicio)) && (hoje.isEqual(fim) || hoje.isBefore(fim))) 

epocaAtiva = true; } catch (Exception e) {statusEpoca = epoca[0] + " a " + epoca[1]; epocaAtiva = true;}}
boolean podeCriar = epocaAtiva || temPermissaoExtra || !tiposExtraProf.isEmpty() || !trimestresExtraProf.isEmpty();
String msg = ""; String homeDirGlobal = System.getProperty("user.home");

if ("POST".equalsIgnoreCase(request.getMethod())) {
try {
boolean isMultipart = request.getContentType()!=null && request.getContentType().toLowerCase().contains("multipart");
Map<String, String> params = new HashMap<>(); Map<String, String> arquivosSalvos = new HashMap<>();
if(isMultipart){

Collection<Part> parts = request.getParts();
Path pastaHome = Paths.get(GerenciadorAdmin.PASTA_FIGURAS); Files.createDirectories(pastaHome);
Path pastaWeb = Paths.get(application.getRealPath("/figuras/")); Files.createDirectories(pastaWeb);
for (Part p : parts) {
String name = p.getName(); if(name==null) continue;
if (name.startsWith("arquivoImagem_") && p.getSize() > 0) {
String novoNome = "prof_" + prof.replaceAll("[^a-zA-Z0-9]","") + "" + System.currentTimeMillis() + "" + new Random().nextInt(9999) + ".jpg";
Path destHome = pastaHome.resolve(novoNome); p.write(destHome.toString());
try { Files.copy(destHome, pastaWeb.resolve(novoNome), StandardCopyOption.REPLACE_EXISTING); } 

catch (Exception e) {}
arquivosSalvos.put(name, novoNome);
} else {
try{ String val = new String(p.getInputStream().readAllBytes(), "UTF-8"); params.put(name, val); }catch(Exception e){}
}
}}
String acaoParam = isMultipart ? params.get("acao") : request.getParameter("acao");
if("apagarProva".equals(acaoParam)){
String caminhoApagar = isMultipart ? params.get("caminhoApagar") : request.getParameter("caminhoApagar");
if(caminhoApagar!=null && !caminhoApagar.trim().isEmpty()){
if(qtdAlunosFazendoProva(caminhoApagar, new File(caminhoApagar).getName())>0){ msg="❌Não pode apagar! Tem aluno fazendo esta prova agora!"; }

else {
List<Object[]> minhasCheck = GerenciadorFazerProva.listarProvasDoProfessor(prof, ""); boolean pertence = false;
if(minhasCheck!=null) for(Object[] o: minhasCheck){ if(((String)o[4]).equals(caminhoApagar)) pertence=true; }
if(!pertence){ msg="❌Você só pode apagar suas provas!"; }
else { try{ List<Pergunta> ps = GerenciadorFazerProva.carregarPerguntas(caminhoApagar); if(ps!=null) for(Pergunta p: ps){ apagarFiguras(p.getImagens(), application); } Files.deleteIfExists(Paths.get(caminhoApagar)); msg="✅1 prova + figuras apagadas"; }catch(Exception e){ msg="❌Erro ao apagar: "+e.getMessage(); } } } }
}
else {
String acao = isMultipart ? params.get("acao") : 

request.getParameter("acao");
if ("criar_prova".equals(acao)) {
if(tiposAdmin.isEmpty() || trimestresAdmin.isEmpty()){ msg="❌BLOQUEADO - Admin não liberou este Trimestre/Tipo para você hoje!"; }
else if (!podeCriar) { msg = "❌BLOQUEADO - Fora da época e sem extra!"; }
else {
String disciplina = isMultipart ? params.get("disciplina") : request.getParameter("disciplina");
String curso = isMultipart ? params.get("curso") : request.getParameter("curso");
String classe = isMultipart ? params.get("classe") : request.getParameter("classe");
String turmaLetra = isMultipart ? params.get("turma") : request.getParameter("turma");
String periodo = isMultipart ? params.get("periodo") : request.getParameter("periodo");
String turma = (turmaLetra==null?"":turmaLetra) + " " + (periodo==null?"":periodo);
String trimestre = isMultipart ? params.get("trimestre") : request.getParameter("trimestre");
String tipoAvaliacao = isMultipart ? params.get("tipoAvaliacao") : request.getParameter("tipoAvaliacao");
String dataInicio = isMultipart ? params.get("dataInicio") : request.getParameter("dataInicio");
String horaInicio = isMultipart ? params.get("horaInicio") : request.getParameter("horaInicio");
String horaFim = isMultipart ? params.get("horaFim") : request.getParameter("horaFim");
int tempoTotal = 60; try{ tempoTotal = Integer.parseInt(isMultipart ? 
params.get("tempoTotal") : request.getParameter("tempoTotal")); }catch(Exception e){}
int qtd = 0; try{ qtd = Integer.parseInt(isMultipart ? params.get("qtdPerguntas") : request.getParameter("qtdPerguntas")); }catch(Exception e){}
int cap = 50; try{ cap = Integer.parseInt(isMultipart ? params.get("capacidadeSala") : request.getParameter("capacidadeSala")); }catch(Exception e){}
int totalCampos = 0; try{ totalCampos = Integer.parseInt(isMultipart ? params.get("totalPerguntas") : request.getParameter("totalPerguntas")); }catch(Exception e){}
List<Pergunta> perguntas = new ArrayList<>();
for (int i = 0; i < totalCampos; i++) {
String tipo = isMultipart ? params.get("tipo_" + i) : request.getParameter("tipo_" + i);

String enunc = isMultipart ? params.get("enunciado_" + i) : request.getParameter("enunciado_" + i);
String resp = isMultipart ? params.get("resposta_" + i) : request.getParameter("resposta_" + i);
String op = isMultipart ? params.get("opcoes_" + i) : request.getParameter("opcoes_" + i);
if (enunc == null || enunc.trim().isEmpty() || tipo == null || tipo.isEmpty()) continue;
Pergunta pg = null;
if ("MULTIPLA".equals(tipo)) pg = new PerguntaMultiplaEscolha(disciplina, enunc, resp, op);
else if ("IMAGEM".equals(tipo)) {String imgs = ""; for (int k = 0; k < 3; k++) { String ns = arquivosSalvos.get("arquivoImagem_" + i + "_" + k); if (ns != null) imgs += ns + ","; } if (imgs.endsWith(",")) imgs = imgs.substring(0, imgs.length() - 1); pg = new PerguntaComImagem(disciplina, enunc, resp, op, imgs, "escolha", prof, classe, turma); }
else pg = new PerguntaDireta(disciplina, enunc, resp);
perguntas.add(pg);
}
if(perguntas.isEmpty()){ msg = "❌Nenhuma pergunta preenchida!"; }
else if(perguntas.size() != qtd){ msg = "❌Você escolheu "+qtd+" mas só preencheu "+perguntas.size(); }
else {
List<Pergunta> mist = GerenciadorFazerProva.misturarPerguntasPorTipo(perguntas, qtd);
boolean ok = GerenciadorFazerProva.criarProva(prof, disciplina, curso, classe, turma, tempoTotal, mist.size(), cap, 3, dataInicio, horaInicio, horaFim, trimestre, tipoAvaliacao, mist);
msg = ok ? "✅Prova criada! "+mist.size()+" perguntas" : "❌Erro ao criar";
}

}
}
else if ("trocar_senha".equals(acao)) {
String novaSenha = isMultipart ? params.get("novaSenha") : request.getParameter("novaSenha");
String confirmaSenha = isMultipart ? params.get("confirmaSenha") : request.getParameter("confirmaSenha");
if (novaSenha == null || !novaSenha.equals(confirmaSenha)) msg = "❌As senhas não coincidem";
else if (novaSenha.length() < 4) msg = "❌Senha mínimo 4";
else { GerenciadorLogin.trocarSenhaProfessor(prof, novaSenha); msg = "✅Senha alterada!"; }
}
else if ("prolongar_tempo".equals(acao)) {
String caminho = isMultipart ? params.get("caminhoProva") : request.getParameter("caminhoProva");
String dias = isMultipart ? params.get("diasExtra") : request.getParameter("diasExtra");
String horas = isMultipart ? params.get("horasExtra") : request.getParameter("horasExtra");
if (caminho == null || caminho.isEmpty()) msg = "❌Selecione uma prova";
else {
int d = 0; int h = 0; try { d = Integer.parseInt(dias); } catch(Exception e) {} try { h = Integer.parseInt(horas); } catch(Exception e) {}
if(d==0 && h==0) h=1;
boolean ok = GerenciadorFazerProva.prolongarProva(caminho, d, h);
if(ok){ java.time.LocalDateTime novo = java.time.LocalDateTime.now().plusDays(d).plusHours(h); String horaNova = String.format("%02d:%02d", novo.getHour(), novo.getMinute()); msg = "✅HORAFIM atualizado para "+horaNova+"!"; } else { msg = "❌Erro ao prolongar."; }
}
}
}
} catch (Exception e) { msg = "❌ERRO: " + e.getMessage(); e.printStackTrace(); }
}
%>
<!DOCTYPE html>
<html><head><meta charset="UTF-8"><title>Professor Zolan</title><meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
*{box-sizing:border-box;font-family:Arial, sans-serif} body{margin:0;background:#f0f9ff}
.header{background:#0f172a;color:#fff;padding:14px 20px;display:flex;justify-content:space-between;align-items:center;position:sticky;top:0;z-index:100;flex-wrap:wrap;gap:10px}
.container{max-width:1100px;margin:20px auto;padding:0 14px;display:flex;flex-direction:column;gap:20px;width:100%}
.card{background:#fff;border-radius:16px;padding:20px;box-shadow:0 8px 30px rgba(0,0,0,.07);border:1px solid #e2e8f0;width:100%}
.card h3{border-left:5px solid #3b82f6;padding-left:10px;margin:0 0 14px;font-size:12px;text-transform:uppercase;color:#1e40af}
label.field{font-size:11px;font-weight:800;color:#475569;display:block;margin:12px 0 5px;text-transform:uppercase}
input,select,textarea{width:100%;padding:11px;border:2px solid #e2e8f0;border-radius:10px}
.btn{width:100%;padding:12px;border:none;border-radius:10px;font-weight:800;color:#fff;cursor:pointer;margin-top:12px}
.btn-yellow{background:#f59e0b} .btn-criar{background:#7c3aed} .btn-criar:disabled{background:#94a3b8!important;opacity:0.6;cursor:not-allowed}
.grid2{display:grid;grid-template-columns:1fr 1fr;gap:12px} .grid3{display:grid;grid-template-columns:1fr 1fr 1fr;gap:12px}
.pergunta-bloco{background:#f8fafc;border:2px solid #3b82f6;border-radius:14px;padding:20px;width:98%!important;margin-bottom:20px}
.badge{background:#dbeafe;color:#1e40af;padding:5px 9px;border-radius:999px;font-size:11px;font-weight:800}
.badge-andamento{background:#fee2e2;color:#991b1b;padding:5px 9px;border-radius:999px;font-size:11px;font-weight:800;border:1px solid #fca5a5}
.prova-item{border:1.5px solid #e2e8f0;padding:12px;border-radius:12px;margin-bottom:10px}
.combo-destaque{border:2px dashed #8b5cf6!important;background:#faf5ff!important}
.aviso-qtd{background:#fef9c3;border:3px solid #f59e0b;border-radius:12px;padding:14px;text-align:center;font-weight:900;color:#92400e}
.aviso-qtd-ok{background:#dcfce7;border:3px solid #10b981;border-radius:12px;padding:14px;text-align:center;font-weight:900;color:#065f46}
.epoca-box{padding:18px;border-radius:14px;font-weight:800;text-align:center;border:2px solid #e2e8f0;line-height:1.6}
.epoca-ativa{background:#dcfce7;border-color:#86efac;color:#14532d} .epoca-inativa{background:#fee2e2;border-color:#fca5a5;color:#991b1b} .epoca-extra{background:#fef9c3;border-color:#fde68a;color:#713f12}
.aviso-admin{background:#fee2e2;border:2px solid #ef4444;border-radius:12px;padding:12px;text-align:center;font-weight:900;color:#991b1b;margin-bottom:12px}
.opcao-linha{display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin-bottom:10px;background:#fff;padding:10px;border-radius:10px;border:1.5px solid #e2e8f0;width:100%}
.opcao-letra{width:32px;min-width:32px;height:32px;background:#0f172a;color:#fff;display:flex;align-items:center;justify-content:center;font-weight:900;border-radius:8px;flex-shrink:0}
.opcao-linha input[type=text]{flex:1 1 150px;min-width:100px} .opcao-linha input[type=file]{flex:1 1 180px;min-width:100px}
.correta-label{flex:0 0 auto;white-space:nowrap;display:flex;align-items:center;gap:4px;font-size:11px;font-weight:800;background:#f1f5f9;padding:6px 10px;border-radius:8px;border:1px solid #cbd5e1}
.opcao-linha.selecionada{border-color:#10b981;background:#ecfdf5}
</style></head><body>
<div class="header"><div><b>Sistema Zolan - Professor - <%= prof %></b></div><div style="display:flex;gap:8px;flex-wrap:wrap"><a href="verProvaPDF.jsp" style="background:#3b82f6;color:#fff;padding:8px 14px;border-radius:10px;text-decoration:none;font-weight:800;font-size:12px">👁️Ver Prova</a><a href="login.jsp?tipo=sair" style="background:#ef4444;color:#fff;padding:8px 14px;border-radius:10px;text-decoration:none;font-weight:800;font-size:12px">🚪Sair</a></div></div>
<div class="container">
<% if (!msg.isEmpty()) { %><div style="padding:12px;border-radius:10px;text-align:center;font-weight:800;background:<%= msg.contains("✅") ? "#dcfce7" : "#fee2e2" %>;border:2px solid <%= msg.contains("✅") ? "#86efac" : "#fca5a5" %>"><%= msg %></div><% 
} %>
<% if (tiposAdmin.isEmpty() || trimestresAdmin.isEmpty()) { %><div class="aviso-admin">🔒NENHUMA PROVA LIBERADA PARA VOCÊ HOJE<br>Global: <%= tiposGlobal.size() %> tipos, <%= trimestresGlobal.size() %> trimestres | Seu extra hoje: <%= tiposExtraProf.size() %> tipos, <%= trimestresExtraProf.size() %> trimestres<br>Aguarde o Admin liberar</div><% } else { %><div class="epoca-box epoca-extra">✅LIBERADO PARA VOCÊ: <% for(String s : trimestresAdmin){ %><span class="badge"><%= s %></span> <% } %> <% for(String s : tiposAdmin){ %><span class="badge" style="background:#f3e8ff"><%= s %></span> <% } %><br><small>Global: <%= tiposGlobal.size() %> | Seu extra: <%= tiposExtraProf.size() %></small></div><% } %><% if (!podeCriar) { %><div class="epoca-box epoca-inativa"><h2 style="margin:0;color:#dc2626;font-size:18px">🔒CRIAÇÃO BLOQUEADA - Fora da época e sem extra</h2></div><% } else { %><% if (temPermissaoExtra) { %><div class="epoca-box epoca-extra">⭐PERMISSÃO ESPECIAL - Validade: <%= dataPermissaoFormatada %></div><% } else if (epocaAtiva) { %><div class="epoca-box epoca-ativa">📅ÉPOCA ATIVA: <%= statusEpoca %></div><% } else if (!tiposExtraProf.isEmpty()) { %><div class="epoca-box epoca-extra">⭐EXTRA DE HOJE LIBERADO PARA VOCÊ - Pode criar mesmo fora da época</div><% } %><% } %>
<% if (podeCriar) { %><div class="card"><h3>📝Criar Prova - SÓ LIBERADO PELO ADMIN</h3><form id="formCriarProva" method="post" enctype="multipart/form-data">
<input type="hidden" name="acao" value="criar_prova"><input type="hidden" name="totalPerguntas" id="totalPerguntas" value="0"><div class="grid2"><div><label class="field">Disciplina *</label><select name="disciplina" required><option value="">-- Selecione --</option><% for (String d : disciplinasProf) { %><option value="<%= d %>"><%= d %></option><% } %></select></div><div><label class="field">Curso *</label><select name="curso" required><option value="">-- Selecione --</option><% for (String c : cursosProf) { %><option value="<%= c %>"><%= c %></option><% } %></select></div></div>
<div class="grid3" style="margin-top:8px"><div><label class="field">Classe *</label><select name="classe" required><option value="">-- Selecione --</option><% for (String cl : classesProf) { %><option value="<%= cl %>"><%= cl %>ª</option><% } %></select></div><div><label class="field">Turma *</label><select name="turma" required><option value="">-- Selecione --</option><% for (String t : letrasTurma) { %><option value="<%= t %>">Turma <%= t %></option><% } %></select></div><div><label class="field">Período *</label><select name="periodo" required><option value="">-- Selecione --</option><% for (String p : periodosProf) { %><option value="<%= p %>"><%= p %></option><% } %></select></div></div>
<div class="grid2" style="margin-top:8px"><div><label class="field">Trimestre *</label><select name="trimestre" class="combo-destaque" required><option value=""><%= trimestresAdmin.isEmpty() ? "-- NADA LIBERADO --" : "-- Selecione --" %></option><% for (String t : trimestresAdmin) { %><option value="<%= t %>"><%= t %></option><% } %></select></div><div><label class="field">Tipo Avaliação *</label><select name="tipoAvaliacao" class="combo-destaque" required><option value=""><%= tiposAdmin.isEmpty() ? "-- NADA LIBERADO --" : "-- Selecione --" %></option><% for (String tp : tiposAdmin) { %><option value="<%= tp %>"><%= tp %></option><% } %></select></div></div>
<div class="grid3" style="margin-top:8px"><div><label class="field">Data *</label><input type="date" name="dataInicio" required></div><div><label class="field">Hora Início *</label><input type="time" name="horaInicio" required></div><div><label class="field">Hora Fim *</label><input type="time" name="horaFim" required></div></div>
<div id="avisoBox" class="aviso-qtd" style="margin-top:16px">⚠️ESCOLHA QTD DE PERGUNTAS</div<div class="grid3" style="margin-top:12px"><div><label class="field">Tempo *</label><select name="tempoTotal" required><option value="">-- Selecione --</option><option value="20">20 min</option><option value="30">30 min</option><option value="60">60 min</option></select></div><div><label class="field" style="color:#dc2626">🔴Qtd Perguntas </label><select name="qtdPerguntas" id="qtdPerguntas" required><option value="">--ESCOLHA QTD--</option><option value="1">1</option><option value="2">2</option><option value="3">3</option><option value="5">5</option><option value="10">10</option><option value="20">20</option><option value="30">30</option><option value="40">40</option><option value="50">50</option></select></div><div><label class="field">Capacidade </label><select name="capacidadeSala" required><option value="">-- Selecione --</option><option value="20">20 alunos</option><option value="60">60 alunos</option><option value="100">100 alunos</option></select></div></div>
<label class="field" style="margin-top:20px">📌Perguntas - <span id="contadorInfo" style="color:#dc2626">0/0</span></label><div id="areaPerguntas" style="border:2px dashed#cbd5e1; border-radius:12px; padding:24px; text-align:center; color:#64748b; background:#f8fafc;"><p style="margin:0; font-weight:900;">🔒ÁREA BLOQUEADA - Escolha Qtd acima</p></div>
<button class="btn btn-criar" type="submit" id="btnCriar" disabled>🔒ESCOLHA QTD PRIMEIRO</button></form></div><% } %><div class="grid2">
<div class="card"><h3>🔑Trocar Senha</h3><form method="post"><input type="hidden" name="acao" value="trocar_senha"><label class="field">Nova Senha </label><input type="password" name="novaSenha" required minlength="4"><label class="field">Confirmar </label><input type="password" name="confirmaSenha" required minlength="4"><button class="btn btn-yellow" type="submit">🔒Alterar</button></form></div>
<div class="card" style="border:2px solid#10b981"><h3>⏱️Prolongar - SÓ HORAFIM</h3><form method="post"><input type="hidden" name="acao" value="prolongar_tempo"><label class="field">Selecione Prova </label><select name="caminhoProva" required><option value="">-- Selecione --</option><% List<Object[]> todas = GerenciadorFazerProva.listarProvasDoProfessor(prof, ""); if (todas != null) for (Object[] pv : todas) { String cam = (String) pv[4]; String nome = cam.contains("/") ? cam.substring(cam.lastIndexOf("/")+1) : cam; %><option value="<%= cam %>"><%= nome %></option><% } %></select><div class="grid2"><div><label class="field">Dias Extra</label><select name="diasExtra"><option value="0">0 dias</option><option value="1">1 dia</option><option value="2">2 dias</option></select></div><div><label class="field">Horas Extra</label><select name="horasExtra"><option value="0">0 horas</option><option value="1">1 hora</option><option value="2">2 horas</option><option value="5">5 horas</option></select></div></div><button class="btn" style="background:#059669" type="submit">⏰Prolongar Agora</button></form></div></div>
<div class="card" style="border:2px solid #3b82f6"><h3>📚MINHAS PROVAS</h3><%
List<Object[]> minhas = GerenciadorFazerProva.listarProvasDoProfessor(prof, "");
if (minhas == null || minhas.isEmpty()) {%><p style="text-align:center;color:#64748b">📭Nenhuma prova</p><%} else {
for (Object[] pv : minhas) {
String disc = (String) pv[1]; String cam = (String) pv[4]; String nomeArq = cam.contains("/")?cam.substring(cam.lastIndexOf("/")+1):cam;
int qtdFazendo = qtdAlunosFazendoProva(cam, nomeArq);
%><div class="prova-item"><span class="badge"><%= disc %></span> <% if(qtdFazendo>0){ %><span class="badge-andamento">🔴<%= qtdFazendo %> FAZENDO</span><% } %><br><b style="font-size:12px;word-break:break-all"><%= nomeArq %></b><br><small style="color:#64748b;word-break:break-all"><%= cam %></small><div style="display:flex;gap:6px;margin-top:8px;flex-wrap:wrap"><a href="verProvaElaborada.jsp?caminho=<%= java.net.URLEncoder.encode(cam,"UTF-8") %>" style="background:#0f172a;color:#fff;padding:8px 12px;border-radius:8px;text-decoration:none;font-weight:800;font-size:11px">👁️Ver</a><form method="post" style="display:inline" onsubmit="return confirm('Apagar?')"><input type="hidden" name="acao" value="apagarProva"><input type="hidden" name="caminhoApagar" value="<%= cam %>"><button type="submit" style="background:#ef4444;color:#fff;padding:8px 12px;border-radius:8px;border:none;font-weight:800;font-size:11px">🗑️Apagar</button></form></div></div><% } } %></div></div>
<script>
document.addEventListener('DOMContentLoaded', function(){ var s = document.getElementById('qtdPerguntas'); if(s){ s.addEventListener('change', desbloquearQtd); } });
function desbloquearQtd(){
var sel = document.getElementById('qtdPerguntas'); var qtd = parseInt(sel.value); var area = document.getElementById('areaPerguntas'); var aviso = document.getElementById('avisoBox'); var btn = document.getElementById('btnCriar'); var cont = document.getElementById('contadorInfo'); var totalInput = document.getElementById('totalPerguntas');
if(isNaN(qtd) || qtd <= 0){ area.innerHTML = '<pstyle="margin:0;font-weight:900;">🔒ÁREA BLOQUEADA - Escolha Qtd acima</p>'; area.style.background='#f8fafc'; area.style.border='2px dashed #cbd5e1'; area.style.textAlign='center'; btn.disabled=true; btn.innerHTML='🔒ESCOLHA QTD PRIMEIRO'; cont.innerHTML='0/0'; aviso.className='aviso-qtd'; aviso.innerHTML='⚠️ESCOLHA QTD DE PERGUNTAS'; return;}
var html = '';
for(var i=0;i<qtd;i++){
html += '<div class="pergunta-bloco"><h4>📌Pergunta '+(i+1)+' de '+qtd+'</h4>';
html += '<label class="field">Tipo*</label><select name="tipo_'+i+'" id="tipo_'+i+'" required onchange="mostrarTipo('+i+')"><option value="">-- Selecione --</option><option value="DIRETA">📄DIRETA</option><option value="MULTIPLA">🔤MÚLTIPLA (só texto)</option><option value="IMAGEM">🖼️IMAGEM (texto + imagem)</option></select>';
html += '<label class="field">Enunciado*</label><textarea name="enunciado_'+i+'" rows="2" required></textarea>';
html += '<div id="opcoesDiv_'+i+'" style="display:none; border:2px dashed #3b82f6; padding:12px; border-radius:12px; margin-top:12px; background:#eff6ff">';
html += '<div class="opcao-linha" id="linhaA_'+i+'"><div class="opcao-letra">A</div><input type="text" id="opA_'+i+'" placeholder="Opção A" oninput="atualizarOpcoes('+i+')"><input type="file" accept="image/*" name="arquivoImagem_'+i+'0" class="arquivo" style="display:none"><label class="correta-label"><input type="radio" name="corretaRadio'+i+'" value="A" onchange="definirCorreta('+i+',\'A\')"> CORRETA A</label></div>';
html += '<div class="opcao-linha" id="linhaB'+i+'"><div class="opcao-letra">B</div><input type="text" id="opB_'+i+'" placeholder="Opção B" oninput="atualizarOpcoes('+i+')"><input type="file" accept="image/*" name="arquivoImagem_'+i+'1" class="arquivo" style="display:none"><label class="correta-label"><input type="radio" name="corretaRadio'+i+'" value="B" onchange="definirCorreta('+i+',\'B\')"> CORRETA B</label></div>';
html += '<div class="opcao-linha" id="linhaC'+i+'"><div class="opcao-letra">C</div><input type="text" id="opC_'+i+'" placeholder="Opção C" oninput="atualizarOpcoes('+i+')"><input type="file" accept="image/*" name="arquivoImagem_'+i+'2" class="arquivo" style="display:none"><label class="correta-label"><input type="radio" name="corretaRadio'+i+'" value="C" onchange="definirCorreta('+i+',\'C\')"> CORRETA C</label></div>';
html += '<input type="hidden" name="opcoes'+i+'" id="opcoesHidden_'+i+'"><input type="hidden" name="resposta_'+i+'" id="respostaHidden_'+i+'"><div id="msgCorreta_'+i+'" style="font-size:11px;color:#dc2626;margin-top:6px;font-weight:700">⚠️Selecione A, B ou C</div></div>';
html += '<div id="diretaDiv_'+i+'" style="display:none; margin-top:10px"><label class="field">Resposta Direta *</label><input type="text" name="resposta_'+i+'"></div></div>';
}
area.innerHTML = html; area.style.background='#fff'; area.style.border='none'; area.style.textAlign='left';
totalInput.value=qtd; aviso.className='aviso-qtd-ok'; aviso.innerHTML='✅LIBERADO! '+qtd+' perguntas'; cont.innerHTML=qtd+'/'+qtd+' LIBERADO'; cont.style.color='#065f46'; 

btn.disabled=false; btn.innerHTML='🚀Criar Prova com '+qtd+' perguntas';
}
function atualizarOpcoes(idx){ var a=document.getElementById('opA_'+idx).value.trim(); var b=document.getElementById('opB_'+idx).value.trim(); var c=document.getElementById('opC_'+idx).value.trim(); document.getElementById('opcoesHidden_'+idx).value=a+';'+b+';'+c; }
function definirCorreta(idx, letra){ document.getElementById('respostaHidden_'+idx).value=letra; document.getElementById('linhaA_'+idx).classList.remove('selecionada'); document.getElementById('linhaB_'+idx).classList.remove('selecionada'); document.getElementById('linhaC_'+idx).classList.remove('selecionada'); document.getElementById('linha'+letra+''+idx).classList.add('selecionada'); var m=document.getElementById('msgCorreta'+idx); if(m){ m.innerHTML='✅Correta: '+letra; m.style.color='#16a34a'; } }
function mostrarTipo(idx){
var t=document.getElementById('tipo_'+idx).value; var dOp=document.getElementById('opcoesDiv_'+idx); var dDir=document.getElementById('diretaDiv_'+idx);
if(t=='DIRETA'){ dOp.style.display='none'; dDir.style.display='block'; }
else if(t=='MULTIPLA'){ dOp.style.display='block'; dDir.style.display='none'; var files=dOp.querySelectorAll('.arquivo'); for(var i=0;i<files.length;i++) files[i].style.display='none'; }
else if(t=='IMAGEM'){ dOp.style.display='block'; dDir.style.display='none'; var files2=dOp.querySelectorAll('.arquivo'); for(var i=0;i<files2.length;i++) files2[i].style.display='block'; }
else { dOp.style.display='none'; dDir.style.display='none'; }
}
</script>
</body></html>
