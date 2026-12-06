<%@page contentType="text/html" pageEncoding="UTF-8" %>
<%@page import="java.nio.file.Files,java.nio.file.Paths,java.util.List" %>
<% String prof = (String) session.getAttribute("professorLogado");
    if (prof == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String caminho = java.net.URLDecoder.decode(request.getParameter("caminho"), "UTF-8");
    List<String> linhas = Files.readAllLines(Paths.get(caminho));%>
<!DOCTYPE html><html><head><meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
@media (max-width: 768px){
div[style*="max-width: 1100px"], div[style*="max-width: 1250px"]{
width:100% !important;
padding:10px !important;
}
}
</style>
     <title>Ver Elaborada</title></head>
    
    <body style="font-family:Arial;background:#f8fafc;padding:20px">
        
        <a href="professor.jsp" style="background:#0f172a;color:#fff;padding:9px 16px;border-radius:10px;text-

           decoration:none">← Voltar</a>
        <h2>Prova: <%= caminho%></h2>
        <div style="background:#fff;padding:20px;border-radius:12px;white-space:pre-wrap;border:1px solid #e2e8f0"><% for (String l : linhas) {%><%= l%><br><% }%></div>
    </body></html>
