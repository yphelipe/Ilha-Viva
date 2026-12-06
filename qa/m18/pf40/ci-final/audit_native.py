#!/usr/bin/env python3
"""Read-only PF40 native artifact audit using PF39's published audit criteria.

Inputs are downloaded GitHub Actions ZIPs and normalized GitHub GET metadata.
Never compares with mutable working files: source comparison reads Git blobs.
"""
from __future__ import annotations

import argparse
import collections
import gzip
import hashlib
import io
import json
from pathlib import Path, PurePosixPath
import re
import subprocess
import zipfile

from PIL import Image
from cryptography.hazmat.primitives import hashes
from cryptography.hazmat.primitives.serialization.pkcs7 import load_der_pkcs7_certificates

SOURCE = "c8a4e2fac8f6b9e9ed3922f5010c3428980c5e38"
TREE = "f64f8ceb510095be62539a2ba01f479da1571cd2"
RUN = 47680466493
EXTENSIONS = {".gd", ".gdshader", ".tscn", ".tres", ".json", ".godot", ".cfg"}
ERROR_PATTERN = r"SCRIPT ERROR|Parse Error|Error loading|ERROR:|ObjectDB.*leaked|resources still in use|Resource still in use:|Leaked instance:|RID allocations"
V_SYNC = "Could not set V-Sync mode, as changing V-Sync mode is not supported by the graphics driver."
REQUIRED_GDC = [
    "animal", "animal_route", "vale", "npc", "visitante", "ui_clock",
    "qa_resident_load", "qa_world_time", "qa_oclusao",
    "sim/world_time", "sim/world_sim", "sim/poultry_care",
]
RESIDENT_IMAGES = {
    "pf40_01_carga_trabalho.png", "pf40_02_carga_rota_anterior.png",
    "pf40_03_carga_rota_futura.png",
}
TIME_IMAGES = {"pf39_tempo_1x.png", "pf39_tempo_10x.png", "pf39_tempo_60x.png"}


def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def write_json(path: Path, obj: object) -> bytes:
    raw = (json.dumps(obj, indent=2, ensure_ascii=False) + "\n").encode()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def members(archive: zipfile.ZipFile) -> dict[str, str]:
    out = {}
    for item in archive.infolist():
        if item.is_dir():
            continue
        name = item.filename.removeprefix("dist/")
        parts = PurePosixPath(name).parts
        if name.startswith("/") or ".." in parts:
            raise ValueError(f"Unsafe archive member: {name}")
        if name in out:
            raise ValueError(f"Duplicate archive member: {name}")
        out[name] = item.filename
    return out


def git_sources(repo: Path) -> list[dict]:
    tree = subprocess.check_output(["git", "rev-parse", SOURCE + "^{tree}"], cwd=repo, text=True).strip()
    if tree != TREE:
        raise ValueError(f"Unexpected source tree: {tree}")
    raw = subprocess.check_output(["git", "ls-tree", "-rz", "--full-tree", SOURCE, "godot"], cwd=repo)
    entries = []
    for row in raw.split(b"\0"):
        if not row:
            continue
        meta, path = row.split(b"\t", 1)
        mode, kind, oid = meta.decode().split()
        path = path.decode()
        if kind == "blob" and Path(path).suffix in EXTENSIONS:
            entries.append({"path": path, "git_blob": oid})
    request = "".join(item["git_blob"] + "\n" for item in entries).encode()
    response = subprocess.check_output(["git", "cat-file", "--batch"], cwd=repo, input=request)
    stream = io.BytesIO(response)
    for item in entries:
        oid, kind, length = stream.readline().decode().split()
        assert oid == item["git_blob"] and kind == "blob"
        data = stream.read(int(length))
        assert stream.read(1) == b"\n"
        item.update({"source_bytes": len(data), "source_sha256": sha(data), "data": data})
    return entries


