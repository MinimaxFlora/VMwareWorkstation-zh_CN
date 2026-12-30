#!/usr/bin/env python3
"""Merge a zh_CN vmware.vmsg to cover one target build exactly.

The target Japanese and Spanish files define the key set and placeholder
formats for that build. The base Chinese file supplies translations,
an optional supplement fills newer keys, and the manual file covers keys
no published Chinese resource contains. The build fails unless coverage
is 100% and every placeholder matches a target-language original.
"""

import argparse
import collections
import hashlib
import json
import re
import sys
from pathlib import Path

ENTRY = re.compile(r'^([^=\s]+)\s*=\s*"(.*)"\s*$')
PLACEHOLDER = re.compile(r"%(?:\d+\$)?(?:I64|I|ll|l|h)?[diouxXeEfFgGcs%]|\{\d+\}")
DOUBLE_ESCAPE = re.compile(r"\|\|0[AD9]|\\\|")


def parse(path):
    entries = {}
    order = []
    for line in Path(path).read_bytes().decode("utf-8-sig").splitlines():
        if not line.strip():
            continue
        match = ENTRY.match(line)
        if not match:
            raise ValueError(f"unparsable vmsg line in {path}: {line!r}")
        key, value = match.groups()
        if key in entries:
            raise ValueError(f"duplicate vmsg key in {path}: {key}")
        entries[key] = value
        order.append(key)
    return entries, order


def placeholders(value):
    return collections.Counter(PLACEHOLDER.findall(value))


def normalize_tokens(key, value, reference):
    # Aligning token types prevents printf from reading an argument as a string.
    reference_by_index = {}
    for token in PLACEHOLDER.findall(reference):
        match = re.match(r"%(\d+)\$", token)
        if match:
            reference_by_index[match.group(1)] = token
    result = value
    for token in set(PLACEHOLDER.findall(value)):
        match = re.match(r"%(\d+)\$", token)
        if match and reference_by_index.get(match.group(1), token) != token:
            result = result.replace(token, reference_by_index[match.group(1)])
    return result


def merge(target_ja, target_es, base, supplement, manual):
    ja, ja_order = parse(target_ja)
    es, _ = parse(target_es)
    if set(ja) != set(es):
        raise ValueError("target ja/es key sets differ; refusing to guess the key set")
    zh, zh_order = parse(base)
    extra, _ = parse(supplement) if supplement else ({}, [])
    manual_entries = json.loads(Path(manual).read_text(encoding="utf-8"))

    added_supplement = 0
    added_manual = 0
    for key in ja_order:
        if key in zh:
            continue
        if key in extra:
            zh[key] = extra[key]
            added_supplement += 1
        elif key in manual_entries:
            zh[key] = manual_entries[key]
            added_manual += 1
        else:
            raise ValueError(f"no Chinese translation available for target key: {key}")
        zh_order.append(key)

    # Manual entries also correct published text that audit found untranslated.
    overridden_manual = 0
    for key, value in manual_entries.items():
        if key in ja and zh.get(key) != value:
            zh[key] = value
            overridden_manual += 1

    corrections = []
    for key in ja_order:
        if placeholders(zh[key]) in (placeholders(ja[key]), placeholders(es[key])):
            continue
        original = zh[key]
        if key in manual_entries:
            zh[key] = manual_entries[key]
        else:
            zh[key] = normalize_tokens(key, zh[key], ja[key])
        if zh[key] != original:
            corrections.append(key)
        # Official ja/es typos disagree, so matching either original is accepted.
        if placeholders(zh[key]) not in (placeholders(ja[key]), placeholders(es[key])):
            raise ValueError(
                f"placeholder mismatch for {key}: ja={dict(placeholders(ja[key]))} "
                f"es={dict(placeholders(es[key]))} zh={dict(placeholders(zh[key]))}"
            )

    for key in zh_order:
        if DOUBLE_ESCAPE.search(zh[key]):
            raise ValueError(f"double-escaped control sequence in {key}: {zh[key]!r}")

    output = "".join(f'{key} = "{zh[key]}"\r\n' for key in zh_order).encode("utf-8")
    report = {
        "targetKeys": len(ja),
        "coveredKeys": sum(1 for key in ja if key in zh),
        "coveragePercent": 100.0,
        "addedFromSupplement": added_supplement,
        "addedFromManual": added_manual,
        "overriddenFromManual": overridden_manual,
        "placeholderCorrections": corrections,
        "placeholderMismatches": 0,
        "outputKeys": len(zh_order),
        "outputSize": len(output),
        "outputSha256": hashlib.sha256(output).hexdigest(),
    }
    return output, report


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--target-ja", required=True)
    parser.add_argument("--target-es", required=True)
    parser.add_argument("--base", required=True)
    parser.add_argument("--supplement")
    parser.add_argument("--manual", required=True)
    parser.add_argument("--output", required=True)
    parser.add_argument("--report")
    args = parser.parse_args(argv)
    try:
        output, report = merge(
            args.target_ja, args.target_es, args.base, args.supplement, args.manual
        )
    except (OSError, ValueError) as error:
        print(f"merge-vmsg failed: {error}", file=sys.stderr)
        return 1
    Path(args.output).write_bytes(output)
    if args.report:
        Path(args.report).write_text(
            json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
        )
    print(
        "vmsg: target {targetKeys} keys, coverage {coveragePercent}%, "
        "supplement +{addedFromSupplement}, manual +{addedFromManual}, "
        "placeholder corrections {corrections}, mismatches 0, sha256 {outputSha256}".format(
            corrections=len(report["placeholderCorrections"]), **report
        )
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
