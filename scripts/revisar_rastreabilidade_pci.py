import csv
import re
from pathlib import Path
from datetime import datetime, timezone

ROOT = Path(__file__).resolve().parents[1]
BASE = ROOT / "evidencias/final/analise-academica"

ENTRADA = BASE / "matriz-rastreabilidade-tecnica.csv"
SAIDA = BASE / "revisao-rastreabilidade-pci-dss.csv"
RELATORIO = BASE / "pendencias-validacao-pci-dss.md"

PADROES = {
    "Criptografia": r"encrypt|kms|ssl|tls|sse",
    "Auditoria": r"cloudtrail|logging|log_group|audit",
    "Monitoramento": r"guardduty|securityhub|alarm|config",
    "Identidade": r"iam|mfa|password|policy",
    "Protecao": r"waf|inspector|malware|object_lock",
}

def ler_csv(caminho):
    with caminho.open(encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))

def candidatos(valor):
    return [
        x.strip().strip("`")
        for x in re.split(r"[;,]", valor or "")
        if x.strip()
    ]

def analisar_arquivo(nome):
    caminho = ROOT / nome

    if not caminho.is_file():
        return False, [], []

    if caminho.suffix not in {".tf", ".md", ".hcl"}:
        return True, [], []

    texto = caminho.read_text(
        encoding="utf-8",
        errors="replace"
    )

    categorias = []
    referencias = []

    for categoria, padrao in PADROES.items():
        if re.search(padrao, texto, re.IGNORECASE):
            categorias.append(categoria)

    for numero, linha in enumerate(texto.splitlines(), 1):
        if re.search(
            r"\b(resource|data|module|variable|output)\s+\"",
            linha
        ):
            referencias.append(f"{nome}:{numero}")

    return True, categorias, referencias[:10]

dados = ler_csv(ENTRADA)

if len(dados) != 28:
    raise SystemExit(
        f"Quantidade inesperada de itens: {len(dados)}"
    )

linhas = []
pendencias = []

for item in dados:
    arquivos = candidatos(item["Arquivos candidatos"])

    existentes = []
    ausentes = []
    categorias = set()
    referencias = []

    for nome in arquivos:
        existe, categorias_encontradas, refs = analisar_arquivo(nome)

        if existe:
            existentes.append(nome)
            categorias.update(categorias_encontradas)
            referencias.extend(refs)
        else:
            ausentes.append(nome)

    situacao = (
        "ARQUIVOS_NAO_LOCALIZADOS"
        if ausentes
        else "ARQUIVOS_LOCALIZADOS_SEM_VALIDACAO_SEMANTICA"
    )

    linhas.append({
        "Item": item["Item"],
        "Requisito PCI DSS": item["Requisito PCI DSS"],
        "Tema": item["Tema"],
        "Arquivos localizados": "; ".join(existentes),
        "Arquivos ausentes": "; ".join(ausentes),
        "Categorias encontradas": "; ".join(sorted(categorias)),
        "Referencias de codigo": "; ".join(referencias[:15]),
        "Situacao tecnica": situacao,
        "Validacao normativa": "PENDENTE",
        "Conclusao de conformidade": "NAO_DEMONSTRADA",
        "Limitacoes": item["Limitacoes"],
    })

    pendencias.append(
        f"| {item['Item']} | {item['Requisito PCI DSS']} | "
        f"{situacao} | PENDENTE |"
    )

campos = list(linhas[0])

with SAIDA.open("w", encoding="utf-8-sig", newline="") as f:
    writer = csv.DictWriter(f, fieldnames=campos)
    writer.writeheader()
    writer.writerows(linhas)

texto = [
    "# Pendências de validação PCI DSS",
    "",
    f"Gerado em UTC: {datetime.now(timezone.utc).isoformat()}",
    "",
    "## Critério metodológico",
    "",
    "A presença de arquivos e palavras-chave no código não comprova "
    "implementação efetiva, cobertura integral ou conformidade PCI DSS.",
    "",
    "Todos os mapeamentos permanecem sujeitos à conferência "
    "com o PCI DSS v4.0.1 e seus procedimentos de teste.",
    "",
    "| Item | Requisito | Situação técnica | Validação normativa |",
    "|---|---|---|---|",
    *pendencias,
    "",
    "## Limitações",
    "",
    "- Nenhum recurso foi provisionado na AWS.",
    "- Testes Terraform executados com providers simulados.",
    "- Checkov e Trivy realizam avaliações estáticas.",
    "- Referências de código são candidatas, não evidência normativa conclusiva.",
    "- Políticas e procedimentos organizacionais não são comprovados por IaC.",
    "",
]

RELATORIO.write_text("\n".join(texto), encoding="utf-8")

print("===== REVISAO DE RASTREABILIDADE =====")
print("Itens avaliados:", len(linhas))
print(
    "Com arquivos ausentes:",
    sum(bool(x["Arquivos ausentes"]) for x in linhas)
)
print("Matriz:", SAIDA.relative_to(ROOT))
print("Relatorio:", RELATORIO.relative_to(ROOT))
