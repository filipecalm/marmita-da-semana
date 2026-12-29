#!/usr/bin/env node
import fs from 'node:fs/promises';
import path from 'node:path';
import {spawnSync} from 'node:child_process';
import {createSign} from 'node:crypto';
import {fileURLToPath} from 'node:url';

export function parseArgs(args) {
  const result={project:'.',track:'internal',status:'draft'};
  const bools=new Set(['push','skip-deploy','skip-actions','build-local','submit-play','submit-expo','dry-run','help']);
  const values=new Set(['project','package','track','status','service-account','build-number','distro','expo-profile']);
  for(let i=0;i<args.length;i++) {
    const key=args[i].replace(/^--/,'');
    if(!args[i].startsWith('--')) throw Error('Argumento inválido: '+args[i]);
    if(bools.has(key)) result[key]=true;
    else if(values.has(key)&&args[i+1]&&!args[i+1].startsWith('--')) result[key]=args[++i];
    else throw Error('Opção inválida ou sem valor: '+args[i]);
  }
  if(result.help) return result;
  if(result['expo-profile']&&!/^[a-zA-Z0-9_-]+$/.test(result['expo-profile'])) throw Error('Perfil Expo inválido.');
  const modes=['push','build-local','submit-play','submit-expo'].filter(k=>result[k]);
  if(modes.length!==1) throw Error('Escolha exatamente um modo: --push, --build-local, --submit-play ou --submit-expo.');
  if((result['skip-deploy']||result['skip-actions'])&&!result.push) throw Error('Flags de push exigem --push.');
  if(result['skip-deploy']&&result['skip-actions']) throw Error('Use apenas uma opção para pular a automação.');
  if(!['draft','completed'].includes(result.status)) throw Error('--status deve ser draft ou completed.');
  if(!/^[a-zA-Z0-9._:-]+$/.test(result.track)) throw Error('Track inválida.');
  if(result['build-number']&&(!/^[1-9][0-9]*$/.test(result['build-number'])||Number(result['build-number'])>2100000000)) throw Error('Build number inválido.');
  if(result['submit-play']&&!/^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)+$/.test(result.package||'')) throw Error('--submit-play exige --package com.exemplo.app.');
  return result;
}

export function pushPlan(options) {
  const marker=options['skip-actions']?'[skip ci]':options['skip-deploy']?'[skip deploy]':null;
  return {marker,branch:'main',remote:'origin',
    commit:marker?['commit','--allow-empty','-m','ci: control Android automation '+marker]:null,
    push:['push','origin','HEAD:refs/heads/main']};
}

function run(exe,args,cwd,{capture=false}={}) {
  const r=spawnSync(exe,args,{cwd,encoding:'utf8',stdio:capture?'pipe':'inherit',shell:false});
  if(r.error) throw Error('Falha ao iniciar '+exe+': '+r.error.message);
  if(r.status!==0) throw Error(exe+' falhou (código '+r.status+').');
  return (r.stdout||'').trim();
}

export async function pushMain(options,runner=run) {
  const project=path.resolve(options.project);
  const plan=pushPlan(options);
  if(options['dry-run']) return {mode:'push',project,...plan};
  if(runner('git',['branch','--show-current'],project,{capture:true})!=='main') throw Error('Execute o push na branch main. O comando não faz checkout ou merge.');
  if(plan.commit) {
    // Never accidentally include staged work in the empty marker commit.
    runner('git',['diff','--cached','--quiet'],project);
    const message=runner('git',['log','-1','--format=%B'],project,{capture:true});
    if(!message.includes(plan.marker)) runner('git',plan.commit,project);
  }
  runner('git',plan.push,project);
  return {mode:'push',marker:plan.marker,pushed:true};
}

