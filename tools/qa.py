from pathlib import Path
import json,shutil,subprocess
root=Path(__file__).resolve().parents[1]
def build(name='Pruebas.rbxl'):
 target=root/'.bin/qa'
 shutil.copytree(root/'src',target,dirs_exist_ok=True)
 s=target/'server/ServerMain.server.luau'
 c=target/'client/ClientMain.client.luau'
 s.write_text(s.read_text(encoding="utf8").replace("local tickAt = 0",(root/'tests/StudioServer.luau').read_text(encoding="utf8")+'\nlocal tickAt = 0'),encoding="utf8")
 with c.open('a',encoding='utf8') as f:f.write('\n'+(root/'tests/StudioClient.luau').read_text(encoding='utf8'))
 p=json.loads((root/'default.project.json').read_text(encoding='utf-8-sig').replace('"src/','"qa/').replace('"world/','"../world/'))
 p['tree'].pop('ServerStorage',None)
 path=root/'.bin/qa.project.json'
 path.write_text(json.dumps(p),encoding='utf8')
 subprocess.run([root/'.bin/rojo.exe','build',path,'-o',root/'.bin'/name],check=True)
if __name__=='__main__':build()
