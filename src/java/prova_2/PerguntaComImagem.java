
package prova_2;

public class PerguntaComImagem extends Pergunta {
private String respostaCorreta;
private String opcoesTexto;
private String[] opcoesImagem;
private String caminhoImagemPergunta;
private String tipoPergunta = "escolha";
private String professor;
private String classe;
private String turma;

public PerguntaComImagem(String disciplina, String enunciado, String respostaCorreta, String opcoesTexto, String caminhoImagemPergunta) {
super(disciplina, enunciado, respostaCorreta);
this.respostaCorreta = respostaCorreta == null ? "" : respostaCorreta.toLowerCase().trim();
this.opcoesTexto = opcoesTexto == null ? "" : opcoesTexto;

this.caminhoImagemPergunta = caminhoImagemPergunta == null ? "" : caminhoImagemPergunta.trim();
}

public PerguntaComImagem(String disciplina, String enunciado, String respostaCorreta, String[] opcoesImagem, String dummy) {
super(disciplina, enunciado, respostaCorreta);
this.respostaCorreta = respostaCorreta == null ? "" : respostaCorreta.toLowerCase().trim();
this.opcoesImagem = opcoesImagem;
this.caminhoImagemPergunta = "";
}

public PerguntaComImagem(String disciplina, String enunciado, String respostaCorreta, String opcoesTexto, String caminhoImagemPergunta, String tipoPergunta, String professor, String classe, String turma) {
super(disciplina, enunciado, respostaCorreta);

this.respostaCorreta = respostaCorreta == null ? "" : respostaCorreta.toLowerCase().trim();
this.opcoesTexto = opcoesTexto == null ? "" : opcoesTexto.trim();
this.caminhoImagemPergunta = caminhoImagemPergunta == null ? "" : caminhoImagemPergunta.trim();
this.tipoPergunta = tipoPergunta == null ? "escolha" : tipoPergunta;
this.professor = professor;
this.classe = classe;
this.turma = turma;
}

@Override public String getTipo() { return "IMAGEM"; }
public String getTipoPergunta() { return tipoPergunta; }
public void setTipoPergunta(String t) { this.tipoPergunta = t; }

@Override public String getRespostaCorreta() { return respostaCorreta; }

// CORRIGIDO - Agora retorna String[] igual a mãe
@Override
public String[] getOpcoes() {
if(opcoesImagem != null && opcoesImagem.length>0) return opcoesImagem;
if(opcoesTexto==null || opcoesTexto.trim().isEmpty()) return new String[0];
return opcoesTexto.split(";");
}

@Override public String getOpcoesTexto() { return opcoesTexto; }
public String[] getOpcoesImagem() { return opcoesImagem; }
public String getCaminhoImagemPergunta() { return caminhoImagemPergunta; }
public String getCaminhoImagem() { return 

caminhoImagemPergunta; }

@Override public String getImagens() { return caminhoImagemPergunta; }
@Override public String getImagem() { return caminhoImagemPergunta; }

public void setCaminhoImagemPergunta(String c) { this.caminhoImagemPergunta = c == null ? "" : c.trim(); }
public String getProfessor() { return professor; }
public void setProfessor(String p) { this.professor = p; }
public String getClasse() { return classe; }
public void setClasse(String c) { this.classe = c; }
public String getTurma() { return turma; }
public void setTurma(String t) { this.turma = t; }
public boolean temOpcoesImagem() { return opcoesImagem != null && opcoesImagem.length > 0; }
public boolean temImagem() { return 

caminhoImagemPergunta != null && !caminhoImagemPergunta.trim().isEmpty(); }

@Override public boolean avaliar(String r) { return avaliarNota(r) >= 1.0; }
@Override public double avaliarNota(String r) {
if (r == null) return 0.0;
return PerguntaDireta.normalizar(r).equals(respostaCorreta) ? 1.0 : 0.0;
}

public String toArquivo() {
String enunciado = getEnunciado() == null ? "" : getEnunciado().replace(";", ",").replace("\n", " ");
String resposta = getRespostaCorreta() == null ? "" : getRespostaCorreta().replace(";", ",");
String opcoes = getOpcoesTexto() == null ? "" : getOpcoesTexto().replace("\n", " ").trim();
String imagem = getCaminhoImagemPergunta() == null ? "" : getCaminhoImagemPergunta().trim();

if (opcoes.isEmpty()) {
return "PERGUNTA=IMAGEM;" + enunciado + ";" + resposta + ";;" + imagem + ";";
} else {
return "PERGUNTA=IMAGEM;" + enunciado + ";" + resposta + ";" + opcoes + ";" + imagem + ";";
}
}
}
