package prova_2;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;


@WebServlet("/login")
public class Login extends HttpServlet {
protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
req.setCharacterEncoding("UTF-8");
String tipo = req.getParameter("tipo");
String usuario = req.getParameter("usuario") != null ? req.getParameter("usuario").trim() : "";
String senha = req.getParameter("senha") != null ? req.getParameter("senha").trim() : "";
if(tipo==null) tipo="aluno";

if("aluno".equalsIgnoreCase(tipo)){
String[] dados = GerenciadorLogin.getDadosAluno(usuario);
if(dados==null){

resp.sendRedirect("login.jsp?erro=Estudante nao encontrado: " + usuario);
return;
}
if(GerenciadorLogin.verificarSenhaAluno(usuario, senha)){
HttpSession s = req.getSession();
s.setAttribute("aluno", dados[0]);
s.setAttribute("alunoLogado", dados[0]);
s.setAttribute("nome", dados[0]);
s.setAttribute("tipo", "aluno");
s.setAttribute("curso", dados.length>1?dados[1]:"");
s.setAttribute("classe", dados.length>2?dados[2]:"");
s.setAttribute("turma", dados.length>3?dados[3]:"");
s.setAttribute("periodo", dados.length>4?dados[4]:"");
resp.sendRedirect("aluno.jsp");
} else {

resp.sendRedirect("login.jsp?erro=Senha errada para estudante.");
}
} else if("professor".equalsIgnoreCase(tipo)){
String[] dados = GerenciadorLogin.getDadosProfessor(usuario);
if(dados==null){
resp.sendRedirect("login.jsp?erro=Professor nao encontrado: " + usuario);
return;
}
if(GerenciadorLogin.verificarSenhaProfessor(usuario, senha)){
HttpSession s = req.getSession();
s.setAttribute("professor", dados[0]);
s.setAttribute("professorLogado", dados[0]);
s.setAttribute("nome", dados[0]);
s.setAttribute("tipo", "professor");
resp.sendRedirect("professor.jsp");
} else {
resp.sendRedirect("login.jsp?erro=Senha errada para professor.");
}
} else {
if(GerenciadorLogin.verificarAdmin(usuario, senha)){
HttpSession s = req.getSession();
s.setAttribute("admin", usuario);
s.setAttribute("adminLogado", usuario);
s.setAttribute("nome", usuario);
s.setAttribute("tipo", "admin");
resp.sendRedirect("admin.jsp");
} else {
resp.sendRedirect("login.jsp?erro=Admin invalido");
}
}
}
}
