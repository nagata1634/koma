import json, os, sys, tempfile, time, urllib.parse, io, contextlib
os.environ["XDG_CACHE_HOME"] = tempfile.mkdtemp(); sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "contents/bin")); import rss
R2 = '<rss><channel><title>T</title><item><title>甲 &amp;amp; &lt;b&gt;乙&lt;/b&gt; - 見本社</title><link>https://e.invalid/1</link><pubDate>Tue, 01 Dec 2026 10:00:00 GMT</pubDate><source url="x">見本社</source><description>本文</description></item><item><title>悪い</title><link>javascript:alert(1)</link></item><item><title>空</title></item></channel></rss>'.encode()
R1 = '<rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#" xmlns="http://purl.org/rss/1.0/" xmlns:dc="http://purl.org/dc/elements/1.1/"><item><title>丙</title><link>https://e.invalid/2</link><dc:date>2026-12-01T20:00:00+09:00</dc:date></item></rdf:RDF>'.encode()
AT = '<feed xmlns="http://www.w3.org/2005/Atom"><entry><title type="html">丁</title><link rel="self" href="https://e.invalid/self"/><link href="https://e.invalid/3"/><updated>2026-12-01T01:00:00Z</updated></entry></feed>'.encode()
assert rss.parse(R2) == [{"title": "甲 & 乙", "link": "https://e.invalid/1", "at": "2026-12-01T10:00:00+00:00", "source": "見本社"}]
assert rss.parse(R1)[0]["at"] == "2026-12-01T11:00:00+00:00" and rss.parse(AT)[0]["link"] == "https://e.invalid/3"
for bad in (b'<!DOCTYPE x [<!ENTITY a "b">]><rss/>', b"<html", b""):
    try: rss.parse(bad); assert False, bad
    except Exception as e: assert not isinstance(e, AssertionError)
for u in ("http://e.invalid/", "file:///etc/passwd"):
    try: rss.fetch(u); assert False
    except ValueError: pass
data = {"https://e.invalid/a": R2, "https://e.invalid/b": R1}; n = [0]
def fetch(u):
    n[0] += 1
    if data[u] is None: raise OSError()
    return data[u]
rss.fetch = fetch
def run(feeds):
    sys.argv = ["rss.py", urllib.parse.quote(json.dumps(feeds))]; o = io.StringIO()
    with contextlib.redirect_stdout(o): rss.main()
    return json.loads(o.getvalue())
F = [{"name": "A", "url": "https://e.invalid/a"}, {"name": "B", "url": "https://e.invalid/b"}, {"name": "悪", "url": "file:///x"}]
r = run(F); assert [x["name"] for x in r] == ["A", "B"] and n[0] == 2 and "本文" not in json.dumps(r, ensure_ascii=False)
run(F); assert n[0] == 2                                              # 30 分は読み直さない
p = rss.cache_path("https://e.invalid/a"); os.utime(p, (time.time() - 7200,) * 2); data["https://e.invalid/a"] = None
r = run(F); assert r[0]["stale"] == 120 and r[0]["items"] and not r[1].get("error")   # 片方が駄目でも、古い控えともう片方
os.utime(p, (time.time() - 200000,) * 2); r = run(F); assert r[0]["error"] == "OSError" and r[0]["items"] == []
print("見出しの試験 合格")
