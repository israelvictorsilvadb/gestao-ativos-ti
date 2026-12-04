import sqlite3
import subprocess
import sys
from pathlib import Path

raiz = Path(__file__).resolve().parent.parent
src_dir = raiz / "src"
db_path = raiz / "ativos_ti.db"

etapas = [
    ("Recriando banco, índices, triggers e views", "setup_db.py"),
    ("Carregando departamentos", "carregar_departamentos.py"),
    ("Carregando categorias de ativo", "carregar_categorias.py"),
    ("Carregando colaboradores", "carregar_colaboradores.py"),
    ("Carregando ativos", "carregar_ativos.py"),
    ("Carregando empréstimos", "carregar_emprestimos.py"),
]


def executar_pipeline() -> None:
    print("=== INICIANDO PIPELINE: GESTÃO DE ATIVOS DE TI ===\n")

    for descricao, nome_script in etapas:
        caminho_script = src_dir / nome_script
        print(f"[->] {descricao} ({nome_script})...")
        subprocess.run(
            [sys.executable, str(caminho_script)],
            cwd=raiz,
            check=True,
        )

    print("\n=== VALIDAÇÃO DAS VIEWS ANALÍTICAS ===")
    with sqlite3.connect(db_path) as conn:
        cursor = conn.cursor()

        cursor.execute(
            "SELECT nome_categoria, total_ativos, disponiveis, emprestados, valor_total_investido "
            "FROM vw_inventario_resumo ORDER BY valor_total_investido DESC"
        )
        print("\n[vw_inventario_resumo]")
        for linha in cursor.fetchall():
            print(
                f"  - {linha[0]}: total={linha[1]} | disp={linha[2]} | emp={linha[3]} | R$ {linha[4]:.2f}"
            )

        cursor.execute(
            "SELECT codigo_patrimonio, modelo, colaborador, nome_departamento, situacao_prazo "
            "FROM vw_emprestimos_ativos"
        )
        emprestimos_abertos = cursor.fetchall()
        print(f"\n[vw_emprestimos_ativos] ({len(emprestimos_abertos)} em aberto)")
        for linha in emprestimos_abertos:
            print(f"  - {linha[0]} ({linha[1]}) -> {linha[2]} [{linha[3]}] | {linha[4]}")

    print("\n=== PIPELINE CONCLUÍDO COM SUCESSO ===")


if __name__ == "__main__":
    executar_pipeline()