#!/usr/bin/env python3
"""Validate lid-extension.yaml and the integrations it lists against the JSON Schemas in schemas/.

Also checks that every `source:` file exists and stays inside the repo.
"""
import json
import pathlib
import sys
import urllib.parse

import jsonschema
import yaml

root = pathlib.Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else pathlib.Path(__file__).resolve().parent.parent
schemas = pathlib.Path(__file__).resolve().parent.parent / "schemas"
errors = []


def load_schema(name):
    return json.loads((schemas / name).read_text())


def check(doc, schema, label):
    for e in jsonschema.Draft202012Validator(schema).iter_errors(doc):
        where = "/".join(str(p) for p in e.absolute_path) or "(root)"
        errors.append(f"{label}: {where}: {e.message}")


ext = yaml.safe_load((root / "lid-extension.yaml").read_text())
check(ext, load_schema("extension.json"), "lid-extension.yaml")
integration_schema = load_schema("integration.json")
for rel in ext.get("integrations", []):
    doc = yaml.safe_load((root / rel).read_text())
    check(doc, integration_schema, rel)
    for kind in ("files", "scripts"):
        for prim in doc.get(kind, []):
            src = prim.get("source")
            if src is None:
                continue
            p = (root / src).resolve()
            if ".." in pathlib.PurePosixPath(src).parts or root not in p.parents:
                errors.append(f"{rel}: source {src} leaves the repo")
            elif not p.is_file():
                errors.append(f"{rel}: source {src} does not exist")

    # `credential` on an mcp entry (epic 109 contract section 6): it names a slot of this
    # integration that accepts the server's host, and replaces the Authorization header.
    slots = {s["name"]: s for s in doc.get("credentials", [])}
    for m in doc.get("mcp", []):
        slot = m.get("credential")
        if slot is None:
            continue
        label = f"{rel}: mcp {m.get('name')}"
        if slot not in slots:
            errors.append(f"{label}: credential {slot} is not a slot of the integration")
            continue
        if any(h.lower() == "authorization" for h in m.get("headers", {})):
            errors.append(f"{label}: headers may not set Authorization with credential")
        host = urllib.parse.urlsplit(m.get("url", "")).hostname
        for acc in slots[slot]["accepts"]:
            hosts = acc.get("rules", {}).get("hosts", [])
            if host not in hosts:
                errors.append(f"{label}: {acc['type']} rules.hosts lack the server host {host}")

if errors:
    print("\n".join(errors), file=sys.stderr)
    sys.exit(1)
print("manifests valid")
