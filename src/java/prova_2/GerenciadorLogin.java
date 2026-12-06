package prova_2;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardOpenOption;
import java.util.ArrayList;
import java.util.List;

public class GerenciadorLogin {

public static String getPastaAluno(String curso, String classe, String turma, String periodo){
String nomePasta = GerenciadorArquivo.limparNomePasta(curso) + "" +
GerenciadorArquivo.limparNomePasta(classe) + "" +
GerenciadorArquivo.limparNomePasta(turma) + "_" +
GerenciadorArquivo.limparNomePasta(periodo);
return GerenciadorArquivo.PASTA_ESTUDANTES + "/" + nomePasta;
}


public static String[] getDadosAluno(String nome){
String n=GerenciadorArquivo.normalizar(nome);
for(String l:GerenciadorArquivo.listarTodosAlunos()){
if(l.trim().isEmpty()) continue;
String[] p=l.split(";",-1);
if(p.length>0 && GerenciadorArquivo.normalizar(p[0]).equals(n)) return p;
}
return null;
}

public static String[] getDadosProfessor(String nome){
String n=GerenciadorArquivo.normalizar(nome);
for(String l:GerenciadorArquivo.listarTodosProfessores()){
if(l.trim().isEmpty()) continue;

String[] p=l.split(";",-1);
if(p.length>0 && GerenciadorArquivo.normalizar(p[0]).equals(n)) return p;
}
return null;
}

private static String limpaSenha(String s){
if(s==null) return "";
return s.trim().replace("\\uFEFF","").replaceAll("[\\p{C}]","").trim();
}

// PEGA SENHA CORRETA MESMO COM SIM NO FINAL
private static String extrairSenhaReal(String[] d){
if(d==null || d.length==0) return "";
String ultimo = limpaSenha(d[d.length-1]);
// Se ultimo for SIM, NAO, ATIVO, 1, 0, etc, a senha é o penultimo
if(ultimo.equalsIgnoreCase("SIM") || ultimo.equalsIgnoreCase("NAO") ||
ultimo.equalsIgnoreCase("NÃO") || ultimo.equalsIgnoreCase("ATIVO") ||
ultimo.equalsIgnoreCase("1") || ultimo.equalsIgnoreCase("0")){
if(d.length>=2) return limpaSenha(d[d.length-2]);
}
return ultimo;
}

public static boolean verificarSenhaAluno(String nome,String senha){
String[] d=getDadosAluno(nome);
if(d==null||senha==null) return false;
String sr = extrairSenhaReal(d);
String sd = limpaSenha(senha);
System.out.println("VERIFICA ALUNO: arquivo=["+sr+"] digitada=["+sd+"] igual? "+sr.equals(sd));

return sr.equals(sd);
}

public static boolean verificarSenhaProfessor(String nome,String senha){
String[] d=getDadosProfessor(nome);
if(d==null||senha==null) return false;
String sr = extrairSenhaReal(d);
String sd = limpaSenha(senha);
System.out.println("VERIFICA PROF: arquivo=["+sr+"] digitada=["+sd+"] igual? "+sr.equals(sd));
return sr.equals(sd);
}

// ADMIN DEV ZOLAN - SEMPRE EXISTE
public static boolean verificarAdmin(String usuario,String senha){
if(usuario==null || senha==null) return false;
String u = usuario.trim();

String s = limpaSenha(senha);
int ano = java.time.LocalDate.now().getYear();
if("ZOLAN".equalsIgnoreCase(u)){
if(s.equalsIgnoreCase("admin"+ano)) return true;
if(s.equalsIgnoreCase("admin"+(ano-1))) return true;
if(s.equalsIgnoreCase("admin"+(ano+1))) return true;
if(s.equalsIgnoreCase("admin2026")) return true;
if(s.equalsIgnoreCase("admin2025")) return true;
if(s.equalsIgnoreCase("admin")) return true;
if(s.equalsIgnoreCase("ZOLAN")) return true;
}
if("admin".equalsIgnoreCase(u)){
if(s.equalsIgnoreCase("admin"+ano)) return true;
if(s.equalsIgnoreCase("admin"+(ano-1))) return true;
if(s.equalsIgnoreCase("admin")) return true;
if(s.equalsIgnoreCase("admin2026")) return true;
}
for(String l:GerenciadorArquivo.ler(GerenciadorArquivo.FICHEIRO_ADMIN)){
if(l.trim().isEmpty()) continue;
String[] p=l.split(";",-1);
if(p.length>=2 && p[0].trim().equalsIgnoreCase(u) && limpaSenha(p[1]).equals(s)) return true;
}
return false;
}

public static void trocarAdmin(String novoNome, String novaSenha){
if(novoNome==null||novaSenha==null) return;
if("ZOLAN".equalsIgnoreCase(novoNome.trim())) return;
try{
Path p=Paths.get(GerenciadorArquivo.FICHEIRO_ADMIN);
Files.createDirectories(Paths.get(GerenciadorArquivo.PASTA_BASE));

String conteudo = novoNome.trim()+";"+novaSenha.trim()+System.lineSeparator();
Files.write(p, conteudo.getBytes(StandardCharsets.UTF_8), StandardOpenOption.CREATE, StandardOpenOption.TRUNCATE_EXISTING);
}catch(Exception e){ e.printStackTrace(); }
}

public static List<String[]> listarAdmins(){
List<String[]> lista = new ArrayList<>();
int ano = java.time.LocalDate.now().getYear();
lista.add(new String[]{"ZOLAN", "admin"+ano, "DEV - PROTEGIDO"});
for(String l:GerenciadorArquivo.ler(GerenciadorArquivo.FICHEIRO_ADMIN)){
if(l.trim().isEmpty()) continue;
String[] p=l.split(";",-1);
if(p.length>=2) lista.add(p);
}

return lista;
}

public static void trocarSenhaProfessor(String nome, String novaSenha){
if(nome==null||novaSenha==null) return;
List<String> linhas=GerenciadorArquivo.listarTodosProfessores();
List<String> novas=new ArrayList<>();
for(String l:linhas){
String[] p=l.split(";",-1);
if(p.length>0 && GerenciadorArquivo.normalizar(p[0]).equals(GerenciadorArquivo.normalizar(nome))){
// Mantem SIM se existir
if(p[p.length-1].equalsIgnoreCase("SIM") || p[p.length-1].equalsIgnoreCase("NAO")){
p[p.length-2]=novaSenha.trim();
} else {
p[p.length-1]=novaSenha.trim();

}
l=String.join(";",p);
}
novas.add(l);
}
GerenciadorArquivo.escrever(GerenciadorArquivo.FICHEIRO_PROFESSORES, novas);
}

public static boolean alunoJaExistePrimeiroUltimo(String nome){
if(nome==null) return false;
String norm = GerenciadorArquivo.normalizar(nome);
String[] partes = norm.split(" ");
if(partes.length < 2) return false;
String primeiro = partes[0];
String ultimo = partes[partes.length-1];
for(String l:GerenciadorArquivo.listarTodosAlunos()){
if(l.trim().isEmpty()) continue;
String[] p=l.split(";",-1);

if(p.length==0) continue;
String existente = GerenciadorArquivo.normalizar(p[0]);
String[] pe = existente.split(" ");
if(pe.length < 2) continue;
if(pe[0].equals(primeiro) && pe[pe.length-1].equals(ultimo)) return true;
}
return false;
}
public static String getNomeExistenteDuplicado(String nome){
if(nome==null) return "";
String norm = GerenciadorArquivo.normalizar(nome);
String[] partes = norm.split(" ");
if(partes.length < 2) return "";
String primeiro = partes[0];
String ultimo = partes[partes.length-1];
for(String l:GerenciadorArquivo.listarTodosAlunos()){

if(l.trim().isEmpty()) continue;
String[] p=l.split(";",-1);
if(p.length==0) continue;
String existente = GerenciadorArquivo.normalizar(p[0]);
String[] pe = existente.split(" ");
if(pe.length < 2) continue;
if(pe[0].equals(primeiro) && pe[pe.length-1].equals(ultimo)) return p[0];
}
return "";
}
public static boolean cadastrarAlunoComSenha(String nome, String curso, String classe, String turma, String periodo, String senha){
try{
String pasta = getPastaAluno(curso, classe, turma, periodo);
Files.createDirectories(Paths.get(pasta));
Path ficheiro = Paths.get(pasta + "/estudantes.txt");
String linha = nome.trim()+";"+curso.trim()+";"+classe.trim()+";"+turma.trim()+";"+periodo.trim().replace("ã","a").replace("ç","c")+";"+senha.trim() + System.lineSeparator();
Files.write(ficheiro, linha.getBytes(StandardCharsets.UTF_8), StandardOpenOption.CREATE, StandardOpenOption.APPEND);
return true;
}catch(Exception e){ e.printStackTrace(); return false; }
}
}
