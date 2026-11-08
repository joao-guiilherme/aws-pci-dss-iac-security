#!/usr/bin/env python3
"""Compara os resultados do Checkov/Trivy entre os cenarios S1, S2 e S3.

Le  evidence/<cenario>/latest/{checkov.json,trivy.json}
Gera evidence/comparison.csv, evidence/comparison.md e evidence/failed_checks_diff.csv
Somente biblioteca padrao (sem dependencias).
"""
import csv
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EVID = ROOT / "evidence"
SCENARIOS = ["s1-baseline", "s2-intermediate", "s3-hardened"]


def load_json(path: Path):
    """Le JSON mesmo que haja texto (logs/banners) antes ou depois do documento."""
    if not path.exists():
        return None
    text = path.read_text(encoding="utf-8", errors="replace")
    dec = json.JSONDecoder()
    best = None
    for i, ch in enumerate(text):
        if ch not in "{[":
            continue
        try:
            obj, _ = dec.raw_decode(text[i:])
        except json.JSONDecodeError:
            continue
        items = obj if isinstance(obj, list) else [obj]
        if any(isinstance(x, dict) and ("results" in x or "Results" in x or "check_type" in x) for x in items):
            return obj
        if best is None and isinstance(obj, (dict, list)) and obj:
            best = obj
    return best


def checkov_stats(data):
    """Retorna (passed, failed, skipped, set_failed_ids, {id: name})."""
    if data is None:
        return None
    reports = data if isinstance(data, list) else [data]
    passed = failed = skipped = 0
    failed_ids, names = set(), {}
    for rep in reports:
        res = rep.get("results", {})
        summary = rep.get("summary", {})
        passed += summary.get(
            "passed", len(res.get("passed_checks", []))
        )
        skipped += summary.get(
            "skipped", len(res.get("skipped_checks", []))
        )
        failed += summary.get(
            "failed", len(res.get("failed_checks", []))
        )
        for chk in res.get("failed_checks", []):
            cid = chk.get("check_id", "?")
            failed_ids.add(cid)
            names[cid] = chk.get("check_name", "")
    return passed, failed, skipped, failed_ids, names


def trivy_stats(data):
    """Retorna dict severidade -> contagem de misconfigurations FAIL."""
    if data is None:
        return None
    counts = {"CRITICAL": 0, "HIGH": 0, "MEDIUM": 0, "LOW": 0}
    for res in data.get("Results", []) or []:
        for m in res.get("Misconfigurations", []) or []:
            if m.get("Status", "FAIL") == "FAIL":
                sev = m.get("Severity", "LOW")
                counts[sev] = counts.get(sev, 0) + 1
    return counts



def normalize_resource(check_id, resource):
    """Normaliza apenas equivalencias conhecidas entre os cenarios."""
    aliases = {
        (
            "CKV2_AWS_3",
            "module.security_baseline.aws_guardduty_detector.this[0]",
        ): "module.security_baseline.aws_guardduty_detector.this",
        (
            "CKV2_AWS_69",
            "module.data.aws_db_instance.replica[0]",
        ): "module.data.aws_db_instance.replica",
    }
    return aliases.get((check_id, resource), resource)


def main() -> int:
    rows, failed_sets, names = [], {}, {}
    evaluations = {}
    for sc in SCENARIOS:
        base = EVID / sc / "latest"
        ck = checkov_stats(load_json(base / "checkov.json"))
        tv = trivy_stats(load_json(base / "trivy.json"))
        row = {"scenario": sc}
        if ck:
            p, f, s, ids, nm = ck
            total = p + f
            row.update(
                checkov_passed=p,
                checkov_failed=f,
                checkov_skipped=s,
                checkov_pass_rate_pct=round(100 * p / total, 1) if total else 0.0,
            )
            failed_sets[sc] = ids
            names.update(nm)

            reports = load_json(base / "checkov.json")
            reports = reports if isinstance(reports, list) else [reports]
            scenario_evaluations = {}

            for report in reports:
                for status, field in (
                    ("PASS", "passed_checks"),
                    ("SKIPPED", "skipped_checks"),
                    ("FAIL", "failed_checks"),
                ):
                    for check in report.get("results", {}).get(field, []):
                        check_id = check.get("check_id")
                        if not check_id:
                            continue

                        key = (
                            check_id,
                            check.get("file_path") or "",
                            normalize_resource(
                                check_id, check.get("resource") or ""
                            ),
                        )

                        scenario_evaluations[key] = status
                        names[check_id] = check.get("check_name", "")

            evaluations[sc] = scenario_evaluations
        else:
            row.update(checkov_passed="n/a", checkov_failed="n/a", checkov_skipped="n/a", checkov_pass_rate_pct="n/a")
        if tv:
            row.update(trivy_critical=tv["CRITICAL"], trivy_high=tv["HIGH"], trivy_medium=tv["MEDIUM"], trivy_low=tv["LOW"])
        else:
            row.update(trivy_critical="n/a", trivy_high="n/a", trivy_medium="n/a", trivy_low="n/a")
        rows.append(row)

    if not any(r["checkov_passed"] != "n/a" or r["trivy_high"] != "n/a" for r in rows):
        print("Nenhuma evidência encontrada. Rode: make all-scenarios", file=sys.stderr)
        return 1

    fields = list(rows[0].keys())
    with open(EVID / "comparison.csv", "w", newline="", encoding="utf-8") as fh:
        w = csv.DictWriter(fh, fieldnames=fields)
        w.writeheader()
        w.writerows(rows)

    with open(EVID / "comparison.md", "w", encoding="utf-8") as fh:
        fh.write("| " + " | ".join(fields) + " |\n")
        fh.write("|" + "|".join(["---"] * len(fields)) + "|\n")
        for r in rows:
            fh.write("| " + " | ".join(str(r[k]) for k in fields) + " |\n")

    # Comparacao por check e recurso Terraform.
    all_keys = sorted(
        set().union(*(set(items) for items in evaluations.values()))
    ) if evaluations else []

    with open(EVID / "failed_checks_diff.csv", "w", newline="", encoding="utf-8") as fh:
        writer = csv.writer(fh)
        writer.writerow(
            ["check_id", "check_name", "file_path", "resource"] + SCENARIOS
        )

        for check_id, file_path, resource in all_keys:
            statuses = [
                evaluations.get(sc, {}).get(
                    (check_id, file_path, resource),
                    "NOT_EVALUATED"
                )
                for sc in SCENARIOS
            ]

            if "FAIL" in statuses:
                writer.writerow(
                    [check_id, names.get(check_id, ""), file_path, resource]
                    + statuses
                )

    print((EVID / "comparison.md").read_text(encoding="utf-8"))
    print(f"\nArquivos: {EVID/'comparison.csv'}, {EVID/'comparison.md'}, {EVID/'failed_checks_diff.csv'}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
