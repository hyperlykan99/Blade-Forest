#!/usr/bin/env python3
"""Build the three M1-A upload packages (BF_StyleA_Forest / _Village / _Resources).

Each package is ONE self-contained .glb: every member model becomes its own top-level node
(imported by Roblox as one MeshPart named after the node), laid out on an inspection grid,
sharing one material and one embedded texture. Geometry, UVs and normals are copied unchanged
from the hash-verified KayKit CC0 originals. No scripts, no extensions, no external URIs.

Usage: build_m1a.py <kaykit_root> <out_dir>
  kaykit_root = .../HEX-Forge-Asset-Library/originals/kaykit
Prints a JSON report (members, triangles, sizes, sha256) for the import log.
"""
import hashlib, io, json, os, struct, sys
from PIL import Image

FOREST = "KayKit-Forest-Nature-Pack-free/files/KayKit_Forest_Nature_Pack_1.0_FREE/Assets/gltf/"
HEX = "KayKit-Medieval-Hexagon-Pack-free/files/KayKit_Medieval_Hexagon_Pack_1.0_FREE/Assets/gltf/"
RES = "KayKit-Resource-Bits-free/files/KayKit_ResourceBits_1.0_FREE/Assets/gltf/"

# (short_id from collections/blade-forest-shortlist.csv, relative gltf path, group)
PACKAGES = {
    "BF_StyleA_Forest": [
        # 14 choppable trees (all 14 shortlisted Forest trees)
        *[(s, FOREST + n + "_Color1.gltf", "tree") for s, n in [
            ("a4a3072d5e20", "Tree_1_A"), ("f33c03e79d74", "Tree_1_B"), ("9816a7916fbf", "Tree_1_C"),
            ("f33e293a089d", "Tree_2_A"), ("33a129558004", "Tree_2_B"), ("ad470c400603", "Tree_2_C"),
            ("a3af7ca0a683", "Tree_2_D"), ("e2a97ef2677e", "Tree_2_E"), ("1b2b2e90e499", "Tree_3_A"),
            ("3497da7d34ce", "Tree_3_B"), ("68788efa6539", "Tree_3_C"), ("5eb7d2c7028c", "Tree_4_A"),
            ("bbb5f1c9ea87", "Tree_4_B"), ("7c3b2ff53503", "Tree_4_C")]],
        # 6 bare / depleted trees (all 6 shortlisted)
        *[(s, FOREST + n + "_Color1.gltf", "bare") for s, n in [
            ("c90a41e78cf4", "Tree_Bare_1_A"), ("67c7aaddf7f5", "Tree_Bare_1_B"), ("0741ee6c2489", "Tree_Bare_1_C"),
            ("e55cbdd064c4", "Tree_Bare_2_A"), ("4486ca8127ac", "Tree_Bare_2_B"), ("c54c14a3589d", "Tree_Bare_2_C")]],
        # 8 bushes
        *[(s, FOREST + n + "_Color1.gltf", "bush") for s, n in [
            ("208520ceed31", "Bush_1_E"), ("86df089c5ede", "Bush_3_A"), ("1b3ab9620be2", "Bush_1_C"),
            ("bf2e7deb1c3e", "Bush_2_C"), ("c3bb3accec3e", "Bush_2_E"), ("183cc716bb8f", "Bush_3_C"),
            ("c46afb9b93fa", "Bush_4_C"), ("0e186e9ff5f9", "Bush_4_E")]],
        # 12 rocks and cliff pieces
        *[(s, FOREST + n + "_Color1.gltf", "rock") for s, n in [
            ("4f163642914e", "Rock_1_J"), ("4337604abbf0", "Rock_3_K"), ("5d3ca5ae6731", "Rock_1_K"),
            ("692ae3b59e8d", "Rock_1_M"), ("f930b914202a", "Rock_1_N"), ("ef36cd2b0640", "Rock_1_P"),
            ("742829d5f500", "Rock_2_E"), ("f3a25ee66e34", "Rock_2_G"), ("91fe1a879ac2", "Rock_3_B"),
            ("8a4871791242", "Rock_3_G"), ("f8ae61af31d8", "Rock_3_M"), ("ed84dd3a75d9", "Rock_3_Q")]],
        # 4 grass tufts (single-sided variants: lowest triangle cost)
        *[(s, FOREST + n + "_Singlesided_Color1.gltf", "grass") for s, n in [
            ("4f284dccfda5", "Grass_2_C"), ("ace95c72bb91", "Grass_1_C"), ("a58e4c82ac12", "Grass_1_D"),
            ("515521f2cd25", "Grass_2_D")]],
    ],
    "BF_StyleA_Village": [
        # 11 blue-roof buildings (12 shortlisted; the mine is left out, Timber Haven has no mining)
        *[(s, HEX + "buildings/blue/building_" + n + "_blue.gltf", "building") for s, n in [
            ("d6be04f2adef", "market"), ("7d965075dbd6", "blacksmith"), ("ae022406de00", "lumbermill"),
            ("275a50521f39", "tavern"), ("babba4cf0762", "tower_A"), ("1ca54cf08de6", "tower_B"),
            ("c3ba4792d246", "home_A"), ("901723909489", "home_B"), ("9f1fb649d89e", "well"),
            ("9c5010ea9218", "windmill"), ("fafd3a5c9a10", "watermill")]],
        # fences (all 4 shortlisted fence pieces)
        *[(s, HEX + "buildings/neutral/" + n + ".gltf", "fence") for s, n in [
            ("737a3af41d59", "fence_wood_straight"), ("3ec0a77e9a4b", "fence_wood_straight_gate"),
            ("77f22fce16c0", "fence_stone_straight"), ("11a5010d3896", "fence_stone_straight_gate")]],
        # 4 chopped stumps (all 4 shortlisted)
        *[(s, HEX + "decoration/nature/" + n + ".gltf", "stump") for s, n in [
            ("510c75dd0f39", "tree_single_A_cut"), ("ff5cb04fb25e", "tree_single_B_cut"),
            ("25b6f0830285", "trees_A_cut"), ("9cf756f9fc27", "trees_B_cut")]],
        # 17 props
        *[(s, HEX + "decoration/props/" + n + ".gltf", "prop") for s, n in [
            ("9c89a1591700", "barrel"), ("836b0e3cda1f", "bucket_empty"), ("39791011fed1", "bucket_water"),
            ("5cd4fb4ff5dd", "crate_A_big"), ("7da5bd2cbb55", "crate_A_small"), ("6583b1455e94", "crate_B_big"),
            ("eaf243aefbe0", "crate_long_A"), ("f17238cdaf1f", "crate_long_C"), ("f28727cbff29", "crate_open"),
            ("d364dfeaf2ce", "flag_blue"), ("ed997af181ed", "ladder"), ("2e9da9fab30c", "pallet"),
            ("ccbad5817510", "sack"), ("25e3bd866873", "tent"), ("2fd88c5beac0", "weaponrack"),
            ("cdf778581e89", "wheelbarrow"), ("d72ac01f2d9b", "resource_lumber")]],
    ],
    "BF_StyleA_Resources": [
        *[(s, RES + n + ".gltf", "wood") for s, n in [
            ("a07d85518deb", "Wood_Log_A"), ("8e4fb1916d1f", "Wood_Log_B"), ("ce24860bc28c", "Wood_Log_Stack"),
            ("b3a52b6bda12", "Wood_Plank_A"), ("dab15d077ab2", "Wood_Plank_B"), ("2565507f7444", "Wood_Plank_C"),
            ("281c84a9a3b1", "Wood_Planks_Stack_Large"), ("a53743328785", "Wood_Planks_Stack_Medium"),
            ("568c96d26e85", "Wood_Planks_Stack_Small")]],
        ("883724c44118", RES + "Gold_Nuggets.gltf", "reward"),
    ],
}
EXPECTED = {"BF_StyleA_Forest": 44, "BF_StyleA_Village": 36, "BF_StyleA_Resources": 10}
SPACING = 8.0  # metres between grid cells (inspection layout only)


