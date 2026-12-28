"""Regenerate the web file sprite from the pinned Material Icon Theme npm archive.

Run only when updating the catalogue. Normal web builds use the checked-in files.
https://registry.npmjs.org/material-icon-theme/-/material-icon-theme-5.41.0.tgz
"""
from hashlib import sha256
from pathlib import Path
import json
import sys
import tarfile
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parent
DIGEST = "4cea1bd14637a465c01c1dcc11ffdf2b953de73e30d5e3215c3e828e0218bf6f"
# Only file types used by the web UI. No folder themes or VS Code runtime.
ICONS = """
javascript javascript-map typescript typescript-def java javaclass jar react react_ts vue
svelte astro angular html css css-map sass less postcss svg markdown mdx document readme
license changelog git diff lock log c h cpp hpp csharp objective-c objective-cpp go go-mod
rust python python-misc jupyter kotlin dart swift scala ruby php lua perl r julia groovy
elixir erlang haskell clojure zig fsharp ocaml assembly fortran pascal webassembly powershell
console vim database json yaml toml xml docker nodejs npm pnpm yarn tsconfig jsconfig eslint
prettier vite webpack babel tailwindcss editorconfig makefile cmake maven gradle settings
tune vscode nginx http graphql proto pdf word powerpoint table image audio video zip font
exe dll lib hex figma adobe-illustrator adobe-photoshop epub android key certificate test-js
test-ts test-jsx playwright vitest jest next nuxt deno bun asciidoc tex mermaid drawio
handlebars ejs pug razor shader unity godot vue-config terraform hcl nix gemfile elm
solidity crystal cuda scheme lisp nim
""".split()


def symbol(key, svg, extensions, filenames):
    # Normalize presentation inherited from the source SVG and Rewire's outline icons.
    icon = ET.fromstring(svg)
    ident = "file-icon-" + key
    node = ET.Element("symbol", id=ident, viewBox=icon.attrib["viewBox"], stroke="none",
                      fill=icon.get("fill", "#000"))
    # Darken the cut-out JS letters on the light sidebar without outlining the logo.
    if key == "javascript":
        ET.SubElement(node, "rect", x="5", y="7", width="8", height="6", fill="#212121")
    node.extend(icon)
    for attr, table in (("data-extensions", extensions), ("data-filenames", filenames)):
        keys = sorted(k for k, v in table.items() if v == key)
        if keys:
            node.set(attr, " ".join(keys))
    if not node.get("data-extensions") and not node.get("data-filenames"):
        raise ValueError("Unmapped icon " + key)
    for elem in node.iter():
        elem.tag = elem.tag.removeprefix("{http://www.w3.org/2000/svg}")
        if elem.tag not in ("symbol", "g", "path", "circle", "ellipse", "rect",
                            "defs", "linearGradient", "stop"):
            raise ValueError(elem.tag)
        for attr in ("style", "data-mit-no-recolor", "aria-label"):
            elem.attrib.pop(attr, None)
        # Independent SVG files reuse gradient IDs. The page has one shared ID space.
        if elem is not node and "id" in elem.attrib:
            elem.set("id", ident + "-" + elem.get("id"))
        if elem.get("fill", "").startswith("url(#"):
            elem.set("fill", elem.get("fill").replace("url(#", "url(#" + ident + "-"))
    return ET.tostring(node, encoding="unicode")


def associations(data):
    # The project listing only exposes basenames. Ignore path-specific rules.
    return {k.lower(): v for k, v in data.items() if "/" not in k and v in ICONS}


archive = Path(sys.argv[1])
if sha256(archive.read_bytes()).hexdigest() != DIGEST:
    raise SystemExit("Expected the material-icon-theme 5.41.0 npm tarball")
with tarfile.open(archive, "r:gz") as package:
    def read(path):
        return package.extractfile("package/" + path).read()

    theme = json.loads(read("dist/material-icons.json"))
    filenames = associations(theme["fileNames"])
    extensions = associations(theme["fileExtensions"])
    filenames.update({"cargo.toml": "rust", "package-lock.json": "npm"})
    extensions["ogg"] = "audio"  # Preserve Rewire's existing audio association.
    symbols = []
    for key in sorted(ICONS):
        light = key + "_light"
        asset = light if light in theme["iconDefinitions"] else key
        symbols.append(symbol(key, read("icons/" + asset + ".svg"), extensions, filenames))
    (ROOT / "LICENSE").write_bytes(read("LICENSE"))
    (ROOT / "material.symbols.html").write_text("\n".join(symbols) + "\n", encoding="utf-8")
    print(len(symbols), "icons,", len(extensions), "extensions,", len(filenames), "filenames")
