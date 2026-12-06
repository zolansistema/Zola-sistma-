<%@page import="java.nio.file.Path"%>
<%@page import="java.nio.file.Paths"%>
<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.StandardOpenOption"%>
<%@page import="java.time.LocalDateTime"%>
<%@page import="java.util.ArrayList"%>
<%@page import="prova_2.GerenciadorFazerProva"%>
<%@page import="java.util.List"%>
<%@page import="prova_2.Pergunta"%>
<%@page import="java.io.File"%>
<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
String nome=request.getParameter("nome");
if(nome==null) nome=(String)session.getAttribute("nome");
if(nome==null) nome=(String)session.getAttribute("alunoLogado");
if(nome==null) nome="SEM NOME";
String caminho=request.getParameter("caminho");
if(caminho==null) caminho=(String)session.getAttribute("caminhoProvaAtual");

String fraude = request.getParameter("fraude");
String tempoEsgotado = request.getParameter("tempoEsgotado");

// === DESCOBRE PROFESSOR ===
String professorDaProva="geral";
try{
File f = new File(caminho);
File pastaPai = f.getParentFile();
if(pastaPai!=null) professorDaProva = pastaPai.getName().replaceAll("[^a-zA-Z0-9]","").toLowerCase();
if(professorDaProva.isEmpty()) professorDaProva="geral";

}catch(Exception e){}

List<Pergunta> perguntas=(List<Pergunta>)session.getAttribute("perguntas_atuais");
if(perguntas==null) perguntas=GerenciadorFazerProva.carregarPerguntas(caminho);
if(perguntas==null) perguntas=new ArrayList<>();
String home=System.getProperty("user.home");
String pastaBase=home+"/zolan-data";
String pastaProf = pastaBase+"/professores/"+professorDaProva+"/resultados";
String pastaGeral = pastaBase+"/resultados";
String pastaFeitas = pastaBase+"/provas_feitas/"+professorDaProva;
Files.createDirectories(Paths.get(pastaProf));
Files.createDirectories(Paths.get(pastaGeral));
Files.createDirectories(Paths.get(pastaFeitas));

int acertos=0; int respondidas=0;
StringBuilder detalhe=new StringBuilder();

for(int i=0;i<perguntas.size();i++){
String resp=request.getParameter("resp_"+i);
if(resp==null || resp.trim().isEmpty() || resp.equals("SEM RESPOSTA")) continue;
respondidas++;
}

String ocorrencia="NORMAL";
// ===== REGRA ANTI-FRAUDE DA SUA FOTO =====
if("true".equalsIgnoreCase(fraude)){
if(respondidas==0){
ocorrencia="TENTATIVA DE FRAUDE - SAIDA DA ABA - 0 QUESTOES - NOTA 0";
} else {
ocorrencia="OCORRÊNCIA: TENTATIVA DE FRAUDE - SAÍDA DA ABA - "+respondidas+" QUESTOES RESPONDIDAS";

}
} else if("true".equalsIgnoreCase(tempoEsgotado)){
if(respondidas==0){
ocorrencia="TEMPO ESGOTADO - NENHUMA RESPOSTA - NOTA 0";
} else {
ocorrencia="TEMPO ESGOTADO - "+respondidas+" QUESTOES CONSIDERADAS";
}
} else {
// Se entrou e saiu sem responder nada - também fraude
if(respondidas==0){
ocorrencia="TENTATIVA DE FRAUDE - SAIDA DA ABA - 0 QUESTOES - NOTA 0";
} else {
ocorrencia="NORMAL - PROVA CONCLUIDA";
}
}

// Calcula acertos só das respondidas
detalhe.append("ALUNO=").append(nome).append("\n");
detalhe.append("PROFESSOR=").append(professorDaProva).append("\n");
detalhe.append("CAMINHO_PROVA=").append(caminho).append("\n");
detalhe.append("OCORRENCIA=").append(ocorrencia).append("\n");
detalhe.append("DATA=").append(LocalDateTime.now()).append("\n");
detalhe.append("TOTAL=").append(perguntas.size()).append("\n");
detalhe.append("RESPONDIDAS=").append(respondidas).append("\n\n");

for(int i=0;i<perguntas.size();i++){
String resp=request.getParameter("resp_"+i);
if(resp==null || resp.trim().isEmpty()) resp="SEM RESPOSTA";
String correta="";
try{ correta = perguntas.get(i).getResposta(); }

catch(Exception e){}
if(correta==null) correta="";
boolean acertou=false;
if(!resp.equals("SEM RESPOSTA") && resp.trim().equalsIgnoreCase(correta.trim())) acertou=true;
else {
try{
String ops = perguntas.get(i).getOpcoesTexto();
if(ops!=null){
String[] arr = ops.split(";");
for(int k=0;k<arr.length;k++){
String letra = String.valueOf((char)('A'+k));
if(correta.trim().equalsIgnoreCase(letra) && resp.trim().equalsIgnoreCase(arr[k].trim())){ acertou=true; break; }
if(resp.trim().equalsIgnoreCase(letra) && correta.trim().equalsIgnoreCase(arr[k].trim())){ acertou=true; break; }
}
}

}catch(Exception e){}
}
if(acertou) acertos++;
detalhe.append((i+1)+". "+perguntas.get(i).getEnunciado()+"\n RESP: "+resp+" | CORRETA: "+correta+" -> "+(acertou?"CERTO":"ERRADO")+"\n");
}
detalhe.append("\nNOTA_FINAL="+acertos+"/"+perguntas.size()+"\n");

