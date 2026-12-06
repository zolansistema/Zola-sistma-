package prova_2;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet({"/AdminServlet", "/admin"})
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 1024 * 1024 * 20,
        maxRequestSize = 1024 * 1024 * 30)


public class AdminServlet extends HttpServlet {
private boolean isAdminLogado(HttpSession s){
if(s==null) return false;
if("1".equals(String.valueOf(s.getAttribute("isDev")))) return true;
if(s.getAttribute("adminLogado")!=null) return true;

if(s.getAttribute("admin_nome")!=null) return true;
Object tipo=s.getAttribute("tipoLogado");
if(tipo!=null){ String t=String.valueOf(tipo).toLowerCase(); if(t.contains("admin")||t.equals("zolan")) return true; }
return false;
}
protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException, jakarta.servlet.ServletException {
if(!isAdminLogado(req.getSession(false))){ resp.sendRedirect("login.jsp?erro=seguranca"); return; }
resp.sendRedirect("admin.jsp");
}
protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException, jakarta.servlet.ServletException {
req.setCharacterEncoding("UTF-8");

HttpSession s=req.getSession(false);
if(!isAdminLogado(s)){ resp.sendRedirect("login.jsp?erro=seguranca"); return; }
String acao=req.getParameter("acao"); if(acao==null||acao.trim().isEmpty()) acao=req.getParameter("tipo"); if(acao==null) acao=""; acao=acao.trim();
try{
switch(acao){
case "epoca":{
String di=req.getParameter("dataInicio"); String df=req.getParameter("dataFim");
if(di==null||df==null||di.isEmpty()||df.isEmpty()) setMsg(s,"Escolhe a data de inicio e de fim.");
else{
try{
java.time.LocalDate ini=java.time.LocalDate.parse(di); java.time.LocalDate fim=java.time.LocalDate.parse(df); 

java.time.LocalDate hoje=java.time.LocalDate.now();
if(fim.isBefore(ini)) setMsg(s,"ERRO: A data de FIM nao pode ser antes da data de INICIO.");
else if(fim.isBefore(hoje)) setMsg(s,"ERRO: A epoca ja terminou!");
else if(ini.isBefore(hoje)) setMsg(s,"ERRO: A data de INICIO ja passou.");
else{ GerenciadorAdmin.salvarEpoca(di,df); setMsg(s,"Epoca de Provas definida: "+di+" a "+df); }
}catch(Exception e){ setMsg(s,"Data invalida."); }
}
break;
}
case "permissao":{
String n=req.getParameter("nomeProf"); String ate=req.getParameter("ateData");
if(n==null||n.trim().isEmpty()||ate==null||ate.trim().isEmpty()) setMsg(s,"Escolhe o professor e a data.");

else{ GerenciadorAdmin.darPermissaoExtra(n,ate); setMsg(s,"Permissao extra dada a "+n+" ate "+ate); }
break;
}
case "remover_permissao":{
String p=req.getParameter("permissao"); if(p!=null){ GerenciadorAdmin.removerPermissao(p); setMsg(s,"Permissao removida: "+p); }
break;
}
case "cadastrar_aluno": case "cadastrarAluno":{
String n=req.getParameter("nomeAluno"); if(n==null) n=req.getParameter("nome");
String c=req.getParameter("curso"); String cl=req.getParameter("classe"); String t=req.getParameter("turma"); String senha=req.getParameter("senha"); if(senha==null) senha="";
if(n!=null&&!n.trim().isEmpty()&&c!=null&&!

c.trim().isEmpty()){
boolean ok=GerenciadorAdmin.cadastrarAlunoComSenha(n.trim(),c.trim(),cl==null?"":cl.trim(),t==null?"":t.trim(),senha.trim());
if(ok) setMsg(s,"Estudante cadastrado: "+n.trim()); else setMsg(s,"Estudante ja existe: "+n.trim());
} else setMsg(s,"Preenche o nome e o curso do Estudante.");
break;
}
case "eliminar_aluno":{
String p=req.getParameter("alunoCompleto"); if(p==null||p.trim().isEmpty()) p=req.getParameter("nomeAluno");
if(p!=null&&!p.trim().isEmpty()){ GerenciadorAdmin.eliminarAluno(p); setMsg(s,"Estudante eliminado: "+p.split(";")[0].trim()); }
break;
}

case "cadastrar_prof": case "cadastrarProfessor":{
String n=req.getParameter("nomeProf"); if(n==null) n=req.getParameter("nome");
String cu=juntar(req, "curso", "novo_curso"); String di=juntar(req, "disciplina", "novo_disciplina"); String cl=juntar(req, "classe", "novo_classe"); String tu=juntar(req, "turma", "novo_turma"); String pe=juntar(req, "periodo", "novo_periodo"); if(pe.isEmpty()) pe="Manhã";
if(n==null||n.trim().isEmpty()||di.isEmpty()){ setMsg(s,"Preenche o nome e a disciplina."); }
else{
int cad=0; for(String c1: cu.split(",")) for(String d1: di.split(",")) for(String cl1: cl.split(",")) for(String t1: tu.split(",")) for(String pe1: pe.split(",")){
if(c1.trim().isEmpty()||d1.trim().isEmpty()||cl1.trim().isEmpty()||t1.trim().isEmpty()||pe1.trim().isEmpty()) continue;
if(GerenciadorAdmin.cadastrarProfessorCompleto(n.trim(),c1.trim(),d1.trim(),cl1.trim(),t1.trim(),pe1.trim())) cad++;
}
setMsg(s,"Professor "+n+" cadastrado! Total: "+cad);
}
break;
}
case "eliminar_prof": case "eliminarProfessor":{
String p=req.getParameter("profCompleto"); if(p==null) p=req.getParameter("nomeProf");
if(p!=null&&!p.trim().isEmpty()){ GerenciadorAdmin.eliminarProfessor(p); setMsg(s,"Professor eliminado: "+p); }
break;
}
case "cadastrar_curso": case "cadastrarCurso":{
String nomeC=req.getParameter("nomeCurso"); String cl=req.getParameter("classe"); String tu=req.getParameter("turma"); String per=req.getParameter("periodo"); String 

di=req.getParameter("disciplina");
if(cl==null||cl.trim().isEmpty()){ String[] vals=req.getParameterValues("curso_classe"); if(vals!=null) cl=String.join(", ",vals); }
if(tu==null||tu.trim().isEmpty()){ String[] vals=req.getParameterValues("curso_turma"); if(vals!=null) tu=String.join(", ",vals); }
if(per==null||per.trim().isEmpty()){ String[] vals=req.getParameterValues("curso_periodo"); if(vals!=null) per=String.join(", ",vals); }
if(nomeC==null||nomeC.trim().isEmpty()){ setMsg(s,"Escreve o nome do curso."); break; }
String gravar=nomeC.trim()+";"+(cl==null?"":cl.trim())+";"+(tu==null?"":tu.trim())+";"+(per==null?"":per.trim())+";"+(di==null?"":di.trim());
setMsg(s, GerenciadorAdmin.adicionarCurso(gravar));
break;
}
case "eliminar_curso": case "eliminarCurso":{
String c=req.getParameter("nomeCurso"); if(c!=null&&!c.trim().isEmpty()){ GerenciadorAdmin.eliminarCurso(c.trim()); setMsg(s,"Curso eliminado: "+c); }
break;
}
case "logo": case "uploadLogo":{
Part logo=getPartSeguro(req,"logo","arquivo");
if(logo==null||logo.getSize()==0){ setMsg(s,"Escolhe um logo."); break; }
String nomeInst=req.getParameter("nomeInstituto"); 
if(nomeInst!=null&&!nomeInst.trim().isEmpty());
GerenciadorAdmin.salvarNomeInstituto(nomeInst.trim());
try{ GerenciadorAdmin.salvarLogo(logo.getInputStream()); setMsg(s,"Logo atualizado!"); }catch(Exception e){ setMsg(s,"Erro: "+e.getMessage()); }
break;
}
default: setMsg(s,"Acao desconhecida: "+acao); 

break;
}
}catch(Exception e){ e.printStackTrace(); setMsg(s,"Erro: "+e.getMessage()); }
resp.sendRedirect("admin.jsp");
}
private String juntar(HttpServletRequest req, String p1, String p2){
String v=req.getParameter(p1); if(v!=null&&!v.trim().isEmpty()) return v;
String[] arr=req.getParameterValues(p2); if(arr==null) return "";
return String.join(", ", arr);
}
private void setMsg(HttpSession s, String msg){ s.setAttribute("msg",msg); s.setAttribute("msgAdmin",msg); }
private Part getPartSeguro(HttpServletRequest req, String n1, String n2){
try{ Part p=req.getPart(n1); if(p!=null&&p.getSize()>0) return p; }catch(Exception 

e){}
try{ Part p2=req.getPart(n2); if(p2!=null&&p2.getSize()>0) return p2; }catch(Exception e){}
return null;
}
}
