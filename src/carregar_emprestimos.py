import csv
import sqlite3


def converter_data(data_br: str) -> str | None:
    texto = data_br.strip()
    if not texto:
        return None
    dia, mes, ano = texto.split("/")
    return f"{ano}-{mes}-{dia}"


conexao = sqlite3.connect("ativos_ti.db")
cursor = conexao.cursor()

with open("dados_brutos/emprestimos.csv", mode="r", encoding="utf-8") as arquivo:
    leitor = csv.DictReader(arquivo)

    for linha in leitor:
        patrimonio = linha["codigo_patrimonio"].strip().upper()
        matricula = linha["matricula"].strip().upper()
        data_emp = converter_data(linha["data_emprestimo"])
        data_prev = converter_data(linha["data_prevista_devolucao"])
        data_real = converter_data(linha["data_devolucao_real"])
        obs = linha["observacoes"].strip() or None

        cursor.execute("SELECT id_ativo FROM ativos WHERE codigo_patrimonio = ?", (patrimonio,))
        ativo = cursor.fetchone()

        cursor.execute("SELECT id_colaborador FROM colaboradores WHERE matricula = ?", (matricula,))
        colab = cursor.fetchone()

        if ativo and colab:
            # Evita duplicar o mesmo empréstimo se o script rodar mais de uma vez
            cursor.execute(
                "SELECT 1 FROM emprestimos WHERE id_ativo = ? AND data_emprestimo = ?",
                (ativo[0], data_emp),
            )
            if not cursor.fetchone():
                cursor.execute(
                    """
                    INSERT INTO emprestimos
                    (id_ativo, id_colaborador, data_emprestimo, data_prevista_devolucao, data_devolucao_real, observacoes)
                    VALUES (?, ?, ?, ?, ?, ?)
                    """,
                    (ativo[0], colab[0], data_emp, data_prev, data_real, obs),
                )

conexao.commit()
conexao.close()

print("Emprestimos importados com sucesso!")