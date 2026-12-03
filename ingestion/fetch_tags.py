"""Baixa o mapa de tags da Steam (id → nome) e grava o seed do dbt.

Uso (a partir da raiz do projeto):
    uv run python ingestion/fetch_tags.py
"""

import csv
from pathlib import Path

import httpx

OUTPUT_FILE = Path("dbt/seeds/steam_tags.csv")
URL = "https://api.steampowered.com/IStoreService/GetTagList/v1/"
USER_AGENT = (
    "steam-bestsellers-decade/0.1 (+https://github.com/arthurdurso/steam-bestsellers-decade)"
)


def main() -> None:
    # 1. Buscar
    response = httpx.get(
        URL,
        params={"language": "english"},
        headers={"User-Agent": USER_AGENT},
        timeout=30,
    )
    response.raise_for_status()

    # 2. Extrair (ordenado por id, para o arquivo sair sempre igual e o diff no git ficar limpo)
    tags = sorted(response.json()["response"]["tags"], key=lambda t: t["tagid"])

    # 3. Gravar
    OUTPUT_FILE.parent.mkdir(parents=True, exist_ok=True)
    with open(OUTPUT_FILE, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=["tag_id", "tag_name"], lineterminator="\n")
        writer.writeheader()
        for tag in tags:
            writer.writerow({"tag_id": tag["tagid"], "tag_name": tag["name"].strip()})

    print(f"{len(tags)} tags gravadas em {OUTPUT_FILE}")


if __name__ == "__main__":
    main()
