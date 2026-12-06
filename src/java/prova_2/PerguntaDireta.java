
package prova_2;
import java.text.Normalizer;
public class PerguntaDireta extends Pergunta{
private String respostaCorreta;

public PerguntaDireta(String disciplina, String enunciado, String respostaCorreta) {
super(disciplina, enunciado, respostaCorreta);
this.respostaCorreta = normalizar(respostaCorreta);
}

@Override public String getTipo() { return "DIRETA"; }
@Override public String getRespostaCorreta() { return respostaCorreta; }

@Override public String[] getOpcoes() { return new String[0]; }
@Override public String getOpcoesTexto() { 

return ""; }
@Override public String getImagens() { return ""; }
@Override public String getImagem() { return ""; }

@Override public boolean avaliar(String r) { return avaliarNota(r) >= 1.0; }
@Override public double avaliarNota(String r) {
if (r == null) return 0.0;
return normalizar(r).equals(respostaCorreta) ? 1.0 : 0.0;
} 

public static String normalizar(String s) {
if (s == null) return "";
s = s.toLowerCase().trim();
s = Normalizer.normalize(s, Normalizer.Form.NFD).replaceAll("[^\\p{ASCII}]","");
return s.replace(" "," ").trim();
}
} 

