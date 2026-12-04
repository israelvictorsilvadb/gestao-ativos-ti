import csv
import sqlite3

conexao = sqlite3.connect("ativos_ti.db")
cursor = conexao.cursor()

with open("dados_brutos/ativos.csv", mode="r", encoding="utf-8") as arquivo:
    leitor = csv.DictReader(arquivo)

    for linha in leitor:
        patrimonio = linha["codigo_patrimonio"].strip().upper()
        serie = linha["numero_serie"].strip().upper()
        marca = linha["marca"].strip()
        modelo = linha["modelo"].strip()
        nome_categoria = linha["categoria"].strip()

        # Converte data de DD/MM/AAAA para AAAA-MM-DD (padrão do SQLite)
        dia, mes, ano = linha["data_aquisicao"].strip().split("/")
        data_iso = f"{ano}-{mes}-{dia}"

        # Limpa "R$ 6.500,00" para o número decimal 6500.0
        valor_texto = (
            linha["valor_aquisicao"]
            .replace("R$", "")
            .replace(".", "")
            .replace(",", ".")
            .strip()
        )
        valor = float(valor_texto)

        status = linha["status"].strip().upper()

        # Busca o id_categoria correspondente na tabela categorias_ativo
        cursor.execute(
            "SELECT id_categoria FROM categorias_ativo WHERE nome_categoria = ?",
            (nome_categoria,),
        )
        resultado = cursor.fetchone()

        if resultado:
            id_categoria = resultado[0]
            cursor.execute(
                """
                INSERT OR IGNORE INTO ativos
                (codigo_patrimonio, numero_serie, marca, modelo, id_categoria, data_aquisicao, valor_aquisicao, status)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (patrimonio, serie, marca, modelo, id_categoria, data_iso, valor, status),
            )

conexao.commit()
conexao.close()

print("Ativos importados com sucesso!")