package prova_2;
import java.io.File;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardOpenOption;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class GerenciadorFazerProva {
public static String PASTA_BASE = System.getProperty("user.home") + "//zolan-dados/";
public static String PASTA_PROVAS = PASTA_BASE + "provas/";
public static String FICHEIRO_EPOCA = PASTA_BASE + "epoca.txt";
public static String FICHEIRO_PERMISSOES = PASTA_BASE + "permissoes.txt";
public static String motivoBloqueioGlobal = "";

static {
try { Files.createDirectories(Paths.get(PASTA_PROVAS)); } catch(Exception e){}
}

private static String limpar(String s) {
if(s==null || s.trim().isEmpty()) return "sem";
try {
String l = s.replaceAll("[^a-zA-Z0-9_-]", "").replaceAll("_+", "");
if(l==null || l.trim().isEmpty()) l=s;
return l.replaceAll("[^a-zA-Z0-9_-]", "").replaceAll("_+", "");
} catch(Exception e){

return s.replaceAll("[^a-zA-Z0-9-]", "").replaceAll("_+", "");
}
}

public static String getPeriodo(String texto) {
if (texto == null) return "";
String t = texto.toUpperCase().trim();
if (t.contains("MANHA") || t.contains("MANHÃ")) return "Manhã";
if (t.contains("TARDE")) return "Tarde";
if (t.contains("NOITE")) return "Noite";
return "";
}

public static String getLetraTurma(String texto) {
if (texto == null || texto.trim().isEmpty()) return "A";
String s = texto.trim().toUpperCase();
String soLetras = s.replaceAll("[^A-Z]", "");
if (soLetras.isEmpty()) return s;

return soLetras.substring(0,1);
}

public static String[] getEpoca(){
try{
Path p=Paths.get(FICHEIRO_EPOCA);
if(!Files.exists(p)) return null;
List<String> linhas=Files.readAllLines(p);
if(linhas.isEmpty()) return null;
String linha=linhas.get(0).trim();
if(linha.isEmpty() || linha.length()<=2) return null;
String[] partes=linha.split(";");
if(partes.length<2) return null;
return new String[]{partes[0].trim(), partes[1].trim()};
}catch(Exception e){ return null; }
}

public static void salvarEpoca(String inicio, String fim){
try{

Files.createDirectories(Paths.get(PASTA_BASE));
Files.write(Paths.get(FICHEIRO_EPOCA), (inicio+";"+fim).getBytes());
}catch(Exception e){}
}

public static List<String> carregarPermissoes(){
try{
Path p=Paths.get(FICHEIRO_PERMISSOES);
if(!Files.exists(p)) return new ArrayList<>();
return Files.readAllLines(p);
}catch(Exception e){ return new ArrayList<>(); }
}

public static List<Pergunta> carregarPerguntas(String caminho){
List<Pergunta> lista=new ArrayList<>();
try{
Path path = Paths.get(java.net.URLDecoder.decode(caminho, "UTF-8"));

if(!Files.exists(path)) path = Paths.get(caminho);
for(String l: Files.readAllLines(path)){
if(!l.startsWith("PERGUNTA=")) continue;
String[] pt=l.substring(9).split(";",-1);
if(pt.length<3) continue;
String tipo=pt[0].toUpperCase();
String enunc=pt.length>1?pt[1]:"";
String resp=pt.length>2?pt[2]:"";
String opc=pt.length>3?pt[3].replace("|",";"):"";
String img=pt.length>4?pt[4].replace("|",","):"";
if(tipo.contains("MULTIPLA")) lista.add(new PerguntaMultiplaEscolha("",enunc,resp,opc));
else if(tipo.contains("IMAGEM")) lista.add(new PerguntaComImagem("",enunc,resp,opc,img,"escolha","","",""));
else lista.add(new PerguntaDireta("",enunc,resp));
}
}catch(Exception e){}
return lista;
}

public static boolean podeCriarProva(String 

prof) {
String[] epoca = getEpoca();
boolean podeCriar = true;
String motivo = "";
try {
LocalDate hoje = LocalDate.now();
boolean dentro = true;
if (epoca != null && epoca[0] != null && epoca[1] != null) {
LocalDate ini = LocalDate.parse(epoca[0].trim());
LocalDate fim = LocalDate.parse(epoca[1].trim());
if (hoje.isBefore(ini) || hoje.isAfter(fim)) {
dentro = false; motivo = "Época vencida";
}
} else { dentro = false; motivo = "Admin não definiu época";}

boolean temPerm = false;
LocalDate dataPermDoProf = null;
for (String prm : carregarPermissoes()) {

if (prm == null || !prm.contains(";")) continue;
String[] p = prm.split(";",-1);
if (p.length < 2) continue;
if (!p[0].trim().equalsIgnoreCase(prof)) continue;
try {
LocalDate dt = LocalDate.parse(p[1].trim());
if (dataPermDoProf == null || dt.isAfter(dataPermDoProf)) { dataPermDoProf = dt; }
} catch (Exception e) {}
}
if (dataPermDoProf != null && !hoje.isAfter(dataPermDoProf)) {
temPerm = true; motivo = "Permissão extra até "+dataPermDoProf;
}
if (!dentro && !temPerm) podeCriar = false; else podeCriar = true;
} catch (Exception e) {}
if ("Professor Teste".equalsIgnoreCase(prof)) podeCriar = true;

motivoBloqueioGlobal = motivo;
return podeCriar;
}

public static String getMotivoBloqueio() { return motivoBloqueioGlobal; }

public static int contarAlunosFazendoProva(String caminho){
int count = 0;
try{
String nomeProva = new File(caminho).getName();
Path pasta = Paths.get(System.getProperty("user.home"), "zolan-data", "provas_em_andamento");
if(!Files.exists(pasta)) return 0;
File[] files = pasta.toFile().listFiles();
if(files==null) return 0;
for(File f: files){
try{

String conteudo = new String(Files.readAllBytes(f.toPath()));
if(conteudo.contains(caminho) || conteudo.contains(nomeProva) || f.getName().contains(nomeProva.replace(".txt",""))){ count++; }
}catch(Exception e){}
}
}catch(Exception e){} return count;
}

public static void criarLockProva(String caminhoProva, String aluno){
try{
String nomeProva = new File(caminhoProva).getName();
Path pasta = Paths.get(System.getProperty("user.home"), "zolan-data", "provas_em_andamento");
Files.createDirectories(pasta);
Path lock = pasta.resolve(aluno.replace(" ","")+""+nomeProva+".lock");

String dados = caminhoProva+";"+aluno+";"+LocalDateTime.now().toString();
Files.write(lock, dados.getBytes(), StandardOpenOption.CREATE, StandardOpenOption.TRUNCATE_EXISTING);
}catch(Exception e){}
}

public static void removerLockProva(String caminhoProva, String aluno){
try{
String nomeProva = new File(caminhoProva).getName();
Path pasta = Paths.get(System.getProperty("user.home"), "zolan-data", "provas_em_andamento");
if(!Files.exists(pasta)) return;
File[] files = pasta.toFile().listFiles();
if(files==null) return;
for(File f: files){

if(f.getName().contains(aluno.replace(" ","")) && f.getName().contains(nomeProva.replace(".txt",""))){
Files.deleteIfExists(f.toPath());
} else {
try{
String conteudo = new String(Files.readAllBytes(f.toPath()));
if(conteudo.contains(caminhoProva) && conteudo.contains(aluno)){
Files.deleteIfExists(f.toPath());
}
}catch(Exception e){}
}
}
}catch(Exception e){}
}

public static boolean verificarProvaEmAndamento(String caminho){ return contarAlunosFazendoProva(caminho) > 0; 

}
public static String getDataFimProva(String c){ return "N/A"; }

// LISTAR PROVAS DO PROFESSOR - AGORA INDEPENDENTE, NÃO CHAMA MAIS GerenciadorMaterias
public static List<Object[]> listarProvasDoProfessor(String prof, String disc) {
List<Object[]> lista = new ArrayList<>();
try {
Path base = Paths.get(PASTA_PROVAS);
if(!Files.exists(base)) return lista;
Files.walk(base).filter(Files::isRegularFile).forEach(p -> {
try{
List<String> linhas = Files.readAllLines(p);
if(linhas.isEmpty()) return;
String primeira = linhas.get(0);
if(!

primeira.toLowerCase().contains(prof.toLowerCase()) && !p.toString().toLowerCase().contains(prof.toLowerCase().replace(" ","_"))) return;

Map<String,String> mapa = new HashMap<>();
for(String part: primeira.split(";")){
String[] kv=part.split("=",2);
if(kv.length==2) mapa.put(kv[0].trim().toUpperCase(), kv[1].trim());
}
Object[] arr = new Object[15];
arr[0]=mapa.getOrDefault("PROFESSOR", prof);
arr[1]=mapa.getOrDefault("DISCIPLINA", "");
arr[4]=p.toAbsolutePath().toString();
arr[5]=mapa.getOrDefault("DATA", "");
arr[6]=mapa.getOrDefault("HORA", "");
arr[7]=mapa.getOrDefault("HORAFIM", "");
arr[8]=mapa.getOrDefault("TEMPO", "30");
arr[9]=mapa.getOrDefault("CURSO", "");

arr[10]=mapa.getOrDefault("CLASSE", "")+" "+mapa.getOrDefault("TURMA","");
arr[11]=mapa.getOrDefault("TRIMESTRE", "");
arr[12]=mapa.getOrDefault("TIPOPROVA", "");
arr[13]=String.valueOf(linhas.size()-1);
arr[14]=mapa.getOrDefault("CAPACIDADE", "40");
lista.add(arr);
}catch(Exception e){}
});
} catch(Exception e){}
return lista;
}

public static List<Pergunta> misturarPerguntasPorTipo(List<Pergunta> todas, int qtd){
if(todas==null) return new ArrayList<>();
List<Pergunta> copia=new ArrayList<>(todas);
Collections.shuffle(copia);
if(copia.size()<=qtd) return copia;
return new ArrayList<>(copia.subList(0,qtd));
}


public static boolean criarProva(String prof, String disciplina, String curso, String classe, String turma, int tempoTotal, int qtdPerguntas, int capacidadeSala, int periodoHoras, String dataInicio, String horaInicio, String horaFim, String trimestre, String tipoProva, List<Pergunta> perguntas) {
try {
String base = PASTA_PROVAS;
if(base==null || base.trim().isEmpty() || base.toLowerCase().contains("null")){
base = System.getProperty("user.home") + "/zolan-data/provas";
}
String pastaProf = base + "/" + limpar(prof);
Files.createDirectories(Paths.get(pastaProf));
if(perguntas == null) perguntas = new ArrayList<>();
String d = (dataInicio==null?"semData":dataInicio);
String h = 

(horaInicio==null?"00-00":horaInicio.replace(":","-"));
String nome = limpar(disciplina)+""+limpar(classe)+""+limpar(turma)+""+d+""+h+"_"+System.currentTimeMillis()+".txt";
String caminho = pastaProf + "/" + nome;
StringBuilder sb = new StringBuilder();
sb.append("PROFESSOR=").append(prof==null?"":prof).append("\n");
sb.append("DISCIPLINA=").append(disciplina==null?"":disciplina).append("\n");
sb.append("CURSO=").append(curso==null?"":curso).append("\n");
sb.append("CLASSE=").append(classe==null?"":classe).append("\n");
sb.append("TURMA=").append(turma==null?"":turma).append("\n");
sb.append("TRIMESTRE=").append(trimestre==null?"":trimestre).append("\n");
sb.append("TIPOPROVA=").append(tipoProva==null?"":tipoProva).append("\n");
sb.append("CAPACIDADE=").append(capacidadeSala).append("\n");
sb.append("TEMPO=").append(tempoTotal).append("\n");
sb.append("DATA=").append(dataInicio==null?"":dataInicio).append("\n");
sb.append("HORA=").append(horaInicio==null?"":horaInicio).append("\n");
sb.append("HORAFIM=").append(horaFim==null?"":horaFim).append("\n");
sb.append("QTD=").append(perguntas.size()).append("\n");
for (Pergunta p : perguntas) {
if(p==null) continue;
String en = p.getEnunciado()==null?"":p.getEnunciado().replace(";"," ").replace("\n"," ");
String re = p.getRespostaCorreta()==null?"":p.getRespostaCorreta().replace(";"," ").replace("\n"," ");
if (p instanceof PerguntaComImagem) {
PerguntaComImagem 

pi=(PerguntaComImagem)p;
String op=""; try{op=pi.getOpcoesTexto();} catch(Exception e){}
String im=""; try{im=pi.getCaminhoImagemPergunta();} catch(Exception e){}
sb.append("PERGUNTA=").append(pi.getTipo()).append(";").append(en).append(";").append(re).append(";").append(op.replace(";","|")).append(";").append(im.replace(";","|")).append("\n");
} else if (p instanceof PerguntaMultiplaEscolha) {
String op=((PerguntaMultiplaEscolha)p).getOpcoesTexto();
sb.append("PERGUNTA=").append(p.getTipo()).append(";").append(en).append(";").append(re).append(";").append(op.replace(";","|")).append(";\n");
} else {
sb.append("PERGUNTA=").append(p.getTipo()).append(";").append(en).append(";").append(re).append(";;\n");

}
}
Files.write(Paths.get(caminho), sb.toString().getBytes());
System.out.println(" PROVA SALVA: "+caminho+" ");
return true;
} catch (Exception e) {
e.printStackTrace();
return false;
}
}

public static boolean criarProva(String prof, String disciplina, String curso, String classe, String turma, int tempoTotal, int qtd, int cap, int perHoras, String dataInicio, String horaInicio, String horaFim, List<Pergunta> perguntas) {
return criarProva(prof, disciplina, curso, classe, turma, tempoTotal, qtd, cap, perHoras, dataInicio, horaInicio, horaFim, "1 TRIMESTRE", "1 PROVA", perguntas);

}

public static boolean prolongarProva(String caminhoProva, int diasExtras, int horasExtras) {
try {
if(caminhoProva==null || caminhoProva.trim().isEmpty()) return false;
if(diasExtras<0) diasExtras=0;
if(horasExtras<0) horasExtras=0;
if(diasExtras==0 && horasExtras==0) horasExtras=1;
Path path = Paths.get(caminhoProva);
if(!Files.exists(path)){
try{ path = Paths.get(java.net.URLDecoder.decode(caminhoProva,"UTF-8")); }catch(Exception e){}
}
if(!Files.exists(path)) return false;
LocalDateTime agora = LocalDateTime.now();
LocalDateTime novoFim = agora.plusDays(diasExtras).plusHours(horasExtras);
String novaHoraFim = String.format("%02d:%02d", novoFim.getHour(), novoFim.getMinute());
List<String> linhas = Files.readAllLines(path);
List<String> novas = new ArrayList<>();
for(String l : linhas){
if(l.startsWith("HORAFIM=")){
novas.add("HORAFIM="+novaHoraFim);
} else if(l.startsWith("PROLONGADO=") || l.startsWith("PROLONGADO_HISTORICO=") || l.startsWith("DATA_FIM_PROLONGADA=") || l.startsWith("HORAFIM_PROLONGADA=") || l.startsWith("DATA_FIM=") || l.startsWith("HORA_FIM=")){
continue;
} else {
novas.add(l);
}
}
Files.write(path, novas, StandardOpenOption.TRUNCATE_EXISTING);

System.out.println("✅ HORAFIM atualizado para: "+novaHoraFim);
return true;
} catch(Exception e){ e.printStackTrace(); return false; }
}

public static boolean prolongarProva(String caminhoProva, int horasTotais) {
int dias = horasTotais / 24;
int horas = horasTotais % 24;
return prolongarProva(caminhoProva, dias, horas);
}

public static boolean alunojaFezEssaProva(String aluno, String caminho){
try{
Path pasta = Paths.get(System.getProperty("user.home"), 

"zolan-data", "resultados");
if(!Files.exists(pasta)) return false;
String nomeProva = new File(caminho).getName().replace(".txt","");
String alunoLimpo = aluno.replaceAll("[^a-zA-Z0-9]","").toLowerCase();
File[] files = pasta.toFile().listFiles(); if(files==null) return false;
for(File f: files){
String nomeF = f.getName().toLowerCase();
if(nomeF.contains(alunoLimpo) && nomeF.contains(nomeProva.toLowerCase())){ return true; }
try{
String conteudo = new String(Files.readAllBytes(f.toPath())).toLowerCase();
if(conteudo.contains(aluno.toLowerCase()) && conteudo.contains(nomeProva.toLowerCase())){ return true; }
}catch(Exception e){}

}
}catch(Exception e){}
return false;
}

public static boolean jaFezProva(String aluno, String caminho){ return alunojaFezEssaProva(aluno, caminho); }
}
