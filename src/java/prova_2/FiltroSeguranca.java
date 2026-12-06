package prova_2;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebFilter("/*")
public class FiltroSeguranca implements Filter {
@Override
public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain) throws IOException, ServletException {
HttpServletRequest request = (HttpServletRequest) req;
HttpServletResponse response = (HttpServletResponse) res;
String uri = request.getRequestURI();
String uriLow = uri.toLowerCase();
String ctx = request.getContextPath();

if (uriLow.endsWith("login.jsp") || 

uriLow.endsWith("/login")
|| uriLow.endsWith("index.jsp") || uriLow.endsWith("/")
|| uriLow.contains("/css/") || uriLow.contains("/js/")|| uriLow.contains("/images/")
|| uriLow.contains("/imagens/")|| uriLow.endsWith(".css") || uriLow.endsWith(".js")
|| uriLow.endsWith(".png") || uriLow.endsWith(".jpg")
|| uriLow.endsWith(".jpeg") || uriLow.endsWith(".gif") || uriLow.endsWith(".ico")
|| uriLow.endsWith("cadastroaluno.jsp") || uriLow.endsWith("cadastraraluno")
|| uriLow.endsWith("trocarsenha.jsp") || uriLow.endsWith("trocarsenha")
|| uriLow.endsWith("trocaradmin.jsp") || uriLow.endsWith("trocaradmin")
|| uriLow.endsWith("esquecisenha.jsp") || uriLow.endsWith("esquecisenha")) {
chain.doFilter(req, res);
return;

}

HttpSession session = request.getSession(false);

// ADMIN
if (uriLow.contains("admin.jsp")) {
Object admin = session != null ? (session.getAttribute("admin") != null ? session.getAttribute("admin") : session.getAttribute("adminLogado")) : null;
if (session == null || admin == null) {
System.out.println("FILTRO BLOQUEOU ADMIN -> sem sessao");
response.sendRedirect(ctx + "/login.jsp?erro=seguranca");
return;
}
chain.doFilter(req, res);
return;
}

// PROFESSOR
if (uriLow.contains("professor.jsp") || uriLow.contains("professorupload")
|| uriLow.contains("verprovas.jsp") || uriLow.contains("vermateria.jsp")) {
Object prof = session != null ? (session.getAttribute("professor") != null ? session.getAttribute("professor") : session.getAttribute("professorLogado")) : null;
Object admin = session != null ? session.getAttribute("admin") : null;
if (session == null || (prof == null && admin == null)) {
response.sendRedirect(ctx + "/login.jsp?erro=seguranca");
return;
}
chain.doFilter(req, res);
return;
}

// ALUNO
if (uriLow.contains("aluno.jsp") || uriLow.contains("prova.jsp") || uriLow.contains("fazerprova")
|| uriLow.contains("finalizar") || uriLow.contains("resultado") || uriLow.contains("registrarfraude")) {
if(session==null){
System.out.println("FILTRO ALUNO: session NULL para URI "+uri);
response.sendRedirect(ctx + "/login.jsp?erro=seguranca");
return;
}
Object aluno = session.getAttribute("aluno")!=null ? session.getAttribute("aluno") : session.getAttribute("alunoLogado");
if(aluno==null){
System.out.println("FILTRO ALUNO: sem atributo aluno na sessao. Atributos: "+java.util.Collections.list(session.getAttributeNames()));
response.sendRedirect(ctx + "/login.jsp?erro=seguranca");
return;
}
System.out.println("FILTRO ALUNO LIBERADO: "+aluno+" para "+uri);
chain.doFilter(req, res);
return;
}

chain.doFilter(req, res);
}
@Override public void init(FilterConfig c) throws ServletException {}
@Override public void destroy() {}
}
