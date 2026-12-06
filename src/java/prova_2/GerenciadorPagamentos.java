package prova_2;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardOpenOption;
import java.util.ArrayList;
import java.util.List;

public class GerenciadorPagamentos {
// --- BLOCOS COPIADOS DA GerenciadorMaterias PARA DENTRO DELA ---
private static final String PASTA_BASE = System.getProperty("user.home")+"//zolan-dados/";
private static final String PASTA_ESTUDANTE = PASTA_BASE + "/estudante";
private static final String FICHEIRO_PAGAMENTOS = PASTA_BASE + "/pagamentos.txt";
private static final String FICHEIRO_MES_COBRAR = PASTA_BASE + "/mes_cobrar.txt";
private static final String FICHEIRO_ALUNOS = PASTA_BASE + "/alunos.txt";

private static final String FICHEIRO_CURSOS_DISCIPLINAS = PASTA_BASE + "/cursos_disciplinas.txt";
private static final String FICHEIRO_DISCIPLINAS = PASTA_BASE + "/disciplinas.txt";

private static String limpar(String s) {
if (s == null) return "";
return s.trim().replaceAll("[^a-zA-Z0-9_\\-]", "");
}
private static String normalizar(String s) {
if (s == null) return "";
return s.trim().toLowerCase().replaceAll("\\s+", " ");
}
private static boolean isAlunoTeste(String nome) {
return nome != null && normalizar(nome).equals("aluno teste");
}

private static List<String> lerLinhasInterno(String caminho) {
try {
Path p = Paths.get(caminho);
if (!Files.exists(p)) return new ArrayList<>();
return Files.readAllLines(p);
} catch (Exception e) { return new ArrayList<>(); }
}
private static List<String> getDisciplinasDoCursoInterno(String curso) {
List<String> out = new ArrayList<>();
if (curso == null) return out;
for (String l : lerLinhasInterno(FICHEIRO_CURSOS_DISCIPLINAS)) {
if (l.trim().isEmpty()) continue;
String[] p = l.split(";", -1);
if (p.length >= 2 && normalizar(p[0]).equals(normalizar(curso))) {
for (int i = 1; i < p.length; i++) {
if (!p[i].trim().isEmpty() && !

out.contains(p[i].trim())) out.add(p[i].trim());
}
return out;
}
}
for (String d : lerLinhasInterno(FICHEIRO_DISCIPLINAS)) if (!d.trim().isEmpty()) out.add(d.trim());
return out;
}
private static String nomePastaCurso(String curso) {
List<String> discs = getDisciplinasDoCursoInterno(curso);
if (discs.isEmpty()) return limpar(curso);
StringBuilder sb = new StringBuilder();
sb.append(limpar(curso));
for (String d : discs) sb.append("__").append(limpar(d));
return sb.toString();
}

private static String caminhoPastaTurma(String curso, String classe, String turma) {
return PASTA_ESTUDANTE + "/" + nomePastaCurso(curso) + "/" + limpar(classe) + "" + limpar(turma);
}
private static String[] getDadosAlunoInterno(String nome) {
for (String l : lerLinhasInterno(FICHEIRO_ALUNOS)) {
if (l.trim().isEmpty()) continue;
String[] p = l.split(";", -1);
if (p.length >= 4 && normalizar(p[0]).equals(normalizar(nome))) {
if(p.length == 5) return new String[]{p[0], p[1], p[2], p[3], "Manhã", p[4]};
return p;
}
}
return null;
}

// --- FIM DOS BLOCOS COPIADOS ---

private static List<String> lerLinhas(String caminho) {
return lerLinhasInterno(caminho);
}
private static void escreverLinha(String caminho, String linha) {
try {
Files.createDirectories(Paths.get(PASTA_BASE));
Files.write(Paths.get(caminho), (linha + System.lineSeparator()).getBytes(),
StandardOpenOption.CREATE, StandardOpenOption.APPEND);
} catch (Exception e) { e.printStackTrace(); }
}
public static String caminhoPagamentosTurma(String curso, String classe, String turma) {
return PASTA_ESTUDANTE + "/" + nomePastaCurso(curso) + "/" + limpar(classe) + "_" + limpar(turma) + "/pagamentos.txt";

}
public static String[] getMesACobrar() {
List<String> l = lerLinhas(FICHEIRO_MES_COBRAR);
if (l.isEmpty()) return new String[]{"11", "2026"};
return l.get(0).split(";");
}
public static void salvarMesACobrar(String mes, String ano) {
try {
Files.createDirectories(Paths.get(PASTA_BASE));
Files.write(Paths.get(FICHEIRO_MES_COBRAR), (mes + ";" + ano).getBytes());
} catch (Exception e) { e.printStackTrace(); }
}
public static List<String> carregarPagamentos() {
return lerLinhas(FICHEIRO_PAGAMENTOS);
}
public static List<String> carregarPagamentosDaTurma(String curso, String classe, String turma) {

return lerLinhas(caminhoPagamentosTurma(curso, classe, turma));
}
public static boolean pagouNaTurma(String nome, String curso, String classe, String turma) {
if (isAlunoTeste(nome)) return true;
String[] mes = getMesACobrar();
if (mes == null) return true;
return pagouNaTurma(nome, curso, classe, turma, mes[0], mes.length > 1 ? mes[1] : "2026");
}
public static boolean pagouNaTurma(String nome, String curso, String classe, String turma, String mes, String ano) {
if (isAlunoTeste(nome)) return true;
if (nome == null || mes == null || ano == null) return false;
String chave = nome.trim() + ";" + mes.trim() + ";" + ano.trim();
String chaveNormal = normalizar(chave);

for (String l : lerLinhas(caminhoPagamentosTurma(curso, classe, turma))) {
if (normalizar(l).equals(chaveNormal)) return true;
}
for (String l : lerLinhas(FICHEIRO_PAGAMENTOS)) {
if (normalizar(l).equals(chaveNormal)) return true;
}
return false;
}
public static boolean pagouMesACobrar(String nome) {
if (isAlunoTeste(nome)) return true;
String[] d = getDadosAlunoInterno(nome);
if (d == null) return false;
return pagouNaTurma(nome, d[1], d[2], d[3]);
}
public static void salvarPagamentos(String 

curso, String classe, String turma, String mes, String ano, String[] alunosPagos) {
salvarPagamentosDaTurmaCompleto(curso, classe, turma, "TODOS", mes, ano, alunosPagos);
}
public static void salvarPagamentosDaTurmaCompleto(String curso, String classe, String turma, String periodo, String mes, String ano, String[] alunosPagos) {
try {
if (mes == null || mes.isEmpty()) mes = getMesACobrar()[0];
if (ano == null || ano.isEmpty()) ano = getMesACobrar().length > 1 ? getMesACobrar()[1] : "2026";
Files.createDirectories(Paths.get(caminhoPastaTurma(curso, classe, turma)));
List<String> paraSalvar = new ArrayList<>();
if (alunosPagos != null) {
for (String a : alunosPagos) {
if (a != null && !a.trim().isEmpty()) {
paraSalvar.add(a.trim() + ";" + mes.trim() + ";" + 

ano.trim());
}
}
}
Files.write(Paths.get(caminhoPagamentosTurma(curso, classe, turma)), paraSalvar);
} catch (Exception e) { e.printStackTrace(); }
}
public static void marcarPagamentoNaTurma(String nome, String curso, String classe, String turma, String mes, String ano) {
try {
Files.createDirectories(Paths.get(caminhoPastaTurma(curso, classe, turma)));
String chave = nome + ";" + mes + ";" + ano;
for (String l : lerLinhas(caminhoPagamentosTurma(curso, classe, turma))) {
if (normalizar(l).equals(normalizar(chave))) return;

}
escreverLinha(caminhoPagamentosTurma(curso, classe, turma), chave);
escreverLinha(FICHEIRO_PAGAMENTOS, chave);
} catch (Exception e) { e.printStackTrace(); }
}
public static void desmarcarPagamentoNaTurma(String nome, String curso, String classe, String turma, String mes, String ano) {
try {
String chave = nome + ";" + mes + ";" + ano;
String chaveNormal = normalizar(chave);
Path p = Paths.get(caminhoPagamentosTurma(curso, classe, turma));
if (Files.exists(p)) {
List<String> linhas = Files.readAllLines(p);
List<String> novas = new ArrayList<>();
for (String l : linhas) if (!normalizar(l).equals(chaveNormal)) novas.add(l);

Files.write(p, novas);
}
Path pg = Paths.get(FICHEIRO_PAGAMENTOS);
if (Files.exists(pg)) {
List<String> linhasG = Files.readAllLines(pg);
List<String> novasG = new ArrayList<>();
for (String l : linhasG) if (!normalizar(l).equals(chaveNormal)) novasG.add(l);
Files.write(pg, novasG);
}
} catch (Exception e) {}
}
}
