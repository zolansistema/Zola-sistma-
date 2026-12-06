package prova_2;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardOpenOption;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
public class GerenciadorTransicaoAlunos {

// CAMINHOS PRÓPRIOS - NÃO USA GerenciadorMaterias
public static final String PASTA_BASE = System.getProperty("user.home") + "//zolan-dados/";
public static final String FICHEIRO_ALUNOS = PASTA_BASE + "/alunos.txt";
public static final String FICHEIRO_ANO = PASTA_BASE + "/ano_lectivo.txt";

public static List<String> getAlunos() {
try { Path p = Paths.get(FICHEIRO_ALUNOS); if (!Files.exists(p)) return new ArrayList<>(); return Files.readAllLines(p); } catch (Exception e) { return new ArrayList<>(); }

}
public static void salvarAlunos(List<String> alunos) {
try { Files.createDirectories(Paths.get(PASTA_BASE)); Files.write(Paths.get(FICHEIRO_ALUNOS), alunos); } catch (Exception e) {}
}

private static String[] parseAluno(String linha) {
if (linha == null) return null;
String[] p = linha.split(";", -1);
if (p.length < 4) return null;
String nome = p[0].trim(); String curso = p.length > 1 ? p[1].trim() : ""; String classe = p.length > 2 ? p[2].trim() : ""; String turma = p.length > 3 ? p[3].trim() : "";
String senha = "1234"; String periodo = "Manhã";
if (p.length == 5) senha = p[4].trim();
else if (p.length >= 6) {
String c4 = p[4].trim(); String c5 = p[5].trim();

boolean c4IsPeriodo = c4.equalsIgnoreCase("Manhã") || c4.equalsIgnoreCase("Manha") || c4.equalsIgnoreCase("Tarde") || c4.equalsIgnoreCase("Noite");
if (c4IsPeriodo) { periodo = c4; senha = c5.isEmpty() ? "1234" : c5; } else { senha = c4.isEmpty() ? "1234" : c4; periodo = c5.isEmpty() ? "Manhã" : c5; }
}
if (periodo.equalsIgnoreCase("Manha")) periodo = "Manhã";
return new String[]{nome, curso, classe, turma, senha, periodo};
}

public static void definirAnoLectivo(String inicio, String fim) {
try { Files.createDirectories(Paths.get(PASTA_BASE)); Files.write(Paths.get(FICHEIRO_ANO), (inicio + 

";" + fim).getBytes(), StandardOpenOption.CREATE, StandardOpenOption.TRUNCATE_EXISTING); } catch (Exception e) {}
}
public static String getAnoLectivo() {
try { Path p = Paths.get(FICHEIRO_ANO); if (!Files.exists(p)) return ""; return new String(Files.readAllBytes(p)).trim(); } catch (Exception e) { return ""; }
}

public static synchronized String transitarTurma(String novaClasse, String novaTurmaLetra, String novoPeriodo, String novoCurso,
String[] alunosMarcados, String[] reprovados, String modo) {
try {
Set<String> setMarcados = new HashSet<>();
if (alunosMarcados != null) for (String s : 

alunosMarcados) if (s != null) setMarcados.add(s.trim().toLowerCase());
Set<String> setReprovados = new HashSet<>();
if (reprovados != null) for (String s : reprovados) if (s != null) setReprovados.add(s.trim().toLowerCase());
boolean modoTodos = "TODOS".equalsIgnoreCase(modo);
List<String> listaOriginal = getAlunos();
List<String> novaLista = new ArrayList<>();
int transitados = 0, reprovadosQtd = 0, permanecem = 0;

for (String linha : listaOriginal) {
String[] d = parseAluno(linha);
if (d == null) { novaLista.add(linha); continue; }
String nome = d[0], curso = d[1], classe = d[2], turma = d[3], senha = d[4], periodo = d[5];
if (nome.isEmpty()) { novaLista.add(linha); continue; }

if (modoTodos) {
if (setReprovados.contains(nome.toLowerCase())) {
novaLista.add(nome + ";" + curso + ";" + classe + ";" + turma + ";" + senha + ";" + periodo); reprovadosQtd++;
} else {
String nCurso = (novoCurso == null || novoCurso.isEmpty()) ? curso : novoCurso;
String nPeriodo = (novoPeriodo == null || novoPeriodo.isEmpty()) ? periodo : novoPeriodo;
novaLista.add(nome + ";" + nCurso + ";" + novaClasse + ";" + novaTurmaLetra + ";" + senha + ";" + nPeriodo); transitados++;
}
} else {
if (!setMarcados.contains(nome.toLowerCase())) {
novaLista.add(nome + ";" + curso + ";" + classe + ";" + turma + ";" + senha + ";" + periodo); permanecem++;

} else {
if (setReprovados.contains(nome.toLowerCase())) {
novaLista.add(nome + ";" + curso + ";" + classe + ";" + turma + ";" + senha + ";" + periodo); reprovadosQtd++;
} else {
String nCurso = (novoCurso == null || novoCurso.isEmpty()) ? curso : novoCurso;
String nPeriodo = (novoPeriodo == null || novoPeriodo.isEmpty()) ? periodo : novoPeriodo;
novaLista.add(nome + ";" + nCurso + ";" + novaClasse + ";" + novaTurmaLetra + ";" + senha + ";" + nPeriodo); transitados++;
}
}
}
}
salvarAlunos(novaLista);
return "✅ Transitados: " + transitados + " | Reprovados: " + reprovadosQtd + " | Permanecem: " + permanecem;
} catch (Exception e) { return "❌ ERRO: " + e.getMessage(); }
}
}
