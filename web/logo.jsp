<%@page import="java.nio.file.*" %>
<%@page import="java.io.*" %>
<%
response.setContentType("image/png");
try {
Path pastaLogo = Paths.get(System.getProperty("user.home") + "/zolan-data/logo");
Path logo = null;
if (Files.exists(pastaLogo)) {
try (java.util.stream.Stream<Path> s = Files.list(pastaLogo)) {
logo = s.filter(f -> !Files.isDirectory(f)).findFirst().orElse(null);
}
}
if (logo == null) {
Path p1 = Paths.get(System.getProperty("user.home") + "/zolan-data/logo.png");
Path p2 = 

Paths.get(System.getProperty("user.home") + "/zolan-data/logo.jpg");
if (Files.exists(p1)) logo = p1;
else if (Files.exists(p2)) logo = p2;
}
if (logo != null && Files.exists(logo)) {
String nome = logo.getFileName().toString().toLowerCase();
if (nome.endsWith(".jpg") || nome.endsWith(".jpeg")) response.setContentType("image/jpeg");
else if (nome.endsWith(".png")) response.setContentType("image/png");
Files.copy(logo, response.getOutputStream());
} else {
response.sendError(404);
}
} catch(Exception e){ response.sendError(404); }
%>
