package prova_2;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.OutputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;


public class FiguraServlet extends HttpServlet {

// BLOCO COPIADO DA GerenciadorMaterias PARA DENTRO DELA
private static final String PASTA_BASE = System.getProperty("user.home")+"//zolan-dados/";
private static final String PASTA_FIGURAS = PASTA_BASE + "/figuras";

protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws 

ServletException, IOException {
String nome = req.getPathInfo();
if (nome == null || nome.contains("..") || nome.trim().isEmpty()) { resp.sendError(404); return; }
String nomeLimpo = nome.startsWith("/") ? nome.substring(1) : nome;
String home = System.getProperty("user.home");
Path pHome = Paths.get(home, "zolan-data", "figuras", nomeLimpo);
Path pMaterias = null;
try { pMaterias = Paths.get(PASTA_FIGURAS, nomeLimpo); } catch (Exception e) {}
Path pWeb = null;
try { String real = getServletContext().getRealPath("/figuras/" + nomeLimpo); if (real != null) pWeb = Paths.get(real); } catch (Exception e) {}
Path alvo = null;
if (Files.exists(pHome)) alvo = pHome;
else if (pMaterias != null && 

Files.exists(pMaterias)) alvo = pMaterias;
else if (pWeb != null && Files.exists(pWeb)) alvo = pWeb;
if (alvo == null || !Files.exists(alvo)) { resp.sendError(404); return; }
String ct = getServletContext().getMimeType(alvo.toString());
if (ct == null) {
String lower = alvo.toString().toLowerCase();
if (lower.endsWith(".png")) ct = "image/png";
else if (lower.endsWith(".gif")) ct = "image/gif";
else if (lower.endsWith(".webp")) ct = "image/webp";
else ct = "image/jpeg";
}
resp.setContentType(ct);
resp.setHeader("Cache-Control", "public, max-age=86400");
resp.setContentLengthLong(Files.size(alvo));
try (OutputStream out = resp.getOutputStream()) 

{ Files.copy(alvo, out); }
}
}