def pad4(b, fill=b"\x00"):
    return b + fill * ((4 - len(b) % 4) % 4)


def build(root, name, members, out_dir):
    out = {"asset": {"version": "2.0", "generator": "HEX Forge build_m1a.py"}, "scene": 0,
           "scenes": [{"name": name, "nodes": []}], "nodes": [], "meshes": [], "accessors": [],
           "bufferViews": [], "buffers": [], "materials": [], "textures": [], "images": [], "samplers": []}
    blob = bytearray()
    image_src = None
    report = []
    cols = 8
    for i, (sid, rel, group) in enumerate(members):
        path = os.path.join(root, rel)
        base = os.path.dirname(path)
        g = json.load(open(path))
        assert not g.get("extensionsUsed"), rel
        assert len(g.get("images", [])) == 1 and len(g["materials"]) == 1, rel
        assert len(g["scenes"]) == 1 and len(g["scenes"][0]["nodes"]) == 1, rel
        root_idx = g["scenes"][0]["nodes"][0]
        node = g["nodes"][root_idx]
        assert not any(k in node for k in ("translation", "rotation", "scale", "matrix")), rel
        img_uri = g["images"][0]["uri"]
        if image_src is None:
            image_src = os.path.join(base, img_uri)
        else:
            assert os.path.basename(image_src) == img_uri, f"{rel} uses a second texture {img_uri}"
        data = open(os.path.join(base, g["buffers"][0]["uri"]), "rb").read()
        boff = len(blob)
        blob += pad4(data)
        bv0 = len(out["bufferViews"])
        for bv in g["bufferViews"]:
            bv = dict(bv); bv["buffer"] = 0; bv["byteOffset"] = bv.get("byteOffset", 0) + boff
            out["bufferViews"].append(bv)
        ac0 = len(out["accessors"])
        tris = 0
        mn = [1e9] * 3; mx = [-1e9] * 3
        for ac in g["accessors"]:
            ac = dict(ac); ac["bufferView"] += bv0
            out["accessors"].append(ac)
        me0 = len(out["meshes"])
        for mesh in g["meshes"]:
            prims = []
            for p0 in mesh["primitives"]:
                p = json.loads(json.dumps(p0))
                assert p.get("mode", 4) == 4, rel
                assert "NORMAL" in p["attributes"] and "TEXCOORD_0" in p["attributes"], rel
                p["attributes"] = {k: v + ac0 for k, v in p["attributes"].items()}
                p["indices"] += ac0
                p["material"] = 0
                tris += g["accessors"][p0["indices"]]["count"] // 3
                prims.append(p)
            out["meshes"].append({"name": mesh.get("name", node["name"]), "primitives": prims})
        # bounds of the root mesh (sub-parts sit on top of it)
        if "mesh" in node:
            pos = g["accessors"][g["meshes"][node["mesh"]]["primitives"][0]["attributes"]["POSITION"]]
            mn, mx = pos["min"], pos["max"]
        no0 = len(out["nodes"])
        for k, n0 in enumerate(g["nodes"]):
            n = json.loads(json.dumps(n0))
            if "mesh" in n: n["mesh"] += me0
            if "children" in n: n["children"] = [c + no0 for c in n["children"]]
            if k == root_idx:
                n["translation"] = [(i % cols) * SPACING, 0.0, (i // cols) * SPACING]
            out["nodes"].append(n)
        out["scenes"][0]["nodes"].append(no0 + root_idx)
        report.append({"short_id": sid, "node": node["name"], "group": group, "triangles": tris,
                       "parts": len(g["nodes"]), "size_m": [round(b - a, 3) for a, b in zip(mn, mx)],
                       "base_y_m": round(mn[1], 3), "source": rel})
    assert len(members) == EXPECTED[name], (name, len(members))
    # one shared material + texture, copied from the first member's material
    first = json.load(open(os.path.join(root, members[0][1])))
    mat = dict(first["materials"][0])
    mat["pbrMetallicRoughness"] = dict(mat.get("pbrMetallicRoughness", {}))
    mat["pbrMetallicRoughness"]["baseColorTexture"] = {"index": 0}
    out["materials"] = [mat]
    out["samplers"] = first.get("samplers", [{}])[:1] or [{}]
    img = Image.open(image_src)
    w, h = img.size
    if max(w, h) > 1024:
        s = 1024 / max(w, h); img = img.resize((round(w * s), round(h * s)), Image.LANCZOS)
    pb = io.BytesIO(); img.save(pb, "PNG", optimize=True); png = pb.getvalue()
    out["bufferViews"].append({"buffer": 0, "byteOffset": len(blob), "byteLength": len(png)})
    blob += pad4(png)
    out["images"] = [{"name": os.path.splitext(os.path.basename(image_src))[0], "mimeType": "image/png",
                      "bufferView": len(out["bufferViews"]) - 1}]
    out["textures"] = [{"sampler": 0, "source": 0}]
    out["buffers"] = [{"byteLength": len(blob)}]
    js = pad4(json.dumps(out, separators=(",", ":")).encode(), b" ")
    glb = struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(js) + 8 + len(blob))
    glb += struct.pack("<II", len(js), 0x4E4F534A) + js + struct.pack("<II", len(blob), 0x004E4942) + bytes(blob)
    dst = os.path.join(out_dir, name + ".glb")
    open(dst, "wb").write(glb)
    return {"package": name, "file": os.path.basename(dst), "bytes": len(glb),
            "sha256": hashlib.sha256(glb).hexdigest(), "meshes": len(members),
            "triangles": sum(r["triangles"] for r in report), "texture": os.path.basename(image_src),
            "texture_px": list(img.size), "members": report}


if __name__ == "__main__":
    root, out_dir = sys.argv[1], sys.argv[2]
    os.makedirs(out_dir, exist_ok=True)
    res = [build(root, n, m, out_dir) for n, m in PACKAGES.items()]
    json.dump(res, open(os.path.join(out_dir, "M1A_build_report.json"), "w"), indent=1)
    for r in res:
        print(r["package"], r["meshes"], "meshes", r["triangles"], "tris", r["bytes"], "bytes", r["texture"], r["texture_px"], r["sha256"][:16])
