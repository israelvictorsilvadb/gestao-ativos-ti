import csv
import sqlite3


conexao = sqlite3.connect("ativos_ti.db")
cursor = conexao.cursor()


with open("dados_brutos/departamentos.csv", mode="r", encoding="utf-8") as arquivo:
    leitor = csv.DictReader(arquivo)

    for linha in leitor:
        cursor.execute(
            """
            INSERT OR IGNORE INTO departamentos (nome_departamento, centro_custo)
            VALUES (?, ?)
            """,
            (linha["nome_departamento"], linha["centro_custo"]),
        )


conexao.commit()
conexao.close()

print("Departamentos importados com sucesso!")