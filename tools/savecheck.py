from pathlib import Path
import json,shutil,subprocess,uuid
root=Path(__file__).resolve().parents[1]
target=root/'.bin/savecheck'
shutil.copytree(root/'src',target,dirs_exist_ok=True)
s=target/'server/ServerMain.server.luau'
c=target/'client/ClientMain.client.luau'
server=(root/'tests/SaveServer.luau').read_text(encoding="utf8").replace("CHECK_ID",json.dumps(str(uuid.uuid4())))
s.write_text(s.read_text(encoding="utf8").replace("local tickAt = 0",server+'\nlocal tickAt = 0'),encoding="utf8")
with c.open('a',encoding='utf8') as f:f.write('\n'+(root/'tests/SaveClient.luau').read_text(encoding='utf8'))
p=json.loads((root/'default.project.json').read_text(encoding='utf-8-sig').replace('"src/','"savecheck/').replace('"world/','"../world/'))
p['tree']['ServerStorage']['MiningClansLocalV1']['$properties']['Value']='Check'
path=root/'.bin/savecheck.project.json'
path.write_text(json.dumps(p),encoding='utf8')
subprocess.run([root/'.bin/rojo.exe','build',path,'-o',root/'.bin/Guardar.rbxl'],check=True)
