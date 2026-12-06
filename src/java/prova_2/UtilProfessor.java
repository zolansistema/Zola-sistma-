package prova_2;
import java.io.File;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.text.Normalizer;
import java.time.Duration;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;

public class UtilProfessor {

// ÚNICO normalizar - serve para todos, vem do GerenciadorArquivo
public static String normalizar(String s){ return GerenciadorArquivo.normalizar(s); }
public static String normaliza(String s){ return GerenciadorArquivo.normalizar(s); }
public static String limpar(String s){
if(s==null) return "";
return s.trim().replaceAll("[^a-zA-Z0-9_\\-]", "_");

}

// Agora usa o GerenciadorArquivo e GerenciadorLogin - sem copiar bloco
private static List<String[]> getAtribuicoes(String prof) {
List<String[]> out = new ArrayList<>();
if (prof == null) return out;
for (String l : GerenciadorArquivo.ler(GerenciadorArquivo.FICHEIRO_PROFESSORES)) {
if (l.trim().isEmpty()) continue;
String[] p = l.split(";", -1);
if (p.length >= 5 && normalizar(p[0]).equals(normalizar(prof))) {
out.add(p);
}
}
return out;
}

public static String[] getDadosProfessor(String nome) {
List<String[]> lista = getAtribuicoes(nome);
if (lista.isEmpty()) return null;
return lista.get(0);
}

public static String norm(String s) {
if (s == null) return "";
s = Normalizer.normalize(s.trim(), Normalizer.Form.NFD).replaceAll("[^\\p{ASCII}]","");
return s.toUpperCase().trim();
}
public static String getLetraTurma(String texto) {
if (texto == null || texto.trim().isEmpty()) return "A";
String t = texto.trim().toUpperCase();
String soLetras = t.replaceAll("[^A-Z]", "");
if (soLetras.isEmpty()) return t;
return soLetras.substring(0, 1);

}
public static String getPeriodo(String texto) {
if (texto == null) return "";
String t = texto.toUpperCase();
if (t.contains("MANHA") || t.contains("MANHÃ")) return "Manhã";
if (t.contains("TARDE")) return "Tarde";
if (t.contains("NOITE")) return "Noite";
return "";
}
public static List<String> getTurmas(String prof) {
List<String> out = new ArrayList<>();
try {
for (String[] atrib : getAtribuicoes(prof)) {
if (atrib.length >= 5) {
String tur = atrib[4].trim();
if (!tur.isEmpty() && !out.contains(tur)) out.add(tur);
}
}

} catch (Exception e) {}
if (out.isEmpty()) out.add("10A");
return out;
}
public static List<String> getLetrasTurmaDoProfessor(String prof) {
List<String> out = new ArrayList<>();
for (String t : getTurmas(prof)) {
String l = getLetraTurma(t);
if (!out.contains(l)) out.add(l);
}
if (out.isEmpty()) out.add("A");
return out;
}
public static List<String> getPeriodosDoProfessor(String prof) {
List<String> out = new ArrayList<>();
try {
for (String[] atrib : getAtribuicoes(prof)) {
for (String campo : atrib) {
String p = getPeriodo(campo);

if (!p.isEmpty() && !out.contains(p)) out.add(p);
}
}
} catch (Exception e) {}
return out;
}

public static List<String> getCursos(String prof) {
List<String> out = new ArrayList<>();
try {
for (String[] a : getAtribuicoes(prof)) {
if (a.length >= 2 && !a[1].trim().isEmpty() && !out.contains(a[1].trim())) out.add(a[1].trim());
}
} catch (Exception e) {}
return out;
}
public static List<String> getClasses(String prof) {
List<String> out = new ArrayList<>();
try {
for (String[] a : getAtribuicoes(prof)) {
if (a.length >= 4) {
String classe = a[3].trim();
if (!classe.isEmpty() && !out.contains(classe)) out.add(classe);
}
}

} catch (Exception e) {}
return out;
}
public static List<String> getDisciplinas(String prof) {
List<String> out = new ArrayList<>();
try {
for (String[] a : getAtribuicoes(prof)) {
if (a.length >= 3 && !a[2].trim().isEmpty() && !out.contains(a[2].trim())) out.add(a[2].trim());
}
} catch (Exception e) {}
return out;
}

public static String validarDuracao(String hi, String hf, int tempo) {

try {
if (hi == null || hf == null || hi.isEmpty() || hf.isEmpty()) return "OK";
LocalTime i = LocalTime.parse(hi.substring(0, 5));
LocalTime f = LocalTime.parse(hf.substring(0,5));
long diff = Duration.between(i, f).toMinutes();
if (diff < 0) diff += 24 * 60;
if (diff < 5) return "Hora fim inferior - minimo 5min";
if (diff < tempo) return "De " + hi + " até " + hf + " são " + diff + "min, mas tempo é " + tempo + "min";
return "OK";
} catch (Exception e) { return "OK"; }
}
public static String[] getEpoca() {
try { return GerenciadorFazerProva.getEpoca(); }
catch (Exception e) { return new String[]{"2024-01-01", "2030-12-31"}; }

}
public static String getDataFimProva(String c) {
try { return GerenciadorFazerProva.getDataFimProva(c); } catch (Exception e) { return "N/A"; }
}
public static String getMotivoBloqueioGlobal() {
try { return GerenciadorFazerProva.getMotivoBloqueio(); } catch (Exception e) { return ""; }
}
public static int qtdAlunosFazendoProva(String caminhoProva, String nomeArquivo){
try{
String home = System.getProperty("user.home");
Path pasta = Paths.get(home, "zolan-data", "provas_em_andamento");
if(!Files.exists(pasta)) return 0;
File[] locks = pasta.toFile().listFiles(); if(locks==null) return 0;
int qtd=0; String nomeTxt = 

nomeArquivo.replace(".txt","");
for(File lock: locks){
try{
String conteudo = new String(Files.readAllBytes(lock.toPath()));
if(conteudo.contains(caminhoProva) || conteudo.contains(nomeTxt) || lock.getName().contains(nomeTxt)) qtd++;
}catch(Exception e){}
}
return qtd;
}catch(Exception e){ return 0; }
}
public static int getCapacidadeProva(String caminho){
try{
List<String> linhas = Files.readAllLines(Paths.get(caminho));
for(String l: linhas){
if(l.startsWith("CAPACIDADE=")) return Integer.parseInt(l.substring(11).replaceAll("[^0-9]",""));

}
}catch(Exception e){}
return 40;
}
public static int getTempoProva(String caminho){
try{
List<String> linhas = Files.readAllLines(Paths.get(caminho));
for(String l: linhas){
if(l.startsWith("TEMPO=")) return Integer.parseInt(l.substring(6).replaceAll("[^0-9]",""));
}
}catch(Exception e){}
return 30;
}
public static String validarAcessoProva(String caminho, String cursoReal, String classeReal, String turmaLetra, String extra){
try{
if(caminho==null) return "OK|2026-01-01|08:00|30|40";
List<String> linhas = Files.readAllLines(Paths.get(caminho));
String data="", hora="", tempo="30", cap="40", horaFim="";
for(String l: linhas){
if(l.startsWith("DATA=")) data=l.substring(5).trim();
if(l.startsWith("HORA=")) hora=l.substring(5).trim();
if(l.startsWith("HORAFIM=")) horaFim=l.substring(8).trim();
if(l.startsWith("TEMPO=")) tempo=l.substring(6).trim().replaceAll("[^0-9]","");
if(l.startsWith("CAPACIDADE=")) cap=l.substring(11).trim().replaceAll("[^0-9]","");
}
if(data.isEmpty()) data=LocalDate.now().toString();
if(hora.isEmpty()) hora="08:00";
if(tempo.isEmpty()) tempo="30";

if(cap.isEmpty()) cap="40";
if(horaFim.isEmpty()) horaFim=hora;
try{
LocalDate d = LocalDate.parse(data);
LocalTime h = LocalTime.parse(hora.substring(0,5));
LocalTime hf;
try{ hf = LocalTime.parse(horaFim.substring(0,5)); }catch(Exception e){ hf = h.plusMinutes(Integer.parseInt(tempo)); }
LocalDateTime ini = LocalDateTime.of(d,h);
LocalDateTime fim = LocalDateTime.of(d,hf);
if(fim.isBefore(ini)) fim = fim.plusDays(1);
LocalDateTime agora = LocalDateTime.now();
if(agora.isAfter(fim)) return "AVISO_PASSOU|"+data+"|"+hora+"|"+tempo+"|"+cap;
if(agora.isBefore(ini.minusMinutes(10))) return "AVISO_FUTURO|"+data+"|"+hora+"|"+tempo+"|"+cap;

}catch(Exception e){}
try{
int capacidade = Integer.parseInt(cap);
int fazendo = qtdAlunosFazendoProva(caminho, new File(caminho).getName());
if(fazendo >= capacidade) return "AVISO_SALA_CHEIA|"+data+"|"+hora+"|"+tempo+"|"+cap+"|"+fazendo;
}catch(Exception e){}
return "OK|"+data+"|"+hora+"|"+tempo+"|"+cap;
}catch(Exception e){ return "OK|2026-01-01|08:00|30|40"; }
}
public static List<Object[]> listarProvasParaAluno(String cursoReal, String classeReal, String turmaCompleta){
List<Object[]> out = new ArrayList<>();
try{
String home = System.getProperty("user.home");
Path pasta = Paths.get(home, "zolan-data", "provas");

if(!Files.exists(pasta)) return out;
File[] dirs = pasta.toFile().listFiles(); if(dirs==null) return out;
for(File pd: dirs){
if(!pd.isDirectory()) continue;
File[] arqs = pd.listFiles(); if(arqs==null) continue;
for(File f: arqs){
if(!f.getName().endsWith(".txt")) continue;
Object[] obj = new Object[12]; obj[1]=f.getName(); obj[4]=f.getAbsolutePath(); out.add(obj);
}
}
}catch(Exception e){}
return out;
}
}
