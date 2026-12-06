<%@page import="prova_2.GerenciadorReset"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String msg = "";
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String tipo = request.getParameter("tipo");
        String nome = request.getParameter("nome");
        if (nome == null || nome.trim().isEmpty()) {
            msg = "Escreve o teu nome.";
        } else {
            boolean existe = false;
            if ("aluno".equals(tipo)) {
                existe = GerenciadorReset.getDadosAluno(nome.trim()) != null;
            }
            if ("professor".equals(tipo)) {
                existe = GerenciadorReset.getDadosProfessor(nome.trim()) != null;
            }

            if (!existe) {
                msg = "Nome não encontrado na lista. Confirma como está na lista.";
            } else {
                GerenciadorReset.pedirResetSenha(tipo, nome.trim());
                msg = "Pedido enviado! Fala com o Admin para ele resetar a tua senha. Ele vai te dar uma senha temporária.";
            }
        }
    }
%>
<!DOCTYPE html><html><head><meta charset="UTF-8"><title>Esqueci a Senha</title>
 <meta name="viewport" content="width=device-width, initial-scale=1">
<link rel="stylesheet" href="zolan-final.css">
        <style>body{
                font-family:Arial;
                background:#f4f4f4;
                padding:20px
            }
            .box{
                background:#fff;
                max-width:450px;
                margin:auto;
                padding:25px;
                border-radius:10px
            }
            input,select{
                width:100%;
                padding:12px;
                margin:8px 0;
                border:1px solid #ccc;
                border-radius:5px;
                box-

                sizing:border-box
            }
            button{
                width:100%;
                padding:13px;
                background:#dc2626;
                color:#fff;
                border:none;
                border-radius:5px;
                font-weight:bold;
                cursor:pointer
            }</style>
    </head><body><div class="box"><h2>🔑 Esqueci a Minha Senha</h2>
            <p style="font-size:13px">Não consegues trocar sozinho, senão qualquer um trocava a senha de outro. Faz o pedido aqui e o Admin reseta para ti.</p>
            <% if (!msg.isEmpty()) {%><p style="background:#fef9c3;padding:10px;border-radius:5px"><%=msg%></p><% }%>
            <form method="post" action="esqueciSenha.jsp">
                <label>Tu és:</label><select name="tipo"><option value="aluno">Aluno</option><option value="professor">Professor</option></select>
                <label>Teu Nome Completo:</label><input 

                    name="nome" required placeholder="Como está na lista">
                <button>Pedir Reset ao Admin</button>
            </form>
            <p style="text-align:center"><a href="login.jsp">Voltar ao Login</a></p></div></body></html>
