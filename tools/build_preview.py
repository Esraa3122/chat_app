"""Check the README screenshots and build a self-contained release gallery."""

from base64 import b64encode
from html import escape
from pathlib import Path
import re
import struct

root = Path(__file__).resolve().parents[1]
readme = (root / "README.md").read_text(encoding="utf-8")
entries = re.findall(r'<img src="(screenshots/[\w-]+\.png)" [^>]*alt="([^"]+)"', readme)
paths = [root / path for path, _ in entries]
if len(set(paths)) != len(entries) or not paths or set(paths) != set((root / "screenshots").glob("*.png")):
    raise ValueError("Link each screenshot exactly once from README.md with descriptive alt text")

cards = []
for path, (_, label) in zip(paths, entries):
    data = path.read_bytes()
    if not data.startswith(b"\x89PNG\r\n\x1a\n") or min(struct.unpack(">II", data[16:24])) < 300:
        raise ValueError(f"Invalid screenshot: {path.name}")
    src = b64encode(data).decode("ascii")
    label = escape(label)
    cards.append(f'<figure><button><img src="data:image/png;base64,{src}" alt="{label}"></button>'
                 f'<figcaption>{label}</figcaption></figure>')

page = """<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>E-Chat · Screen tour</title>
<style>
*{box-sizing:border-box}body{margin:auto;max-width:1080px;padding:24px;background:#f4f8ff;color:#112c48;font:16px/1.5 system-ui}
header{background:linear-gradient(115deg,#094282,#006d9d);color:white;border-radius:24px;padding:26px 6%}
h1{margin:0;font-size:2.5rem}main{display:grid;gap:24px;grid-template-columns:repeat(auto-fit,minmax(min(100%,258px),1fr));margin:28px auto}
figure{margin:0 auto;max-width:325px;text-align:center;font-weight:600}button{cursor:zoom-in;border:none;padding:0;background:transparent}
figure img{border-radius:19px;width:100%;box-shadow:0 6px 18px #1232}figcaption{padding:8px 0}
dialog{border:0;padding:10px;max-width:96vw;border-radius:20px}dialog img{max-width:88vw;max-height:80vh;display:block}
dialog button{padding:8px 12px;cursor:zoom-out;font:inherit}dialog::backdrop{background:#07192ddd}
</style>
<header><h1>E-Chat</h1>Chats, stories &amp; marketplace · Flutter screen tour
<p>Sample conversations and product listings. Select a screen to enlarge it.</p>
<div lang="ar" dir="rtl">صور من واجهات التطبيق ببيانات تجريبية. اضغطي على أي صورة لتكبيرها.</div></header>
<main>CARDS</main><dialog><button>Close ×</button><img alt=""></dialog>
<script>
const box=document.querySelector('dialog'), photo=box.querySelector('img');
for(const b of document.querySelectorAll('figure button')) b.onclick=()=>{
  photo.src=b.firstChild.src;photo.alt=b.firstChild.alt;box.showModal();
};
box.onclick=()=>box.close();
</script></html>"""
out = root / "build/distribution"
out.mkdir(parents=True, exist_ok=True)
(out / "E-Chat-Preview.html").write_text(page.replace("CARDS", "".join(cards)), encoding="utf-8")
print(f"Verified {len(entries)} screens")
