import {spawnSync} from 'node:child_process';
import {mkdirSync,writeFileSync,readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';
import {resolve} from 'node:path';
const args=process.argv.slice(2);
const opt=(key,fallback)=>args.includes(key)?args[args.indexOf(key)+1]:fallback;
const adb=opt('--adb','adb'), serial=opt('--serial','emulator-5554');
const apk=opt('--apk'), pkg=opt('--package'), out=resolve(opt('--out','build/release-smoke'));
const seconds=Number(opt('--seconds','30')), cycles=Number(opt('--cycles','3'));
if(!apk || !/^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$/.test(pkg??'') || !Number.isInteger(seconds)||seconds<5||!Number.isInteger(cycles)||cycles<1) throw Error('Use --apk FILE --package ID [--adb FILE --serial ID --seconds 30 --cycles 3 --out DIR]');
function run(cmd,allowFailure=false){
 const r=spawnSync(adb,['-s',serial,...cmd],{encoding:'utf8',timeout:120000,maxBuffer:16*1024*1024});
 if(r.error||(!allowFailure&&r.status!==0)) throw Error(`adb ${cmd.join(' ')}: ${r.error??r.stderr??r.stdout}`);
 return (r.stdout??'').trim();
}
if(run(['shell','getprop','ro.kernel.qemu'])!=='1') throw Error('Use a disposable emulator.');
if(run(['shell','getprop','sys.boot_completed'])!=='1') throw Error('Wait for Android boot.');
mkdirSync(out,{recursive:true});
const apkSha256=createHash('sha256').update(readFileSync(resolve(apk))).digest('hex');
const install=run(['install','-r',resolve(apk)]);
if(!install.includes('Success')) throw Error(install);
const metadata=run(['shell','dumpsys','package',pkg]);
writeFileSync(resolve(out,'package.txt'),metadata);
if(/flags=\[.*DEBUGGABLE/.test(metadata)) throw Error('Expected a non-debuggable release APK.');
const results=[];
let failed=false;
for(let cycle=1;cycle<=cycles;cycle++){
 run(['shell','am','force-stop',pkg]); run(['logcat','-b','crash','-c']);
 const launch=run(['shell','am','start','-W','-n',`${pkg}/.MainActivity`]);
 const deadline=Date.now()+seconds*1000, pids=new Set(); let alive=true;
 while(Date.now()<deadline){
  const pid=run(['shell','pidof',pkg],true);
  if(!pid){alive=false;break;} pids.add(pid);
  await new Promise(r=>setTimeout(r,1000));
 }
 const crash=run(['logcat','-d','-b','crash']);
 writeFileSync(resolve(out,`cycle-${cycle}-crash.log`),crash);

 const passed=alive&&pids.size===1&&!crash.includes(pkg)&&launch.includes('Status: ok');
 results.push({cycle,seconds,passed,alive,pids:[...pids],launch});
 console.log(`${pkg}: cold start ${cycle}/${cycles}: ${passed?'PASS':'FAIL'}`);
 if(!passed){failed=true;break;}
}
writeFileSync(resolve(out,'result.json'),JSON.stringify({pkg,apk:resolve(apk),apkSha256,serial,
 android:run(['shell','getprop','ro.build.version.release']),api:run(['shell','getprop','ro.build.version.sdk']),
 pageSize:run(['shell','getconf','PAGE_SIZE']),results,passed:!failed},null,2));
process.exitCode=failed?1:0;