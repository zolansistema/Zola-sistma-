<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
HttpSession sess = request.getSession(false);
if(sess!=null && sess.getAttribute("professorLogado")!=null){
response.sendRedirect("admin.jsp");
} else {
response.sendRedirect("login.jsp");
}
%>
