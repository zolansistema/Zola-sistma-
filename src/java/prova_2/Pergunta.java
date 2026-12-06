package prova_2;
import java.io.Serializable;
public abstract class Pergunta implements Serializable {
private static final long serialVersionUID = 1L;
private String disciplina;
private String enunciado;
private String respostaCorreta;

public Pergunta(String enunciado, String respostaCorreta) {
this("", enunciado, respostaCorreta);
}
public Pergunta(String disciplina, String enunciado, String respostaCorreta) {
this.disciplina = disciplina == null ? "" : disciplina;
this.enunciado = enunciado;
this.respostaCorreta = respostaCorreta;
}
public String getEnunciado() { return enunciado; }

public String getRespostaCorreta() { return respostaCorreta; }
public String getDisciplina() { return disciplina; }
public void setDisciplina(String disciplina) { this.disciplina = disciplina; }
public String getTipo() { return "PERGUNTA"; }
public String getTipoPergunta() { return getTipo(); }

// AGORA COMPATÍVEL - filha pode retornar String[]
public String[] getOpcoes() { return new String[0]; }

// Para salvar no txt - junta com ;
public String getOpcoesTexto() {
String[] arr = getOpcoes();
if(arr==null || arr.length==0) return "";
return String.join(";", arr);
}

public String getImagens() { return ""; }
public String getImagem() { return ""; }

public void setEnunciado(String enunciado) { this.enunciado = enunciado; }
public void setRespostaCorreta(String respostaCorreta) { this.respostaCorreta = respostaCorreta; }
public abstract boolean avaliar(String respostaAluno);
public double avaliarNota(String respostaAluno) { return avaliar(respostaAluno) ? 1.0 : 0.0; }
@Override
public String toString() { return getTipo() + " - " + enunciado; }
}
