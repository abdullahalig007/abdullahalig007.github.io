#!/usr/bin/env python3
"""Check repository-local HTML references, accessibility basics and shared navigation."""
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import urlsplit, unquote, urljoin
import sys
import xml.etree.ElementTree as ET

ROOT=Path(__file__).resolve().parents[1]
ORIGIN="https://abdullahalig007.github.io"
PAGES=sorted(ROOT.glob("*.html"))
class Page(HTMLParser):
    def __init__(self,text):
        super().__init__(convert_charrefs=True)
        self.ids=[]; self.refs=[]; self.labels=set(); self.inputs=[]; self.h1=0
        self.lang=None; self.title=False; self.skip=0; self.nav=[]; self.in_nav=False; self.images=[]
        self.feed(text)
    def handle_starttag(self,tag,attrs):
        a=dict(attrs)
        if tag in ("pre","script","style"):
            if tag=="script" and a.get("src"): self.refs.append(a["src"])
            self.skip+=1
        if self.skip: return
        if a.get("id"): self.ids.append(a["id"])
        if tag=="html": self.lang=a.get("lang")
        if tag=="title": self.title=True
        if tag=="h1": self.h1+=1
        if tag=="label" and a.get("for"): self.labels.add(a["for"])
        if tag=="input" and a.get("type")!="hidden": self.inputs.append(a)
        if tag=="img": self.images.append(a)
        if tag=="nav" and a.get("id")=="site-nav": self.in_nav=True
        if self.in_nav and tag=="a": self.nav.append(a.get("href"))
        for key in ("href","src"):
            if a.get(key) is not None: self.refs.append(a[key])
    def handle_endtag(self,tag):
        if tag in ("pre","script","style"): self.skip=max(0,self.skip-1)
        if tag=="nav" and self.in_nav: self.in_nav=False

pages={p.name:Page(p.read_text(encoding="utf-8")) for p in PAGES}
errors=[]; count=0; external=set()
for name,p in pages.items():
    if p.lang!="en-GB" or p.h1!=1 or not p.title: errors.append(f"{name}: language/title/H1")
    if len(p.ids)!=len(set(p.ids)): errors.append(f"{name}: duplicate IDs")
    for a in p.inputs:
        if not (a.get("aria-label") or a.get("aria-labelledby") or a.get("id") in p.labels):
            errors.append(f"{name}: unlabelled input {a.get('id')}")
    for a in p.images:
        if "alt" not in a: errors.append(f"{name}: missing image alt")
    for ref in p.refs:
        if ref=="#": errors.append(f"{name}: placeholder #"); continue
        url=urlsplit(urljoin(ORIGIN+"/"+name,ref))
        if url.scheme not in ("http","https"): continue
        if url.netloc!=urlsplit(ORIGIN).netloc:
            external.add(url._replace(fragment="").geturl()); continue
        count+=1
        dest=unquote(url.path).lstrip("/") or "index.html"
        path=(ROOT/dest).resolve()
        if not path.is_relative_to(ROOT) or not path.exists(): errors.append(f"{name}: missing {ref}")
        elif dest in pages and url.fragment and unquote(url.fragment) not in pages[dest].ids: errors.append(f"{name}: missing anchor {ref}")
if len({tuple(p.nav) for p in pages.values()})!=1: errors.append("Shared navigation differs")
ns={"s":"http://www.sitemaps.org/schemas/sitemap/0.9"}
sitemap={unquote(urlsplit(e.text).path).lstrip("/") or "index.html" for e in ET.parse(ROOT/"sitemap.xml").findall(".//s:loc",ns)}
if sitemap!=set(pages)-{"404.html"}: errors.append(f"Sitemap difference: {sitemap ^ (set(pages)-{'404.html'})}")
print(f"{len(pages)} pages; {count} local references; {len(external)} distinct external URLs")
for e in errors: print("FAIL:",e)
if errors: sys.exit(1)
print("Static checks passed.")
if "--external" in sys.argv:
    import concurrent.futures, urllib.request, urllib.error
    def probe(url):
        try:
            req=urllib.request.Request(url,headers={"User-Agent":"AcademicWebsiteLinkAudit/1.0"},method="GET")
            with urllib.request.urlopen(req,timeout=12) as resp: return (resp.status,url,resp.geturl())
        except urllib.error.HTTPError as e: return (e.code,url,"HTTP error; review manually")
        except Exception as e: return ("UNKNOWN",url,str(e))
    with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:
        results=list(pool.map(probe,sorted(external)))
    report=ROOT/"external-link-report.tsv"
    report.write_text("status\turl\tresult\n"+"\n".join("\t".join(map(str,x)) for x in results)+"\n",encoding="utf-8")
    print(f"External report: {report.name}; {sum(not isinstance(r[0],int) or r[0]>=400 for r in results)} require manual review. Blocking/timeout does not prove a dead link.")
