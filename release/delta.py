"""Make a compact recipe with ranges from the old pack and literal new bytes."""
import hashlib, pathlib, re, struct, zipfile

def chunks(data):
    start = 0
    # Content-defined boundaries survive changes in resource offsets.
    anchors = re.compile(rb'[\x00-\x1f][\x40-\x4f][\x80-\x83]')
    while (match := anchors.search(data, start + 1024)):
        yield start, data[start:match.end()]
        start = match.end()
    yield start, data[start:]

def sha(data):
    return hashlib.sha256(data).hexdigest().upper()

old = zipfile.ZipFile('old.zip')
new = zipfile.ZipFile('AlienSurvival-Windows-x64.zip')
for name in set(old.namelist()) | set(new.namelist()):
    if name not in ('AlienSurvival.pck','README.txt'):
        assert old.read(name) == new.read(name), name
base = old.read('AlienSurvival.pck')
target = new.read('AlienSurvival.pck')
index = {block: offset for offset,block in chunks(base)}
with open('delta.bin','wb') as output:
    for pos,block in chunks(target):
        offset = index.get(block,-1)
        output.write(struct.pack('<ii',offset,len(block)))
        if offset < 0:
            output.write(block)
print('Pass 28',len(base),'Pass 30',len(target),'Delta',pathlib.Path('delta.bin').stat().st_size)
src = pathlib.Path('Update.cs').read_text()
for key,data in [('OLD',base),('NEW',target),('ENGINE',old.read('AlienSurvival.exe')),('README',old.read('README.txt'))]:
    src = src.replace('@'+key+'@',sha(data))
pathlib.Path('Build.cs').write_text(src)
