
package prova_2;

import java.io.File;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Prova {

public static final String PASTA_BASE = System.getProperty("user.home") + "//zolan-dados/";
public static final String PASTA_PROVAS = PASTA_BASE + "provas/";
public static final String PASTA_FIGURAS = PASTA_BASE + "figuras/";

static {
try {
Files.createDirectories(Paths.get(PASTA_PROVAS));
Files.createDirectories(Paths.get(PASTA_FIGURAS));
} catch (Exception e) {}
}

// LISTAR PROVAS DO PROFESSOR - SUBSTITUI GerenciadorMaterias.listarProvasDoProfessor
public static List<Object[]> listarProvasDoProfessor(String prof, String filtro) {
List<Object[]> lista = new ArrayList<>();
try {
File pasta = new File(PASTA_PROVAS);
if (!pasta.exists()) return lista;
for (File f : pasta.listFiles()) {
if (f == null || !f.isFile()) continue;
String nome = f.getName().toLowerCase();
// filtra por nome do professor no nome do arquivo
if (!nome.contains(prof.toLowerCase().replaceAll("\s+","_")) && !nome.contains(prof.toLowerCase())) {

// tenta ler a primeira linha pra ver se é do prof
try {
List<String> linhas = Files.readAllLines(f.toPath());
if (linhas.isEmpty()) continue;
String primeira = linhas.get(0);
if (!primeira.toLowerCase().contains(prof.toLowerCase())) continue;
} catch (Exception e) { continue; }
}
try {
// Usa o GerenciadorFazerProva pra extrair info, mas se não tiver, monta básico
Object[] info = extrairInfo(f);
if (info != null) lista.add(info);
} catch (Exception e) {}
}
} catch (Exception e) {}
return lista;
}


private static Object[] extrairInfo(File f) {
try {
List<String> linhas = Files.readAllLines(f.toPath());
if (linhas.isEmpty()) return null;
String primeira = linhas.get(0);
// primeira linha é grande com metadados: DISCIPLINA=...;CURSO=... etc
Map<String,String> mapa = new HashMap<>();
for (String part : primeira.split(";")) {
String[] kv = part.split("=",2);
if (kv.length==2) mapa.put(kv[0].trim().toUpperCase(), kv[1].trim());
}
// Monta Object[] no mesmo formato que tua JSP espera:
// [0]=caminho, [1]=disciplina, [5]=data, [6]=horaIni, [7]=horaFim, [8]=tempo, [9]=curso, [10]=classeTurma, [11]=trimestre, [12]=tipo,[13]=qtd, [14]=capacidade
Object[] arr = new Object[15];
arr[0] = mapa.getOrDefault("PROF", "");
arr[1] = mapa.getOrDefault("DISCIPLINA", mapa.getOrDefault("DISC", ""));
arr[4] = f.getAbsolutePath();
arr[5] = mapa.getOrDefault("DATA", "");
arr[6] = mapa.getOrDefault("HORA", mapa.getOrDefault("HORAINI",""));
arr[7] = mapa.getOrDefault("HORAFIM", "");
arr[8] = mapa.getOrDefault("TEMPO", "30");
arr[9] = mapa.getOrDefault("CURSO", "");
arr[10] = mapa.getOrDefault("CLASSE", "") + " " + mapa.getOrDefault("TURMA","");
arr[11] = mapa.getOrDefault("TRIMESTRE", "");
arr[12] = mapa.getOrDefault("TIPO", "");
arr[13] = String.valueOf(linhas.size()-1);
arr[14] = mapa.getOrDefault("CAPACIDADE", "40");
return arr;
} catch (Exception e) { return null; }

}
}
