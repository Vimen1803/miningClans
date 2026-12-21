"""Build the separate UI test place with local action spies instead of purchases."""
from pathlib import Path
import json,shutil,subprocess
root=Path(__file__).resolve().parents[1]
target=root/'.bin/ui'
shutil.copytree(root/'src',target,dirs_exist_ok=True)
def patch(file,a,b):
 p=target/'client'/file
 s=p.read_text(encoding="utf-8-sig")
 assert a in s,a
 p.write_text(s.replace(a,b),encoding="utf8")
patch('Kit.luau','b.Activated:Connect(function()', 'U.buttons=U.buttons or setmetatable({},{__mode="k"}) U.buttons[b]=fn b.Activated:Connect(function()')
patch('Interface.luau','function U.open(page)','function U.open(page) if U.testClick then assert(not page or U.pages[page],page) U.visited=true return end')
patch('Interface.luau','Connect(function() resize() end)','Connect(function() if not U.fixture then resize() end end)')
patch('Interface.luau','local function resize()','local function resize(sample)')
patch('Interface.luau','local a = gui.AbsoluteSize','local a = sample or gui.AbsoluteSize')
patch('Interface.luau','Connect(resize)','Connect(resize) U.testSize=resize')
patch('ClientMain.client.luau','if kind == "full" or kind == "delta" then','if U.fixture then return end if kind == "full" or kind == "delta" then')
c=target/'client/ClientMain.client.luau'
with c.open('a',encoding='utf8') as f:f.write('\n'+(root/'tests/InterfaceStudio.luau').read_text(encoding='utf-8-sig'))
p=json.loads((root/'default.project.json').read_text(encoding='utf-8-sig').replace('"src/','"ui/').replace('"world/','"../world/'))
p['tree'].pop('ServerStorage',None)
path=root/'.bin/ui.project.json'
path.write_text(json.dumps(p),encoding='utf8')
subprocess.run([root/'.bin/rojo.exe','build',path,'-o',root/'.bin/Interfaz.rbxl'],check=True)