function wslArgs(options) {return options.distro?['-d',options.distro]:[];}
export async function buildLocal(options) {
  const project=path.resolve(options.project);
  const script=path.join(path.dirname(fileURLToPath(import.meta.url)),'build-android-local.sh');
  const plan={mode:'local',project,builder:script,buildNumber:options['build-number']||'project',
    apk:path.join(project,'dist/android-local/app-release.apk'),
    aab:path.join(project,'dist/android-local/app-release.aab'),
    destination:options['submit-play']?'Google Play':options['submit-expo']?'Expo Submit':'files only'};
  if(options['dry-run']) return plan;
  const linux=process.platform==='win32';
  const prefix=wslArgs(options);
  const projectUnix=linux?run('wsl.exe',[...prefix,'--exec','wslpath','-a',project],project,{capture:true}):project;
  const scriptUnix=linux?run('wsl.exe',[...prefix,'--exec','wslpath','-a',script],project,{capture:true}):script;
  const args=[scriptUnix,projectUnix,options['build-number']||''];
  if(linux) run('wsl.exe',[...prefix,'--exec','bash','--login',...args],project);
  else run('bash',['--login',...args],project);
  for(const file of [plan.apk,plan.aab]) if((await fs.stat(file)).size===0) throw Error('Artefato vazio: '+file);
  return plan;
}

async function responseJson(response,label) {
  const data=await response.json();
  if(!response.ok) throw Error(label+' falhou: HTTP '+response.status+' '+(data.error?.message||data.error_description||'consulte permissões/configuração'));
  return data;
}
export function playCredentials(options, env=process.env) {
  const explicit=options['service-account'] || env.GOOGLE_APPLICATION_CREDENTIALS;
  if(explicit) return explicit;
  if(options.package==='com.filipecalm.marmitadasemana' && env.LOCALAPPDATA) {
    return path.join(env.LOCALAPPDATA,'AlmeidaTech','Play','publisher.json');
  }
}

export async function submitPlay(options,aab,{request=fetch,readFile=fs.readFile,now=()=>Math.floor(Date.now()/1000)}={}) {
  const credentials=playCredentials(options);
  if(!credentials) throw Error('Informe --service-account ou GOOGLE_APPLICATION_CREDENTIALS.');
  const key=JSON.parse(await readFile(credentials,'utf8'));
  if(key.type!=='service_account'||!key.client_email||!key.private_key) throw Error('Credencial de conta de serviço inválida.');
  const encode=v=>Buffer.from(JSON.stringify(v)).toString('base64url');
  const tokenUrl='https://oauth2.googleapis.com/token';
  const unsigned=encode({alg:'RS256',typ:'JWT'})+'.'+encode({iss:key.client_email,scope:'https://www.googleapis.com/auth/androidpublisher',aud:tokenUrl,iat:now(),exp:now()+3600});
  const assertion=unsigned+'.'+createSign('RSA-SHA256').update(unsigned).sign(key.private_key,'base64url');
  const oauth=await responseJson(await request(tokenUrl,{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:new URLSearchParams({grant_type:'urn:ietf:params:oauth:grant-type:jwt-bearer',assertion}),signal:AbortSignal.timeout(60000)}),'OAuth');
  if(!oauth.access_token) throw Error('Google não retornou access_token.');
  const headers={Authorization:'Bearer '+oauth.access_token,'Content-Type':'application/json'};
  const base='https://androidpublisher.googleapis.com/androidpublisher/v3/applications/'+encodeURIComponent(options.package)+'/edits';
  const edit=await responseJson(await request(base,{method:'POST',headers,body:'{}',signal:AbortSignal.timeout(60000)}),'Criar edição');
  if(!edit.id) throw Error('Google não retornou ID de edição.');
  const editUrl=base+'/'+encodeURIComponent(edit.id);
  // Do not replace an active rollout or an existing draft on the selected track.
  const trackUrl=editUrl+'/tracks/'+encodeURIComponent(options.track);
  const current=await responseJson(await request(trackUrl,{headers,signal:AbortSignal.timeout(60000)}),'Consultar faixa');
  if((current.releases||[]).some(r=>r.status==='inProgress'||r.status==='halted'||r.status==='draft')) throw Error('A faixa contém rollout ou rascunho pendente; resolva no Console antes de enviar outra versão.');
  const upload='https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications/'+encodeURIComponent(options.package)+'/edits/'+encodeURIComponent(edit.id)+'/bundles?uploadType=media';
  const bundle=await responseJson(await request(upload,{method:'POST',headers:{Authorization:headers.Authorization,'Content-Type':'application/octet-stream'},body:await readFile(aab),signal:AbortSignal.timeout(600000)}),'Upload AAB');
  if(!Number.isInteger(bundle.versionCode)||bundle.versionCode<=0) throw Error('Google não retornou um versionCode válido.');
  const release={versionCodes:[String(bundle.versionCode)],status:options.status,name:String(bundle.versionCode)};
  const releases=options.status==='draft'?[...(current.releases||[]),release]:[release];
  await responseJson(await request(trackUrl,{method:'PUT',headers,body:JSON.stringify({track:options.track,releases}),signal:AbortSignal.timeout(60000)}),'Atualizar faixa');
  await responseJson(await request(editUrl+':validate',{method:'POST',headers,signal:AbortSignal.timeout(60000)}),'Validar edição');
  const query=options.status==='draft'?'?changesNotSentForReview=true':'';
  await responseJson(await request(editUrl+':commit'+query,{method:'POST',headers,signal:AbortSignal.timeout(60000)}),'Confirmar edição');
  return {submitted:true,versionCode:bundle.versionCode,track:options.track,status:options.status,published:false};
}

