import csv
import sqlite3

conexao = sqlite3.connect("ativos_ti.db")
cursor = conexao.cursor()

with open("dados_brutos/categorias.csv", mode="r", encoding="utf-8") as arquivo:
    leitor = csv.DictReader(arquivo)

    for linha in leitor:
        # Limpeza básica antes de gravar no banco
        nome_limpo = linha["nome_categoria"].strip().title()
        vida_util = int(linha["vida_util_meses"].strip())

        cursor.execute(
            """
            INSERT OR IGNORE INTO categorias_ativo (nome_categoria, vida_util_meses)
            VALUES (?, ?)
            """,
            (nome_limpo, vida_util),
        )

conexao.commit()
conexao.close()

print("Categorias importadas com sucesso!")