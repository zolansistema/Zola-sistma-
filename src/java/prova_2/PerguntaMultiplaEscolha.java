package prova_2;

public class PerguntaMultiplaEscolha extends Pergunta {
private String respostaCorreta;
private String opcoesTexto;

public PerguntaMultiplaEscolha(String disciplina, String enunciado, String respostaCorreta, String opcoesTexto){
super(disciplina, enunciado, respostaCorreta);
this.respostaCorreta = respostaCorreta==null?"":respostaCorreta.toLowerCase().trim();
this.opcoesTexto = opcoesTexto==null?"":opcoesTexto;
}

@Override public String getTipo(){ return "MULTIPLA"; }
@Override public String getRespostaCorreta(){ 

return respostaCorreta; }
@Override public String[] getOpcoes(){
if(opcoesTexto==null || opcoesTexto.isEmpty()) return new String[0];
return opcoesTexto.split(";");
}
@Override public String getOpcoesTexto(){ return opcoesTexto; }
@Override public String getImagens(){ return ""; }
@Override public String getImagem(){ return ""; }
@Override public boolean avaliar(String r){ return avaliarNota(r)>=1.0; }
@Override public double avaliarNota(String r){
if(r==null) return 0.0;
return PerguntaDireta.normalizar(r).equals(respostaCorreta) ? 1.0 : 0.0;
}
}
