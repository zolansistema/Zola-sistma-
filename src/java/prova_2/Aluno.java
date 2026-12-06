package prova_2;
import java.io.File;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.nio.file.StandardOpenOption;
import java.util.ArrayList;
import java.util.List;
public class Aluno {

// CAMINHO DA PASTA - CENTRALIZADO AQUI, NINGUÉM MAIS PRECISA SABER
private static final String PASTA_BASE = System.getProperty("user.home") + "//zolan-dados/";
private static final String ARQUIVO_ALUNOS = PASTA_BASE + "alunos.txt";
private static final String ARQUIVO_CURSOS = PASTA_BASE + "cursos.txt";

static {
try {
Files.createDirectories(Paths.get(PASTA_BASE));

File f = new File(ARQUIVO_ALUNOS);
if (!f.exists()) f.createNewFile();
} catch (Exception e) {}
}

// LISTAR TODOS
public static synchronized List<String> getAlunos() {
try {
if (!Files.exists(Paths.get(ARQUIVO_ALUNOS))) return new ArrayList<>();
return Files.readAllLines(Paths.get(ARQUIVO_ALUNOS));
} catch (Exception e) { return new ArrayList<>(); }
}

// PEGAR DADOS DE 1 ALUNO PELO NOME EXATO
public static String[] getDadosAluno(String nome) {

if (nome == null) return null;
String n = nome.trim();
for (String linha : getAlunos()) {
if (linha == null || linha.trim().isEmpty()) continue;
String[] p = linha.split(";", -1);
if (p.length > 0 && p[0].trim().equalsIgnoreCase(n)) return p;
}
return null;
}

// VER SE JA EXISTE COM MESMO PRIMEIRO E ULTIMO NOME
public static boolean alunoJaExistePrimeiroUltimo(String nome) {
if (nome == null) return false;
String[] np = nome.trim().toLowerCase().split("\\s+");
if (np.length < 2) return false;
String chave = np[0] + " " + np[np.length - 1];
for (String linha : getAlunos()) {

String[] p = linha.split(";", -1);
if (p.length == 0) continue;
String[] ep = p[0].trim().toLowerCase().split("\s+");
if (ep.length < 2) continue;
if ((ep[0] + " " + ep[ep.length - 1]).equals(chave)) return true;
}
return false;
}

public static String getNomeExistenteDuplicado(String nome) {
String[] np = nome.trim().toLowerCase().split("\s+");
if (np.length < 2) return "";
String chave = np[0] + " " + np[np.length - 1];
for (String linha : getAlunos()) {
String[] p = linha.split(";", -1);
if (p.length == 0) continue;
String[] ep = 

p[0].trim().toLowerCase().split("\s+");
if (ep.length < 2) continue;
if ((ep[0] + " " + ep[ep.length - 1]).equals(chave)) return p[0];
}
return "";
}

// CADASTRAR COM SENHA - FORMATO: nome;curso;classe;turma;senha;periodo
public static synchronized boolean cadastrarAlunoComSenha(String nomeBI, String curso, String classe, String turma, String periodo, String senha) {
try {
if (getDadosAluno(nomeBI) != null) return false;
if (alunoJaExistePrimeiroUltimo(nomeBI)) return false;
String linha = nomeBI + ";" + curso + ";" + classe + ";" + turma + ";" + senha + ";" + periodo;
Files.write(Paths.get(ARQUIVO_ALUNOS), (linha 

+ System.lineSeparator()).getBytes(), StandardOpenOption.CREATE, StandardOpenOption.APPEND);
return true;
} catch (Exception e) { e.printStackTrace(); return false; }
}

// PARA CONVERTER PARA NOME PROPRIO
public static String paraNomeProprio(String nome) {
if (nome == null) return "";
nome = nome.trim().replaceAll("\s+", " ").toLowerCase();
if (nome.isEmpty()) return "";
String[] partes = nome.split(" ");
StringBuilder sb = new StringBuilder();
for (int i = 0; i < partes.length; i++) {
if (partes[i].length() == 0) continue;
String[] sub = partes[i].split("-");
for (int j = 0; j < sub.length; j++) {
if (sub[j].length() > 0) {

sb.append(Character.toUpperCase(sub[j].charAt(0)));
if (sub[j].length() > 1) sb.append(sub[j].substring(1));
}
if (j < sub.length - 1) sb.append("-");
}
if (i < partes.length - 1) sb.append(" ");
}
return sb.toString();
}

// CURSOS - TAMBEM CENTRALIZADO
public static List<String> carregarCursos() {
try {
if (!Files.exists(Paths.get(ARQUIVO_CURSOS))) return new ArrayList<>();
List<String> todas = Files.readAllLines(Paths.get(ARQUIVO_CURSOS));
List<String> limpas = new ArrayList<>();

for (String l : todas) if (l != null && !l.trim().isEmpty()) limpas.add(l.trim());
return limpas;
} catch (Exception e) { return new ArrayList<>(); }
}

public static int getTotalAlunos() { return getAlunos().size(); }

// APAGAR / EDITAR SE PRECISAR NO ADMIN
public static synchronized boolean eliminarAluno(String linhaCompleta) {
try {
List<String> todas = getAlunos();
List<String> nova = new ArrayList<>();
for (String l : todas) if (!l.trim().equals(linhaCompleta.trim())) nova.add(l);
Files.write(Paths.get(ARQUIVO_ALUNOS), nova);
return true;
} catch (Exception e) { return false; }

}
}
