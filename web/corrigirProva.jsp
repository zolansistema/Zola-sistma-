<%@page import="prova_2.GerenciadorMaterias"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.util.Map"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="prova_2.Pergunta"%>
<%@page import="prova_2.PerguntaDireta"%>
<%@page contentType="text/html" pageEncoding="UTF-8" %>
<%
// ===== 1. BUSCA AS PERGUNTAS - TENTA OS 2 NOMES (perguntas_atuais OU prova_lista) =====
List<Pergunta> perguntas = (List<Pergunta>) session.getAttribute("perguntas_atuais");
if (perguntas == null) perguntas = (List<Pergunta>) session.getAttribute("prova_lista");

String nomeAluno = (String) 

session.getAttribute("aluno_nome");
if (nomeAluno == null) nomeAluno = (String) session.getAttribute("nome");
if (nomeAluno == null) nomeAluno = (String) session.getAttribute("aluno");
String disciplina = (String) session.getAttribute("aluno_disciplina");
if (disciplina == null) disciplina = (String) session.getAttribute("disciplina");
String nomeProf = (String) session.getAttribute("aluno_prof");
if (nomeProf == null) nomeProf = (String) session.getAttribute("aluno_professor");
if (nomeProf == null) nomeProf = (String) session.getAttribute("professor");
String curso = (String) session.getAttribute("aluno_curso");
if (curso == null) curso = (String) session.getAttribute("curso");
String classe = (String) session.getAttribute("aluno_classe");

if (classe == null) classe = (String) session.getAttribute("classe");
String turma = (String) session.getAttribute("aluno_turma");
if (turma == null) turma = (String) session.getAttribute("turma");
if (nomeAluno == null) nomeAluno = "-";
if (disciplina == null) disciplina = "-";
if (nomeProf == null) nomeProf = "-";
if (curso == null) curso = "-";
if (classe == null) classe = "-";
if (turma == null) turma = "-";

// ===== 2. FRAUDE = 0 DIRETO =====
String fraude = (String) session.getAttribute("fraude_prova");
if (fraude == null) fraude = request.getParameter("fraude");
boolean eFraude = "1".equals(fraude);

// ===== 3. BUSCA AS RESPOSTAS - 3 FONTES 

=====
// Fonte A: session "respostas" que a prova.jsp guarda a cada Próximo -> Map<Integer,String>
// Fonte B: request resp_0, resp_1... (form antigo)
// Fonte C: ficheiro _parcial.txt (se ele não clicou em Terminar)
Map<Integer,String> respostasSessao = (Map<Integer,String>) session.getAttribute("respostas");
Map<String,String> respostasParcial = GerenciadorMaterias.carregarRespostasParciais(nomeProf, disciplina, curso, classe, turma, nomeAluno);

Map<String,String> respostas = new HashMap<>();
double total = 0;
List<Boolean> certas = new ArrayList<>();
List<String> respostasAlunoLista = new ArrayList<>();

if (perguntas != null) {
for (int i = 0; i < perguntas.size(); i++) {
Pergunta p = perguntas.get(i);
String r = null;

// A - sessão
if (respostasSessao != null && respostasSessao.containsKey(i)) r = respostasSessao.get(i);
// B - request
if ((r == null || r.isEmpty()) && request.getParameter("resp_" + i) != null) r = request.getParameter("resp_" + i);
// C - parcial (se não terminou)
if ((r == null || r.isEmpty()) && respostasParcial.containsKey(String.valueOf(i))) r = respostasParcial.get(String.valueOf(i));
// D - última pergunta que vem no form da prova.jsp (resposta + indice)
if ((r == null || r.isEmpty()) && request.getParameter("resposta") != null && i == 

perguntas.size()-1) r = request.getParameter("resposta");

if (r == null) r = "";
if (r.trim().isEmpty()) r = "SEM RESPOSTA";

respostas.put(p.getEnunciado(), r);
respostasAlunoLista.add(r);

// ===== 4. CORREÇÃO COM NORMALIZAR =====
double pts = 0;
if (eFraude) {
pts = 0;
} else if (p instanceof PerguntaDireta) {
// DIRETA: usa normalizar + palavras-chave -> 1.0, 0.5, 0.25 ou 0
pts = GerenciadorMaterias.pontuacaoDireta(p.getRespostaCorreta(), r);
} else {
// MÚLTIPLA / IMAGEM: compara normalizado 

(tira maiúscula, acento, ponto)
String nAluno = GerenciadorMaterias.normalizarResposta(r);
String nCorreta = GerenciadorMaterias.normalizarResposta(p.getRespostaCorreta());
if (!nAluno.isEmpty() && !nAluno.equals("sem resposta") && nAluno.equals(nCorreta)) pts = 1.0;
else {
// Se a tua PerguntaMultiplaEscolha já tem avaliarNota, usa como fallback
try { pts = p.avaliarNota(r); if (pts > 1) pts = 1; if (pts < 0) pts = 0; } catch (Exception e) { pts = 0; }
}
}
total += pts;
certas.add(pts >= 0.5);
}
}
double nota = (perguntas != null && perguntas.size() > 0) ? (total / perguntas.size()) * 

20 : 0;
if (eFraude) nota = 0;
respostas.put("NOTA_FINAL", String.format("%.2f", nota));
if (eFraude) respostas.put("FRAUDE", "1");

// Guarda a prova com a nota - SO O PROFESSOR VAI VER DEPOIS NO PDF
GerenciadorMaterias.salvarProvaAluno(disciplina, nomeProf, curso, classe, turma, nomeAluno, respostas);
// Limpa o parcial, já foi usado
GerenciadorMaterias.limparRespostasParciais(nomeProf, disciplina, curso, classe, turma, nomeAluno);
// Limpa para o proximo aluno entrar na mesma prova sem ver nada
session.removeAttribute("perguntas_atuais");
session.removeAttribute("prova_lista");
session.removeAttribute("respostas");
%>

<!DOCTYPE html>
<html><head><meta charset="UTF-8">   <title>Prova Entregue</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<link rel="stylesheet" href="zolan-final.css">
<style>
body{font-family:Arial,sans-serif;background:#f2f2f2;display:flex;justify-content:center;padding:40px}
.caixa{background:#fffbe6;max-width:600px;width:100%;padding:30px;border-radius:12px;text-align:center;box-shadow:0 2px 10px #ccc}
.caixa h2{color:#0d2a54;margin:0}
.caixa p{font-size:15px;line-height:1.6;color:#333}
.btn{background:#0d2a54;color:#fff;padding:12px 22px;border:none;border-radius:8px;font-weight:bold;cursor:pointer;text-decoration:none;display:inline-block}
</style></head>
<body>
<div class="caixa">
<h2>✅ Prova Entregue com Sucesso!</h2>

<p>Olá <b><%= nomeAluno %></b></p><p>A tua prova foi entregue e guardada.</p>
<p><b>Não vais ver a nota agora.</b><br>
A nota só vai ser divulgada pelo professor,
quando ele entregar a pauta e a folha em PDF.</p>
<br>
<a class="btn" href="login.jsp">Sair</a>
</div>
</body></html>