def public_certificates(archive: zipfile.ZipFile) -> list[dict]:
    """Read only public PKCS7 certificates embedded in APK v1 signature blocks."""
    result = []
    for name in archive.namelist():
        if not name.startswith("META-INF/") or not name.endswith((".RSA", ".DSA", ".EC")):
            continue
        raw = archive.read(name)
        certificates = load_der_pkcs7_certificates(raw)
        result.append({"entry": name, "signature_block_sha256": sha(raw), "certificates": [
            {"sha256": cert.fingerprint(hashes.SHA256()).hex(), "subject": cert.subject.rfc4514_string(),
             "issuer": cert.issuer.rfc4514_string(), "serial_number_hex": format(cert.serial_number, "x")}
            for cert in certificates]})
    return result


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", required=True, type=Path)
    parser.add_argument("--project-artifact", required=True, type=Path)
    parser.add_argument("--apk-artifact", required=True, type=Path)
    parser.add_argument("--baseline-apk", required=True, type=Path,
                        help="Previously hash-verified PF39 APK for public signing-certificate comparison")
    parser.add_argument("--metadata", required=True, type=Path,
                        help="JSON with run, jobs, release, artifacts, using GitHub API fields")
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--scratch", required=True, type=Path)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    args.scratch.mkdir(parents=True, exist_ok=True)
    issues = []

    def require(condition: bool, label: str) -> None:
        if not condition:
            issues.append(label)
            print("AUDIT_FAILURE", label, flush=True)

    meta = json.loads(args.metadata.read_text())
    require(meta["run"]["head_sha"] == SOURCE and meta["run"]["id"] == RUN, "GitHub run identifies the immutable PF40 source")
    require(meta["run"]["status"] == "completed" and meta["run"]["conclusion"] == "success", "Native workflow completed successfully")
    require(meta["release"]["target_commitish"] == SOURCE, "Release targets the immutable PF40 source")
    write_json(args.output / "github_metadata.json", meta)
    artifact_meta = {item["name"]: item for item in meta["artifacts"]}
    archives = []
    opened = {}
    for label, path, name in [
        ("project", args.project_artifact, "Ilha-Viva-Godot-M05-projeto"),
        ("apk", args.apk_artifact, "Ilha-Viva-Godot-M05-APK"),
    ]:
        data = path.read_bytes()
        remote = artifact_meta[name]
        archive = zipfile.ZipFile(io.BytesIO(data))
        crc = archive.testzip()
        valid = len(data) == remote["size_in_bytes"] and "sha256:" + sha(data) == remote["digest"]
        require(valid, f"{label}: downloaded bytes match artifact API size and digest")
        require(crc is None, f"{label}: outer ZIP CRC")
        archives.append({"artifact_id": remote["id"], "artifact_name": name, "file": path.name,
                         "bytes": len(data), "sha256": sha(data), "api_bytes_and_digest_match": valid,
                         "crc_valid": crc is None, "crc_bad_member": crc, "entries": len(archive.infolist())})
        opened[label] = (archive, members(archive))
    project, project_members = opened["project"]
    apk_outer, apk_members = opened["apk"]

    package_data = project.read(project_members["Ilha_Viva_Godot_M05.zip"])
    apk_data = apk_outer.read(apk_members["Ilha_Viva_M05.apk"])
    (args.scratch / "Ilha_Viva_Godot_M05.zip").write_bytes(package_data)
    (args.scratch / "Ilha_Viva_M05.apk").write_bytes(apk_data)
    package = zipfile.ZipFile(io.BytesIO(package_data))
    package_members = members(package)
    apk = zipfile.ZipFile(io.BytesIO(apk_data))
    require(package.testzip() is None, "Editable project inner ZIP CRC")
    require(apk.testzip() is None, "APK inner ZIP CRC")
    release_files = []
    payloads = {"Ilha_Viva_Godot_M05.zip": package_data, "Ilha_Viva_M05.apk": apk_data}
    for name, member in project_members.items():
        basename = PurePosixPath(name).name
        if name.startswith("video/") and name.endswith(".mp4") or name.startswith("capturas/") and len(PurePosixPath(name).parts) == 2:
            payloads[basename] = project.read(member)
    for item in meta["release"]["assets"]:
        if item["name"] not in payloads:
            continue
        data = payloads[item["name"]]
        valid = len(data) == item["size"] and "sha256:" + sha(data) == item["digest"]
        require(valid, f"Release asset matches downloaded bytes: {item['name']}")
        release_files.append({"asset_id": item["id"], "name": item["name"], "bytes": len(data),
                              "sha256": sha(data), "api_bytes_and_digest_match": valid})
    require({"Ilha_Viva_Godot_M05.zip", "Ilha_Viva_M05.apk"} <= {item["name"] for item in release_files}, "Both core release assets verified")
    write_json(args.output / "archive_verification.json", {"source_commit": SOURCE, "archives": archives, "release_files": release_files})

    source_files = git_sources(args.repo)
    missing, mismatches = [], []
    for item in source_files:
        source = item.pop("data")
        name = item["path"]
        if name not in package_members:
            missing.append(name)
            item["present"] = False
            continue
        bundled = package.read(package_members[name])
        item.update({"present": True, "package_bytes": len(bundled), "package_sha256": sha(bundled), "equal": bundled == source})
        if bundled != source:
            mismatches.append(name)
    require(not missing and not mismatches, "Editable project contains exact immutable Git source blobs")
    source_raw = (json.dumps(source_files, indent=2, ensure_ascii=False) + "\n").encode()
    source_gz = gzip.compress(source_raw, mtime=0)
    (args.output / "source-files.json.gz").write_bytes(source_gz)
    write_json(args.output / "source-verification.json", {
        "source_commit": SOURCE, "source_tree": TREE, "method": "Exact immutable Git blobs, not mutable worktree files.",
        "extensions": sorted(EXTENSIONS), "files_checked": len(source_files), "missing": missing, "mismatches": mismatches,
        "package_bytes": len(package_data), "package_sha256": sha(package_data), "package_crc_valid": True,
        "package_zip_entries": len(package.infolist()), "files_manifest": {"path": "source-files.json.gz",
        "sha256": sha(source_gz), "uncompressed_sha256": sha(source_raw)},
    })

    baseline = json.loads((args.repo / "qa/m18/pf39/ci-final/apk_manifest_verification.json").read_text())
    manifest = apk.read("AndroidManifest.xml")
    same_manifest = len(manifest) == baseline["manifest_bytes"] and sha(manifest) == baseline["manifest_sha256"]
    offset = baseline["attribute_offset"]
    attribute = manifest[offset:offset + 20]
    same_attribute = attribute.hex() == baseline["attribute_bytes_hex"]
    require(same_manifest and same_attribute, "APK binary manifest matches independently interpreted PF39 baseline")
    abis = sorted({name.split("/")[1] for name in apk.namelist() if name.startswith("lib/") and name.endswith(".so")})
    require(abis == ["arm64-v8a"], "APK contains ARM64 only")
    json_names = sorted(name for name in apk.namelist() if name.startswith("assets/data/") and name.endswith(".json"))
    for name in json_names:
        json.loads(apk.read(name))
    scripts = []
    for script in REQUIRED_GDC:
        name = f"assets/scripts/{script}.gdc"
        require(name in apk.namelist(), "Exported bytecode present: " + name)
        if name in apk.namelist():
            data = apk.read(name)
            scripts.append({"path": name, "bytes": len(data), "sha256": sha(data)})
    steps = [step for job in meta["jobs"] for step in job["steps"]]
    export_steps = [step for step in steps if "Exportar APK" in step["name"]]
    require(export_steps and all(step["conclusion"] == "success" for step in export_steps), "CI apksigner and aapt2 export gate succeeded")
    write_json(args.output / "apk_manifest_verification.json", {
        "source_commit": SOURCE, "ci_run_id": RUN, "apk_bytes": len(apk_data), "apk_sha256": sha(apk_data),
        "apk_crc_valid": True, "apk_zip_entries": len(apk.infolist()), "manifest_bytes": len(manifest),
        "manifest_sha256": sha(manifest), "manifest_byte_identical_to_pf39": same_manifest,
        "method": "Byte-identical binary manifest and the 20 bytes of the previously interpreted orientation attribute; CI aapt2/apksigner step checked separately.",
        "attribute_offset": offset, "attribute_bytes_hex": attribute.hex(), "orientation": "userLandscape" if same_manifest and same_attribute else "unverified",
        "orientation_value": int.from_bytes(attribute[16:20], "little"), "native_abis": abis,
        "json_files": json_names, "json_count": len(json_names), "all_json_valid": True,
        "required_exported_scripts": scripts, "ci_export_steps": export_steps,
        "local_apksigner_executed": False, "physical_install_tested": False,
        "compiled_bytecode_claimed_equal_to_text_source": False, "signature_update_compatibility_claimed": False,
    })

    baseline_apk_data = args.baseline_apk.read_bytes()
    require(sha(baseline_apk_data) == baseline["apk_sha256"], "PF39 certificate comparison uses the verified PF39 APK")
    previous_certificates = public_certificates(zipfile.ZipFile(io.BytesIO(baseline_apk_data)))
    current_certificates = public_certificates(apk)
    previous_fingerprints = sorted(cert["sha256"] for block in previous_certificates for cert in block["certificates"])
    current_fingerprints = sorted(cert["sha256"] for block in current_certificates for cert in block["certificates"])
    require(bool(previous_fingerprints) and bool(current_fingerprints), "Public signing certificates extracted from both APKs")
    same_certificates = previous_fingerprints == current_fingerprints
    write_json(args.output / "apk-signature-comparison.json", {
        "source_commit": SOURCE, "method": "cryptography PKCS7 parser on public META-INF signature blocks; no private key read or stored.",
        "previous_apk_sha256": sha(baseline_apk_data), "current_apk_sha256": sha(apk_data),
        "previous_public_certificates": previous_certificates, "current_public_certificates": current_certificates,
        "same_certificate_fingerprints": same_certificates, "signing_certificate_changed": not same_certificates,
        "ci_apksigner_export_step_succeeded": bool(export_steps and all(step["conclusion"] == "success" for step in export_steps)),
        "local_signature_verification_executed": False, "in_place_update_claimed": False,
        "data_preservation_tested": False,
        "limitation": "Different public signing certificates require an explicit update/data-preservation review; do not claim that installing over PF39 will work." if not same_certificates else "Matching certificates alone do not prove a physical update or data-preservation test.",
    })
    if not same_certificates:
        print("AUDIT_OBSERVATION signing_certificate_changed", json.dumps({"PF39": previous_fingerprints, "PF40": current_fingerprints}), flush=True)

    log_files, invalid, warnings = [], [], []
    error_re = re.compile(ERROR_PATTERN, re.I)
    for name, member in sorted(project_members.items()):
        if not name.endswith(".log"):
            continue
        raw = project.read(member)
        text = raw.decode("utf-8", errors="replace")
        bad = [{"number": index, "line": line} for index, line in enumerate(text.splitlines(), 1) if error_re.search(line)]
        warns = [{"number": index, "line": line} for index, line in enumerate(text.splitlines(), 1) if re.search(r"WARNING:", line, re.I)]
        invalid.extend({"file": name, **item} for item in bad)
        warnings.extend({"file": name, **item} for item in warns)
        stored = Path("logs") / name
        stored_raw = raw
        if len(raw) > 20000:
            stored = Path(str(stored) + ".gz")
            stored_raw = gzip.compress(raw, mtime=0)
        target = args.output / stored
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(stored_raw)
        restored = gzip.decompress(stored_raw) if str(stored).endswith(".gz") else stored_raw
        require(restored == raw, "Archived log round-trip: " + name)
        markers = sorted(set(re.findall(r"\b[A-Z][A-Z0-9_]+_OK\b", text)))
        log_files.append({"file": name, "bytes": len(raw), "sha256": sha(raw), "archived": str(stored),
                          "stored_bytes": len(stored_raw), "markers": markers, "invalid_lines": bad, "warnings": warns})
    require(not invalid, "Distributed logs contain no script/resource/leak errors")
    require("oclusao.log" in project_members and "occlusion_gate.log" in project_members, "Real and synthetic occlusion logs are distributed")
    write_json(args.output / "logs.json", {"source_commit": SOURCE, "run_id": RUN, "count": len(log_files), "logs": log_files,
        "invalid_lines": invalid, "warning_lines": warnings, "verification_pattern": ERROR_PATTERN,
        "pattern_case_insensitive": True, "root_logs_count": sum("/" not in row["file"] for row in log_files),
        "video_logs_count": sum(row["file"].startswith("video/") for row in log_files),
        "warning_classification": {"vsync_unsupported": sum(V_SYNC in row["line"] for row in warnings),
        "other_warning_lines": [row for row in warnings if V_SYNC not in row["line"]]},
        "full_job_log_downloaded": False, "scope": "All distributed artifact logs; omitted logs are not covered."})

    captures = []
    for name, member in sorted(project_members.items()):
        if not name.endswith(".png"):
            continue
        raw = project.read(member)
        category = "synthetic_fixture" if name.startswith("qa/pf40/pf40-occlusion-gate/") else "architectural_viewport" if name.startswith("qa/pf40/occlusion-rendered/") else "game_viewport" if name.startswith("capturas/") else "unclassified"
        with Image.open(io.BytesIO(raw)) as image:
            image.load()
            size = list(image.size)
            colors = len(image.getcolors(maxcolors=10000000) or [])
        require(category != "unclassified", "PNG provenance classified: " + name)
        if category == "game_viewport":
            require(size[0] >= 640 and size[1] >= 360 and colors > 30, "Real game capture has expected dimensions/content: " + name)
        captures.append({"file": name, "category": category, "bytes": len(raw), "sha256": sha(raw), "size": size, "colors": colors, "decoded": True})
    counts = dict(collections.Counter(item["category"] for item in captures))
    require(counts.get("game_viewport") == 62, "62 real game captures are present, excluding synthetic fixtures")
    write_json(args.output / "captures.json", {"source_commit": SOURCE, "count": len(captures), "counts_by_provenance": counts, "files": captures,
        "scope": "Decode/hash inventory is distinct from human visual inspection. Synthetic PNGs are never counted as game captures."})

    scenes = []
    tests = {}
    for log_name, marker, result_marker, count in [("world_time.log", "PF39_WORLD_TIME", "", 47),
                                                 ("npc_time.log", "PF39_NPC_TIME", "PF39_NPC_TIME", 43),
                                                 ("clock_hud.log", "PF40_CLOCK_HUD", "PF40_CLOCK_HUD_RESULT", 86),
                                                 ("resident_load.log", "PF40_RESIDENT_LOAD", "PF40_RESIDENT_LOAD", 61)]:
        text = project.read(project_members[log_name]).decode()
        payload_lines = ([line for line in text.splitlines() if line.startswith('{"checks":')]
                         if not result_marker else
                         [line[len(result_marker) + 1:] for line in text.splitlines() if line.startswith(result_marker + " {")])
        require(len(payload_lines) == 1 and marker + "_OK" in text, "Test result and success marker: " + log_name)
        if payload_lines:
            result = json.loads(payload_lines[0])
            require(result["checks"] == count and not result["failures"], "Test check count and failures: " + log_name)
            tests[log_name] = result
    for width in (640, 780):
        for family, filename, checks, names in [
            ("pf39", "pf39_world_time_scene.json", 42, TIME_IMAGES),
            ("pf40-residents", "pf40_resident_load_scene.json", 59, RESIDENT_IMAGES),
        ]:
            folder = f"capturas/{family}-{width}x360"
            path = folder + "/" + filename
            raw = project.read(project_members[path])
            result = json.loads(raw)
            require(result["checks"] == checks and result["failures"] == [] and result["rendered"] is True and result["negative"] is False,
                    "Rendered positive scene: " + path)
            require(set(result["images"]) == names, "Exact scene capture names: " + path)
            for name in names:
                entry = next((item for item in captures if item["file"] == folder + "/" + name), None)
                require(entry is not None and entry["size"] == [width, 360], "Scene capture dimensions: " + folder + "/" + name)
            if family == "pf39":
                require([case["rate"] for case in result["cases"]] == [1, 10, 60], "Real scene includes all three speeds")
                require(all(case["speed_label"] == f"{int(case['rate'])}×" and case["hud_clock"] == "06:16" for case in result["cases"]), "PF39.V1/V2 labels corrected in real scene")
            else:
                require(all(result[k] is True for k in ["real_menu_signals", "hero_camera_staged", "other_fauna_paused"]), "Real menu signal provenance")
                require(all(result[k] is False for k in ["resident_positions_forced", "resident_routes_forced", "resident_activities_forced"]), "Resident state was not imposed")
                require(result["clock_step_minutes"] == 2.0 and len(result["cases"]) == 3, "Resident clock and case coverage")
                for index, case in enumerate(result["cases"]):
                    require(abs(case["after_load"]["clock"] - case["loaded_abs_minute"]) < 1e-7, "Resident clock rebased at load")
                    require(case["before_load"]["clock"] > case["loaded_abs_minute"] if index < 2 else case["before_load"]["clock"] < case["loaded_abs_minute"], "Earlier/later resident save exercised")
            target = args.output / "reports" / path
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(raw)
            scenes.append({"file": path, "sha256": sha(raw), "result": result})
    write_json(args.output / "pf40-test-results.json", tests)
    write_json(args.output / "scene-results.json", {"source_commit": SOURCE, "scenes": scenes})

    real_path = "qa/pf40/occlusion-rendered/oclusao.json"
    synthetic_path = "qa/pf40/pf40-occlusion-gate/pf40_occlusion_gate.json"
    real = json.loads(project.read(project_members[real_path]))
    synthetic = json.loads(project.read(project_members[synthetic_path]))
    require(real["passed"] is True and real["valid"] is True and real["errors"] == [] and real["defeitos"] == 0 and len(real["pontos"]) > 0,
            "Architectural viewport has valid, nonempty, zero-defect evidence")
    require(real["rendered"] is True and real["image_provider"] == "viewport" and real["scope"] == "architectural_facades_only", "Architectural report uses real viewport")
    require(real["visibility_threshold"] == 0.5 and real["other_actors_hidden"] is True and real["selected_buildings"] > 0, "Architectural scope and unchanged threshold declared")
    require(synthetic["checks"] == 124 and synthetic["failures"] == [] and len(synthetic["cases"]) == 16, "Synthetic QA contract regression passed")
    require(synthetic["rendered"] is False and synthetic["production_scene_tested"] is False, "Synthetic regression does not claim real scene rendering")
    require(all(case["accepted"] == case["expected"] and case["restored"] is True for case in synthetic["cases"]), "Every synthetic negative and state restoration was checked")
    for name, member in project_members.items():
        if name.startswith("qa/pf40/") and name.endswith(".json"):
            raw = project.read(member)
            json.loads(raw)
            target = args.output / "reports" / name
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(raw)
    write_json(args.output / "occlusion-verification.json", {"source_commit": SOURCE,
        "architectural_viewport": {"file": real_path, "points": len(real["pontos"]), "defects": real["defeitos"], "selected_buildings": real["selected_buildings"],
        "rendered": real["rendered"], "provider": real["image_provider"], "scope": real["scope"], "other_actors_hidden": real["other_actors_hidden"],
        "visibility_threshold": real["visibility_threshold"], "minimum_visibility": min(point["visibilidade"] for point in real["pontos"])},
        "synthetic_contract": {"file": synthetic_path, "checks": synthetic["checks"], "cases": len(synthetic["cases"]), "rendered": False},
        "limits": ["Architecture-only probe; not a complete tree-canopy or mixed-occluder test.", "Synthetic negative images are catalogued separately."]})

    summary = {"source_commit": SOURCE, "source_tree": TREE, "run_id": RUN,
        "issues": issues, "source_files": len(source_files), "source_missing": len(missing), "source_mismatches": len(mismatches),
        "apk_bytes": len(apk_data), "apk_sha256": sha(apk_data), "package_bytes": len(package_data), "package_sha256": sha(package_data),
        "png_counts": counts, "distributed_logs": len(log_files), "log_error_lines": len(invalid), "warnings": len(warnings),
        "real_architectural_points": len(real["pontos"]), "real_architectural_defects": real["defeitos"],
        "signing_certificate_changed": not same_certificates,
        "local_physical_install": False, "local_apksigner_executed": False, "human_art_approval": False}
    write_json(args.output / "audit-summary.json", summary)
    print(json.dumps(summary, ensure_ascii=False), flush=True)
    raise SystemExit(1 if issues else 0)


if __name__ == "__main__":
    main()