String nomeProvaFile = caminho!=null? new File(caminho).getName().replace(".txt","") : "prova";
String nomeArq=nome.replaceAll("[^a-zA-Z0-9]","")+""+nomeProvaFile+""+System.currentTimeMillis()+".txt";

// Guarda na pasta do professor
Files.write(Paths.get(pastaProf, nomeArq), 

detalhe.toString().getBytes("UTF-8"));
Files.write(Paths.get(pastaGeral, professorDaProva+"_"+nomeArq), detalhe.toString().getBytes("UTF-8"));

// ===== CRIA MARCADOR QUE JA FEZ A PROVA - NAO PODE ENTRAR DE NOVO =====
String nomeAluLimpo = nome.replaceAll("[^a-zA-Z0-9]","").toLowerCase();
String arquivoFeita = nomeAluLimpo+"_"+nomeProvaFile+".done";
String conteudoFeita = "ALUNO="+nome+"\nPROVA="+caminho+"\nDATA="+LocalDateTime.now()+"\nOCORRENCIA="+ocorrencia+"\nRESPONDIDAS="+respondidas+"\nNOTA="+acertos+"/"+perguntas.size();
Files.write(Paths.get(pastaFeitas, arquivoFeita), conteudoFeita.getBytes("UTF-8"));

// CSV

String linha=nome+";"+professorDaProva+";"+caminho+";"+perguntas.size()+";"+acertos+";"+ocorrencia+";"+LocalDateTime.now()+";"+nomeArq+";"+respondidas;
Files.write(Paths.get(pastaBase, "resultados_geral.csv"), (linha+System.lineSeparator()).getBytes("UTF-8"), StandardOpenOption.CREATE, StandardOpenOption.APPEND);
Files.write(Paths.get(pastaBase+"/professores/"+professorDaProva, "resultados_"+professorDaProva+".csv"), (linha+System.lineSeparator()).getBytes("UTF-8"), StandardOpenOption.CREATE, StandardOpenOption.APPEND);

// Libera lock prova_em_andamento
try{
Path pastaLock = Paths.get(home, "zolan-data", "provas_em_andamento");
if(Files.exists(pastaLock)){

for(File lf: pastaLock.toFile().listFiles()){
try{ String txt=new String(Files.readAllBytes(lf.toPath())); if(caminho!=null && txt.contains(caminho)) Files.deleteIfExists(lf.toPath()); }catch(Exception ex){}
}
}
session.removeAttribute("caminhoProvaAtual");
}catch(Exception e){}
%>
<!DOCTYPE html>
<html><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Prova Guardada</title>
<style>body{margin:0;font-family:Arial;background:#f5f5f0;display:flex;justify-content:center;align-items:center;min-height:100vh}.card{background:#fff;padding:28px;border-radius:12px;text-align:center;max-

width:450px;width:90%;box-shadow:0 8px 20px #0001}.badge{padding:8px 14px;border-radius:99px;font-size:12px;font-weight:800;display:inline-block;margin-top:10px}.badge-fraude{background:#fee2e2;color:#991b1b}.badge-tempo{background:#fef9c3;color:#713f12}.badge-normal{background:#dcfce7;color:#14532d}</style>
</head><body>
<div class="card">
<% if(ocorrencia.contains("FRAUDE") && respondidas==0){ %>
<h2 style="color:#dc2626">🚨 PROVA ENCERRADA</h2>
<p><b><%=nome%></b></p>
<span class="badge badge-fraude">OCORRÊNCIA: TENTATIVA DE FRAUDE - SAÍDA DA ABA</span>
<p style="margin-top:16px;font-

size:14px;color:#444">Você saiu da prova sem responder nenhuma questão.<br><b>Nota: 0</b> - Considerado tentativa de fraude.<br>Sua prova foi anulada automaticamente.</p>
<% } else if(ocorrencia.contains("FRAUDE")){ %>
<h2 style="color:#dc2626">🚨 PROVA ENCERRADA POR INFRAÇÃO</h2>
<p><b><%=nome%></b></p>
<span class="badge badge-fraude"><%=ocorrencia%></span>
<p style="margin-top:16px;font-size:14px;color:#444">Você saiu da página da prova.<br>Foi considerada apenas a pontuação das <b><%=respondidas%> questões já respondidas</b> até o momento da ocorrência.</p>
<% } else if(ocorrencia.contains("TEMPO")){ %>
<h2 style="color:#d97706">⏰ TEMPO ESGOTADO</h2>
<p><b><%=nome%></b></p>
<span class="badge badge-

tempo"><%=ocorrencia%></span>
<p style="margin-top:16px;font-size:14px;color:#444">Sua prova foi encerrada automaticamente.<br>Foram consideradas <b><%=respondidas%> questões</b> respondidas.</p>
<% } else { %>
<h2 style="color:#16a34a">✅ PROVA GUARDADA</h2>
<p><b><%=nome%></b></p>
<span class="badge badge-normal">Prova concluída com sucesso</span>
<p style="margin-top:16px;font-size:14px;color:#444">Sua prova foi guardada na pasta do professor <b><%=professorDaProva%></b>.<br>Você <b>não poderá fazer esta prova novamente</b>.</p>
<% } %>
<p style="margin-top:12px;font-size:12px;color:#64748b">A nota será divulgada 

pelo professor. Você não tem acesso à correção.</p>
<a href="aluno.jsp" style="display:block;margin-top:18px;padding:12px;background:#0f172a;color:#fff;border-radius:8px;text-decoration:none;font-weight:700">Voltar ao Início</a>
</div>
</body></html>  
