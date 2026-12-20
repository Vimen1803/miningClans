from pathlib import Path
import json,shutil,subprocess
root=Path(__file__).resolve().parents[1]
target=root/'.bin/multi'
shutil.copytree(root/'src',target,dirs_exist_ok=True)
s=target/'server/ServerMain.server.luau'
s.write_text(s.read_text(encoding="utf8").replace("local tickAt = 0",(root/'tests/Multiplayer.luau').read_text(encoding="utf8")+'\nlocal tickAt = 0'),encoding="utf8")
p=json.loads((root/'default.project.json').read_text(encoding='utf-8-sig').replace('"src/','"multi/').replace('"world/','"../world/'))
p['tree'].pop('ServerStorage',None)
path=root/'.bin/multi.project.json'
path.write_text(json.dumps(p),encoding='utf8')
subprocess.run([root/'.bin/rojo.exe','build',path,'-o',root/'.bin/Multijugador.rbxl'],check=True)
