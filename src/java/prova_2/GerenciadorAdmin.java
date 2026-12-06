package prova_2;
import java.io.File;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;

public class GerenciadorAdmin {

// ============ CAMINHOS ============
public static String PASTA_BASE = System.getProperty("user.home") + "//zolan-dados/";
public static final String FICHEIRO_ALUNOS = PASTA_BASE + "alunos.txt";
public static final String FICHEIRO_PROFESSORES = PASTA_BASE + "professores.txt";
public static final String FICHEIRO_CURSOS = PASTA_BASE + "cursos.txt";
public static final String FICHEIRO_EPOCA = PASTA_BASE + "epoca.txt";
public static final String FICHEIRO_PERMISSOES = PASTA_BASE + "permissoes.txt";
public static final String FICHEIRO_TIPOS = PASTA_BASE + "tipos_permitidos.txt";
public static final String FICHEIRO_TRIMESTRES = PASTA_BASE + "trimestres_permitidos.txt";
public static final String FICHEIRO_EXTRAS = PASTA_BASE + "extras.txt";
public static final String FICHEIRO_ANO = PASTA_BASE + "ano_lectivo.txt";
public static final String FICHEIRO_INSTITUTO = PASTA_BASE + "instituto.txt";
public static final String FICHEIRO_ADMINS = PASTA_BASE + "admins.txt";
public static final String FICHEIRO_DISCIPLINAS = PASTA_BASE + "disciplinas.txt";
public static final String FICHEIRO_RESETS = PASTA_BASE + "pedidos_reset.txt";
public static final String PASTA_PROVAS = PASTA_BASE + "provas/";
public static final String PASTA_FIGURAS = PASTA_BASE + "figuras/";

// ============ BASE ============
private static List<String> ler(String caminho) {
try {
Path p = Paths.get(caminho);
if (!Files.exists(p)) return new ArrayList<>();
return Files.readAllLines(p);
} catch (Exception e) {
return new ArrayList<>();
}
}

private static void escrever(String caminho, List<String> linhas) {
try {
Files.createDirectories(Paths.get(caminho).getParent());
Files.write(Paths.get(caminho), linhas);
} catch (Exception e) {

e.printStackTrace();
}
}

public static void inicializarSistema() {
try {
Files.createDirectories(Paths.get(PASTA_BASE));
Files.createDirectories(Paths.get(PASTA_PROVAS));
Files.createDirectories(Paths.get(PASTA_FIGURAS));
} catch (Exception e) {
}
}

// ============ METODOS QUE FALTAVAM PARA JSP ORIGINAL ============
public static boolean temLogo() {
return Files.exists(Paths.get(PASTA_BASE + "logo.jpg"));
}


public static String getNomeInstituto() {
List<String> l = ler(FICHEIRO_INSTITUTO);
return l.isEmpty() ? "Instituto Zolan" : l.get(0);
}

public static List<String> getDisciplinasCadastradas() {
return ler(FICHEIRO_DISCIPLINAS);
}

public static List<String> carregarPedidosReset() {
return ler(FICHEIRO_RESETS);
}

public static void aprovarReset(String tipo, String nome, String novaSenha) {
if (tipo.equalsIgnoreCase("aluno") || tipo.equalsIgnoreCase("prof")) {
tipo = tipo.toLowerCase();

}
if (tipo.contains("aluno")) {
resetarSenhaAluno(nome, novaSenha);
} else if (tipo.contains("prof")) {
List<String> profs = getProfessores();
List<String> novos = new ArrayList<>();
for (String l : profs) {
String[] p = l.split(";", -1);
if (p[0].trim().equalsIgnoreCase(nome.trim())) {
String resto = p.length > 1 ? String.join(";", Arrays.copyOfRange(p, 1, 5)) : "";
String per = p.length > 5 ? p[5] : "Manhã";
String senhaFinal = (novaSenha != null && !novaSenha.isEmpty()) ? novaSenha : "1234";
novos.add(p[0] + ";" + resto + ";" + per + ";" + senhaFinal + ";SIM");
} else {
novos.add(l);
}
}
escrever(FICHEIRO_PROFESSORES, novos);
}

removerPedidoReset(tipo, nome);
}

public static void removerDisciplinaDoCurso(String nomeCurso, String classeAlvo, String turmaAlvo, String periodoAlvo, String disciplinaRemover) {
List<String> cursos = carregarCursos();
List<String> novos = new ArrayList<>();
for (String l : cursos) {
String[] pc = l.split(";", -1);
String n = pc.length > 0 ? pc[0].trim() : "";
String cl = pc.length > 1 ? pc[1].trim() : "";
String tu = pc.length > 2 ? pc[2].trim() : "";
String pe = pc.length >= 5 ? pc[3].trim() : "";
String di = pc.length >= 5 ? pc[4].trim() : (pc.length == 4 ? pc[3].trim() : "");

if (n.equalsIgnoreCase(nomeCurso.trim()) && cl.equalsIgnoreCase(classeAlvo.trim())
&& tu.equalsIgnoreCase(turmaAlvo.trim()) && 

pe.equalsIgnoreCase(periodoAlvo.trim())) {

List<String> ds = new ArrayList<>(Arrays.asList(di.split(",")));
ds.removeIf(s -> s.trim().equalsIgnoreCase(disciplinaRemover.trim()));
String novoDi = String.join(",", ds);
if (!novoDi.trim().isEmpty()) {
novos.add(n + ";" + cl + ";" + tu + ";" + pe + ";" + novoDi);
}
} else {
novos.add(l);
}
}
escrever(FICHEIRO_CURSOS, novos);
}

public static void editarAluno(String antigo, String novoNome, String curso, String classe, 

String turma, String periodo, String novaSenha) {
List<String> alunos = getAlunos();
List<String> novos = new ArrayList<>();
for (String l : alunos) {
String[] pp = l.split(";", -1);
if (pp[0].trim().equalsIgnoreCase(antigo.trim())) {
String senha = (novaSenha != null && !novaSenha.isEmpty()) ? novaSenha : (pp.length > 4 ? pp[4] : "1234");
String per = (periodo != null && !periodo.isEmpty()) ? periodo : (pp.length > 5 ? pp[5] : "Manhã");
novos.add(novoNome + ";" + curso + ";" + classe + ";" + turma + ";" + senha + ";" + per);
} else {
novos.add(l);
}
}
escrever(FICHEIRO_ALUNOS, novos);
}

// ============ ABA ALUNOS ============
public static List<String> getAlunos() {
return ler(FICHEIRO_ALUNOS);
}

public static int getTotalAlunos() {
return getAlunos().size();
}

public static boolean cadastrarAlunoComSenha(String nome, String curso, String classe, String turma, String senha) {
List<String> alunos = getAlunos();
for (String l : alunos) {
if (l.split(";")[0].trim().equalsIgnoreCase(nome.trim())) return false;
}
if (senha == null || senha.isEmpty()) senha = "1234";
alunos.add(nome + ";" + curso + ";" + classe + ";" + turma + ";" + senha + ";Manhã");
escrever(FICHEIRO_ALUNOS, alunos);
return true;
}

public static void eliminarAluno(String p) {
List<String> alunos = getAlunos();
List<String> novos = alunos.stream()
.filter(l -> !l.equals(p) && !l.split(";")[0].trim().equalsIgnoreCase(p.split(";")[0].trim()))
.collect(Collectors.toList());
escrever(FICHEIRO_ALUNOS, novos);
}

public static void resetarSenhaAluno(String nome, String nova) {
List<String> alunos = getAlunos();
List<String> novos = new ArrayList<>();
for (String l : alunos) {
String[] pp = l.split(";", -1);
if (pp[0].trim().equalsIgnoreCase(nome.trim())) {
String curso = pp.length > 1 ? pp[1] : "";

String classe = pp.length > 2 ? pp[2] : "";
String turma = pp.length > 3 ? pp[3] : "";
String senha = (nova != null && !nova.isEmpty()) ? nova : "1234";
String periodo = pp.length > 5 ? pp[5] : "Manhã";
novos.add(pp[0] + ";" + curso + ";" + classe + ";" + turma + ";" + senha + ";" + periodo);
} else {
novos.add(l);
}
}
escrever(FICHEIRO_ALUNOS, novos);
}

// ============ ABA PROFESSORES ============
public static List<String> getProfessores() {
return ler(FICHEIRO_PROFESSORES);
}

public static List<String> carregarProfessores() {

return getProfessores();
}

public static int getTotalProfessores() {
return getProfessores().size();
}

public static void salvarProfessores(List<String> lista) {
escrever(FICHEIRO_PROFESSORES, lista);
}

public static boolean cadastrarProfessorCompleto(String nome, String curso, String disc, String classe, String turma, String periodo) {
List<String> profs = getProfessores();
for (String l : profs) {
String[] p = l.split(";", -1);
if (p.length >= 5 && p[0].trim().equalsIgnoreCase(nome.trim())

&& p[1].trim().equalsIgnoreCase(curso.trim())
&& p[2].trim().equalsIgnoreCase(disc.trim())
&& p[3].trim().equalsIgnoreCase(classe.trim())
&& p[4].trim().equalsIgnoreCase(turma.trim())) {
return false;
}
}
profs.add(nome + ";" + curso + ";" + disc + ";" + classe + ";" + turma + ";" + periodo + ";1234;SIM");
escrever(FICHEIRO_PROFESSORES, profs);
return true;
}

public static void editarProfessorComSenha(String antigo, String novo, String curso, String disc, String classe, String turma, String periodo, String senha) {
List<String> profs = getProfessores();
List<String> novos = new ArrayList<>();
for (String l : profs) {
if (l.split(";")

[0].trim().equalsIgnoreCase(antigo.trim())) {
novos.add(novo + ";" + curso + ";" + disc + ";" + classe + ";" + turma + ";" + periodo + ";" + senha + ";SIM");
} else {
novos.add(l);
}
}
escrever(FICHEIRO_PROFESSORES, novos);
}

public static void eliminarProfessor(String p) {
List<String> profs = getProfessores();
List<String> novos = profs.stream()
.filter(l -> !l.equals(p) && !l.split(";")[0].trim().equalsIgnoreCase(p.trim()))
.collect(Collectors.toList());
escrever(FICHEIRO_PROFESSORES, novos);
}

public static void resetarSenhaProfessor(String nome) {

List<String> profs = getProfessores();
List<String> novos = new ArrayList<>();
for (String l : profs) {
String[] p = l.split(";", -1);
if (p[0].trim().equalsIgnoreCase(nome.trim())) {
String resto = p.length > 1 ? String.join(";", Arrays.copyOfRange(p, 1, 5)) : "";
String per = p.length > 5 ? p[5] : "Manhã";
novos.add(p[0] + ";" + resto + ";" + per + ";1234;SIM");
} else {
novos.add(l);
}
}
escrever(FICHEIRO_PROFESSORES, novos);
}

// ============ ABA CURSOS ============
public static List<String> carregarCursos() {
return ler(FICHEIRO_CURSOS);
}


public static String adicionarCurso(String gravar) {
List<String> cursos = carregarCursos();
String[] g = gravar.split(";", -1);
for (String c : cursos) {
String[] pc = c.split(";", -1);
if (pc.length >= 4 && pc[0].trim().equalsIgnoreCase(g[0].trim())
&& pc[1].trim().equalsIgnoreCase(g[1].trim())
&& pc[2].trim().equalsIgnoreCase(g[2].trim())
&& pc[3].trim().equalsIgnoreCase(g[3].trim())) {
return "ERRO: Choque - já existe " + gravar;
}
}
cursos.add(gravar);
escrever(FICHEIRO_CURSOS, cursos);
return "Curso cadastrado: " + g[0];
}

public static void eliminarCurso(String nome) {

List<String> novos = carregarCursos().stream()
.filter(l -> !l.split(";")[0].trim().equalsIgnoreCase(nome.trim()))
.collect(Collectors.toList());
escrever(FICHEIRO_CURSOS, novos);
}

public static void eliminarCursoEspecifico(String nome, String classe, String turma, String periodo) {
List<String> cursos = carregarCursos();
List<String> novos = new ArrayList<>();
for (String l : cursos) {
String[] pc = l.split(";", -1);
if (pc.length >= 4 && pc[0].trim().equalsIgnoreCase(nome.trim())
&& pc[1].trim().equalsIgnoreCase(classe.trim())
&& pc[2].trim().equalsIgnoreCase(turma.trim())
&& pc[3].trim().equalsIgnoreCase(periodo.trim())) {
continue;

}
novos.add(l);
}
escrever(FICHEIRO_CURSOS, novos);
}

public static void limparTodosCursos() {
escrever(FICHEIRO_CURSOS, new ArrayList<>());
}

public static void adicionarDisciplina(String d) {
List<String> discs = ler(FICHEIRO_DISCIPLINAS);
if (!discs.contains(d.trim())) {
discs.add(d.trim());
escrever(FICHEIRO_DISCIPLINAS, discs);
}
}

// ============ EPOCA / PERMISSÃO / GLOBAL / ANO / PROVAS / INSTITUTO ============

public static void salvarEpoca(String di, String df) {
escrever(FICHEIRO_EPOCA, Arrays.asList(di + ";" + df));
}

public static String[] getEpoca() {
List<String> l = ler(FICHEIRO_EPOCA);
if (l.isEmpty()) return null;
String[] p = l.get(0).split(";");
return p.length >= 2 ? p : null;
}

public static List<String> carregarPermissoes() {
return ler(FICHEIRO_PERMISSOES);
}

public static void darPermissaoExtra(String nome, String ate) {
List<String> p = carregarPermissoes();
p.removeIf(s -> s.split(";")[0].equalsIgnoreCase(nome));

p.add(nome + ";" + ate);
escrever(FICHEIRO_PERMISSOES, p);
}

public static void removerPermissao(String linha) {
List<String> p = carregarPermissoes();
p.removeIf(s -> s.equals(linha) || s.split(";")[0].equalsIgnoreCase(linha.split(";")[0]));
escrever(FICHEIRO_PERMISSOES, p);
}

public static List<String> getTiposPermitidos() {
return ler(FICHEIRO_TIPOS);
}

public static List<String> getTrimestresPermitidos() {
return ler(FICHEIRO_TRIMESTRES);
}

public static List<String> getExtras() {
return ler(FICHEIRO_EXTRAS);
}

public static void salvarTiposGlobais(String[] tipos, String[] trims) {
if (tipos != null) escrever(FICHEIRO_TIPOS, Arrays.asList(tipos));
if (trims != null) escrever(FICHEIRO_TRIMESTRES, Arrays.asList(trims));
}

public static void adicionarExtraMulti(String prof, String trims, String tipos, String data) {
List<String> e = getExtras();
e.add(prof + ";" + trims + ";" + tipos + ";" + data);
escrever(FICHEIRO_EXTRAS, e);
}

public static void removerExtra(String linha) {

List<String> e = getExtras();
e.remove(linha);
escrever(FICHEIRO_EXTRAS, e);
}

public static String getAnoLectivo() {
List<String> l = ler(FICHEIRO_ANO);
return l.isEmpty() ? "" : String.join(" a ", l);
}

public static void definirAnoLectivo(String ini, String fim) {
escrever(FICHEIRO_ANO, Arrays.asList(ini + ";" + fim));
}

public static int eliminarTodasProvas() {
int t = 0;
try {
File[] fs = new File(PASTA_PROVAS).listFiles();
if (fs != null) for (File f : fs) { f.delete(); t++; }

File[] ff = new File(PASTA_FIGURAS).listFiles();
if (ff != null) for (File f : ff) f.delete();
} catch (Exception e) {
}
return t;
}

public static void salvarNomeInstituto(String nome) {
escrever(FICHEIRO_INSTITUTO, Arrays.asList(nome));
}

public static void salvarLogo(InputStream in) {
try {
Path p = Paths.get(PASTA_BASE + "logo.jpg");
Files.copy(in, p, StandardCopyOption.REPLACE_EXISTING);
} catch (Exception e) {
}
}

public static void salvarAdmin(String user, String senha, String tipo) {
escrever(FICHEIRO_ADMINS, Arrays.asList(user + ";" + senha + ";" + tipo));
}

public static void removerPedidoReset(String tipo, String nome) {
try {
Path path = Paths.get(FICHEIRO_RESETS);
if (!Files.exists(path)) return;
List<String> l = Files.readAllLines(path);
l.removeIf(s -> s.toLowerCase().contains(nome.toLowerCase()));
Files.write(path, l);
} catch (Exception e) {
}
}
}
