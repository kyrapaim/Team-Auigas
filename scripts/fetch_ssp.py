#!/usr/bin/env python3
"""Fetch monthly crime data for 046 DP - Perus from the public SSP-SP API.

Writes data/ssp_perus.json (and a copy in the Flutter app assets).
Stdlib only. Usage: python3 scripts/fetch_ssp.py [year ...]
"""
import json, sys, datetime, urllib.request, pathlib

BASE = "https://www.ssp.sp.gov.br/v1/OcorrenciasMensais/RecuperaDadosMensaisAgrupados"
DISTRICT_ID = 1021  # 046 DP - Perus
MONTHS = ["janeiro", "fevereiro", "marco", "abril", "maio", "junho", "julho",
          "agosto", "setembro", "outubro", "novembro", "dezembro"]
ROOT = pathlib.Path(__file__).resolve().parent.parent


def fetch(year):
    url = f"{BASE}?ano={year}&grupoDelito=6&tipoGrupo=DISTRITO&idGrupo={DISTRICT_ID}"
    req = urllib.request.Request(url, headers={"User-Agent": "team-auigas-hackathon"})
    with urllib.request.urlopen(req, timeout=30) as r:
        body = json.load(r)
    if not body.get("success"):
        raise RuntimeError(f"SSP API returned success=false for {year}")
    out = {}
    published = 0
    for group in body["data"]:
        for row in group["listaDados"]:
            name = row["delito"]["delito"].strip()
            published = max(published, int(row.get("publicado") or 0))
            out[name] = [row.get(m) for m in MONTHS]
    return {"published_months": published, "crimes": out}


def main():
    years = [int(y) for y in sys.argv[1:]] or [datetime.date.today().year - 1,
                                               datetime.date.today().year]
    data = {
        "source": "SSP-SP, Dados Mensais (public API)",
        "district": "046 DP - Perus",
        "fetched_at": datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds"),
        "months": MONTHS,
        "years": {str(y): fetch(y) for y in years},
    }
    text = json.dumps(data, ensure_ascii=False, indent=1)
    for path in (ROOT / "data" / "ssp_perus.json",
                 ROOT / "flutter_application_1" / "assets" / "ssp_perus.json"):
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")
        print("wrote", path)


if __name__ == "__main__":
    main()
