"""Bind plain-text editions and the 66-book WEB USFM into offline chapters.
Inputs belong in dev/book_text. See art/editions.md for upstream links.
"""
from pathlib import Path
import re, json, zipfile

source=Path(__file__).parent/"book_text"
dest=source.parent.parent/"art"
patterns={
    1727:(50,r"PREFACE TO .* EDITION|BOOK [IVX]+|FOOTNOTES:",24),
    132:(200,r"INTRODUCTION|Chapter [IVX]+\. .+",13),
    2680:(43,r"INTRODUCTION|THE \w+ BOOK|APPENDIX|NOTES|GLOSSARY",12),
    1004:(215,r"(?:Inferno|Purgatorio|Paradiso): Canto [IVXL]+|APPENDIX",100),
    345:(70,r"CHAPTER [IVX]+",27),
    84:(40,r"(?:Chapter|Letter) \d+",24),
    1184:(140,r"Chapter \d+\. .+|FOOTNOTES:",117),
    1497:(25,r"INTRODUCTION AND ANALYSIS\.|BOOK [IVX]+\.",10),
    2701:(300,r"CHAPTER \d+\. .+|Epilogue|ETYMOLOGY\.|EXTRACTS\. \(Supplied.+",135),
}

def save(code,sections):
    assert all(name and text and "\ufffd" not in text for name,text in sections)
    print(code,len(sections),len(" ".join(body for _,body in sections).split()),sections[-1][0])
    path=dest/f"volume_{code}.json"
    path.write_text(json.dumps(sections,ensure_ascii=False,separators=(',',':')),encoding="utf-8")

for n,(first,rx,count) in patterns.items():
    raw=(source/f"{n}.txt").read_text(encoding="utf-8-sig")
    raw=raw.split("*** START")[1].split("*** END")[0].split("***",1)[1].strip()
    parts=[("Title & contents",[])]
    for i,s in enumerate(raw.split("\n")):
        s=s.strip()
        if i>=first and re.fullmatch(rx,s):
            title=s.title() if s in ["INTRODUCTION","GLOSSARY","APPENDIX","FOOTNOTES:","NOTES"] else s
            parts.append((title.rstrip(":"),[]))
        else:
            parts[-1][1].append(s)
    assert len([1 for name,_ in parts if re.match(r"BOOK |CHAPTER |Chapter |THE \w+ BOOK|.*: Canto ",name)])==count,n
    sections=[]
    for title,lines in parts:
        text="\n".join(lines).strip()
        # Keep the verse, title pages, tables of contents and indented lists intact.
        if n!=1004 and title!="Title & contents":
            text=re.sub(r"(?<!\n)\n(?!\n)"," ",text)
        text=re.sub(r"\n{3,}","\n\n",text)
        text=re.sub(r"(?<!\w)_([^_\n]+)_(?!\w)",r"\1",text)
        sections.append([title,text])
    save(n,sections)

z=zipfile.ZipFile(source/'engwebp_usfm.zip')
def clean(line):
    line=re.sub(r'\\\+?w ([^|\\]+)\|[^\\]*\\\+?w\*',r'\1',line)
    line=re.sub(r'\\\+?\w+\*? ?',lambda m: "" if not "*" in m[0] else m[0].split("*")[-1],line)
    return re.sub(" +"," ",line.strip())

bible=[]
verses=0
for name in sorted((n for n in z.namelist() if n.endswith(".usfm")),key=lambda n:int(n.split('-')[0])):
    s=z.read(name).decode("utf-8-sig")
    label=re.search(r'^\\h (.+)',s,re.M)[1].strip()
    chapters=re.split(r'^\\c (\d+)\s*$',s,flags=re.M)
    for i in (range(1,len(chapters),2) if len(chapters)>1 else [0]):
        title=f'{label} {chapters[i]}' if i else label
        body=chapters[i+1] if i else s
        lines=[]
        notes=[]
        for line in body.splitlines():
            if not line.strip(): continue
            tag,_,v=line.partition(" ")
            if tag in (r"\id",r"\ide",r"\h",r"\toc1",r"\toc2",r"\toc3",r"\mt1",r"\mt2",r"\mt3",r"\cl"): continue
            if tag==r"\v": verses+=1
            def note(m):
                notes.append(clean(m[2]))
                return f" [{len(notes)}]"
            v=re.sub(r'\\([fx]) \+ (.*?)\\\1\*',note,v)
            text=clean(v if tag.startswith("\\") else line)
            if text: lines.append(text)
        if notes: lines+=["","Notes"]+[f'[{k+1}] {v}' for k,v in enumerate(notes)]
        body="\n".join(lines)
        assert "strong=" not in body and "\\" not in body
        bible.append([title,body])
assert len(bible)==1191 and verses==31103 and bible[-2][0]=="Revelation 22"
save("web",bible)