export async function main(args) {
  const options=parseArgs(args);
  if(options.help) {
    console.log('node scripts/android-release.mjs --push [--skip-deploy|--skip-actions]\n  --build-local | --submit-play --package ID --service-account FILE | --submit-expo\n  [--project DIR] [--build-number N] [--track internal] [--status draft|completed] [--distro Ubuntu] [--expo-profile production] [--dry-run]\nPush: main atual, origin; flags criam commit vazio marcador, sem amend. Build: APK+AAB locais. Envios não acionam Actions. Expo é usado só com --submit-expo.');
    return;
  }
  if(options.push) {console.log(JSON.stringify(await pushMain(options),null,2)); return;}
  if(!options['dry-run'] && options['submit-play']) {
    const credentials=playCredentials(options);
    if(!credentials) throw Error('Falta credencial da Google Play. Build não iniciado.');
    await fs.access(credentials);
  }
  const artifacts=await buildLocal(options);
  if(options['dry-run']||options['build-local']) {console.log(JSON.stringify(artifacts,null,2)); return;}
  if(options['submit-play']) console.log(JSON.stringify(await submitPlay(options,artifacts.aab),null,2));
  else {
    // This opt-in route sends the local AAB to EAS Submit, never to EAS Build.
    const root=path.resolve(options.project);
    const args=['--login','-c','exec eas submit --platform android --path "$1" --profile "$2" --non-interactive','android-submit'];
    const profile=options['expo-profile']||'production';
    if(!/^[a-zA-Z0-9_-]+$/.test(profile)) throw Error('Perfil Expo inválido.');
    if(process.platform==='win32') {
      const prefix=wslArgs(options);
      const aabUnix=run('wsl.exe',[...prefix,'--exec','wslpath','-a',artifacts.aab],root,{capture:true});
      run('wsl.exe',[...prefix,'--exec','bash',...args,aabUnix,profile],root);
    } else run('bash',[...args,artifacts.aab,profile],root);
    console.log('AAB enviado via Expo Submit. Confira o job; isso não comprova publicação na loja.');
  }
}
if(process.argv[1]&&path.resolve(process.argv[1])===fileURLToPath(import.meta.url)) main(process.argv.slice(2)).catch(error=>{console.error(error.message);process.exitCode=1;});
