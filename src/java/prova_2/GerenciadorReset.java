package prova_2;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardOpenOption;
import java.util.ArrayList;
import java.util.List;
public class GerenciadorReset {

// BLOCOS COPIADOS DO TEU GerenciadorMaterias - MESMO CAMINHO
private static final String PASTA_BASE = System.getProperty("user.home")+"//zolan-dados/";
private static final String FICHEIRO_ALUNOS = PASTA_BASE + "/alunos.txt";
private static final String FICHEIRO_PROFESSORES = PASTA_BASE + "/professores.txt";
private static final String FICHEIRO_PEDIDOS_RESET = PASTA_BASE + "/pedidos_reset.txt";

// BLOCO limpar/normalizar - copiado do GerenciadorMaterias

private static String normalizar(String s){
if(s==null) return "";
return s.trim().toLowerCase().replaceAll("\\s+"," ");
}
private static List<String> lerLinhas(String caminho){
try{ Path p=Paths.get(caminho); if(!Files.exists(p)) return new ArrayList<>(); return Files.readAllLines(p, StandardCharsets.UTF_8);}catch(Exception e){return new ArrayList<>();}
}
private static void escreverLinha(String caminho,String linha){
try{ Files.createDirectories(Paths.get(PASTA_BASE)); Files.write(Paths.get(caminho),(linha+System.lineSeparator()).getBytes(),StandardOpenOption.CREATE,StandardOpenOption.APPEND);}catch(Exception e){e.printStackTrace();}
}

// BLOCO getDadosAluno - copiado do GerenciadorMaterias linha 380
public static String[] getDadosAluno(String nome){
for(String l: lerLinhas(FICHEIRO_ALUNOS)){
if(l.trim().isEmpty()) continue;
String[] p=l.split(";",-1);
if(p.length>=4 && normalizar(p[0]).equals(normalizar(nome))){
if(p.length==5){ return new String[]{p[0],p[1],p[2],p[3],"Manhã",p[4]}; }
return p;
}
}
return null;
}

// BLOCO getDadosProfessor - copiado do GerenciadorMaterias
public static String[] getDadosProfessor(String prof){

for(String l: lerLinhas(FICHEIRO_PROFESSORES)){
if(l.trim().isEmpty()) continue;
String[] p=l.split(";",-1);
if(p.length>=1 && normalizar(p[0]).equals(normalizar(prof))) return p;
}
return null;
}

// BLOCO pedirResetSenha - copiado do GerenciadorMaterias
public static void pedirResetSenha(String tipo,String nome){
if(tipo==null) tipo="aluno"; if(nome==null||nome.trim().isEmpty()) return;
String linha=tipo.trim()+";"+nome.trim();
for(String l: lerLinhas(FICHEIRO_PEDIDOS_RESET)){
if(l.trim().equalsIgnoreCase(linha)) return; // já pediu
}
escreverLinha(FICHEIRO_PEDIDOS_RESET, linha);
}

// BLOCO carregarPedidosReset - para o admin usar
public static List<String> carregarPedidosReset(){ return lerLinhas(FICHEIRO_PEDIDOS_RESET); }

// BLOCO removerPedidoReset - para o admin usar quando resetar
public static void removerPedidoReset(String tipo,String nome){
try{
List<String> linhas=lerLinhas(FICHEIRO_PEDIDOS_RESET);
List<String> novas=new ArrayList<>();
for(String l:linhas){
String[] p=l.split(";",-1);
String t=p.length>0?p[0]:""; String nm=p.length>1?

p[1]:"";
if(normalizar(t).equals(normalizar(tipo)) && normalizar(nm).equals(normalizar(nome))) continue;
novas.add(l);
}
Files.write(Paths.get(FICHEIRO_PEDIDOS_RESET), novas);
}catch(Exception e){}
}

// BLOCO resetarSenhaProfessor e resetarSenhaAluno - copiado do GerenciadorMaterias
public static void resetarSenhaProfessor(String nome){ resetarSenha(nome, FICHEIRO_PROFESSORES); }
public static void resetarSenhaAluno(String nome){ resetarSenha(nome, FICHEIRO_ALUNOS); }

private static void resetarSenha(String 

nome,String arquivo){
try{
List<String> linhas=lerLinhas(arquivo);
List<String> novas=new ArrayList<>();
for(String l:linhas){
String[] p=l.split(";",-1);
if(p.length>=1 && normalizar(p[0]).equals(normalizar(nome))){
// nome;curso;classe;turma;periodo;senha;status -> senha vira 1234
if(p.length>=6){ p[p.length-2]="1234"; if(p.length>=7 && (p[p.length-1].equalsIgnoreCase("SIM")||p[p.length-1].equalsIgnoreCase("NAO"))) p[p.length-2]="1234"; }
l=String.join(";",p);
}
novas.add(l);
}
Files.write(Paths.get(arquivo), novas, StandardCharsets.UTF_8);
}catch(Exception e){ e.printStackTrace(); }
}
}
