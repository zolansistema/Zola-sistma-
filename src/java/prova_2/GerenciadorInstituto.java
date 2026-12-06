package prova_2;

import java.nio.file.Files;
import java.nio.file.Paths;

public class GerenciadorInstituto {

    private static final String PASTA_BASE = System.getProperty("user.home") + "//zolan-dados/";
    private static final String FICHEIRO_INSTITUTO = PASTA_BASE + "/instituto.txt";
    private static final String FICHEIRO_LOGO = PASTA_BASE + "/logo.jpg";

    public static void salvarNomeInstituto(String nome) {
        try {
            Files.createDirectories(Paths.get(PASTA_BASE));
            Files.write(Paths.get(FICHEIRO_INSTITUTO), (nome == null ? "" : nome).getBytes("UTF-8"));
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public static String getNomeInstituto() {
        try {
            if (Files.exists(Paths.get(FICHEIRO_INSTITUTO))) {
                return new String(Files.readAllBytes(Paths.get(FICHEIRO_INSTITUTO)), "UTF-8").trim();
            }
        } catch (Exception e) {
        }
        return "INSTITUTO TECNICO PRIVADO DE SAUDE MARIA UOMBA";
    }

    public static boolean existeLogo() {
        return Files.exists(Paths.get(FICHEIRO_LOGO));
    }

    public static boolean temLogo() {
        return existeLogo();
    }
}
