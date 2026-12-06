package prova_2;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardOpenOption;
import java.util.ArrayList;
import java.util.List;
public class GerenciadorArquivo {
public static final String PASTA_BASE = System.getenv("ZOLAN_DATA") != null ? System.getenv("ZOLAN_DATA") : System.getProperty("user.home") + "/zolan-dados/";
public static final String FICHEIRO_PROFESSORES = PASTA_BASE + "/professores.txt";
public static final String FICHEIRO_ADMIN = PASTA_BASE + "/admin.txt";
public static final String FICHEIRO_CURSOS = PASTA_BASE + "/cursos";
public static final String FICHEIRO_CURSOS_TXT = PASTA_BASE + "/cursos.txt";
public static final String PASTA_ESTUDANTES = PASTA_BASE + "/estudantes";
public static final String FICHEIRO_MATERIAS = PASTA_BASE + "/materias.txt";
public static final String FICHEIRO_MATRICULAS = PASTA_BASE + "/matriculas.txt";

public static String normalizar(String s) {
if (s == null) return "";
return s.trim().toLowerCase().replaceAll("\s+", " ");
}

public static String limparNomePasta(String s){
if(s==null) return "geral";
String limpo = s.trim().replaceAll("[\\\\/:*?\"<>|]", "").replaceAll("\\s+", "_");
if(limpo.isEmpty()) return "geral";

return limpo;
}

public static List<String> ler(String caminho) {
try {Path p = Paths.get(caminho);
if (!Files.exists(p)) {
if(caminho.endsWith(".txt")) p = Paths.get(caminho.replace(".txt",""));
else p = Paths.get(caminho+".txt");
if (!Files.exists(p)) return new ArrayList<>();
}
return Files.readAllLines(p, StandardCharsets.UTF_8);
} catch (Exception e) { return new ArrayList<>(); }
}

public static void escrever(String caminho, List<String> linhas) {
try { Files.createDirectories(Paths.get(PASTA_BASE)); Files.write(Paths.get(caminho), linhas,

StandardCharsets.UTF_8); } catch (Exception e) { e.printStackTrace(); }
}

public static void escreverLinha(String caminho,
String linha) {
try { Files.createDirectories(Paths.get(PASTA_BASE)); Files.write(Paths.get(caminho), (linha +
System.lineSeparator()).getBytes(StandardCharsets.UTF_8), StandardOpenOption.CREATE,
StandardOpenOption.APPEND); } catch (Exception e) { e.printStackTrace(); }
}

public static List<String> listarTodosAlunos(){
List<String> todos = new ArrayList<>();
try{
Path base = Paths.get(PASTA_ESTUDANTES);
if(Files.exists(base)){
Files.walk(base).filter(p->p.getFileName().toString().equals("estudantes.txt")).forEach(f->{
try{ todos.addAll(Files.readAllLines(f, StandardCharsets.UTF_8)); }catch(Exception e){}
});
}
if(todos.isEmpty()){todos.addAll(ler(PASTA_BASE + "/alunos"));
todos.addAll(ler(PASTA_BASE + "/alunos.txt"));
}
}catch(Exception e){}
return todos;
}

public static List<String> listarTodosProfessores(){
List<String> lista = ler(FICHEIRO_PROFESSORES);
if(lista.isEmpty()) lista = ler(PASTA_BASE + "/professores");
return lista;

}
}
