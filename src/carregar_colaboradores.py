import csv
import sqlite3

conexao = sqlite3.connect("ativos_ti.db")
cursor = conexao.cursor()

with open("dados_brutos/colaboradores.csv", mode="r", encoding="utf-8") as arquivo:
    leitor = csv.DictReader(arquivo)

    for linha in leitor:
        matricula = linha["matricula"].strip().upper()
        nome = linha["nome_completo"].strip()
        email = linha["email"].strip().lower()
        cargo = linha["cargo"].strip()
        nome_depto = linha["departamento"].strip()
        ativo = 1 if linha["ativo"].strip().lower() == "sim" else 0

        # Busca o id_departamento correspondente na tabela departamentos
        cursor.execute(
            "SELECT id_departamento FROM departamentos WHERE nome_departamento = ?",
            (nome_depto,),
        )
        resultado = cursor.fetchone()

        if resultado:
            id_departamento = resultado[0]
            cursor.execute(
                """
                INSERT OR IGNORE INTO colaboradores
                (matricula, nome_completo, email, cargo, id_departamento, ativo)
                VALUES (?, ?, ?, ?, ?, ?)
                """,
                (matricula, nome, email, cargo, id_departamento, ativo),
            )

conexao.commit()
conexao.close()

print("Colaboradores importados com sucesso!")