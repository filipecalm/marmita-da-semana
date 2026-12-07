import test from 'node:test';
import assert from 'node:assert/strict';
import {generateKeyPairSync,verify} from 'node:crypto';
import {parseArgs,pushPlan,pushMain,buildLocal,submitPlay} from './android-release.mjs';

test('flags choose independent routes and reject ambiguous actions',()=>{
 assert.equal(parseArgs(['--build-local'])['build-local'],true);
 assert.equal(parseArgs(['--submit-expo'])['submit-expo'],true);
 assert.equal(parseArgs(['--submit-play','--package','com.example.app'])['submit-play'],true);
 assert.throws(()=>parseArgs(['--push','--build-local']));
 assert.throws(()=>parseArgs(['--skip-actions','--build-local']));
 assert.throws(()=>parseArgs(['--push','--skip-deploy','--skip-actions']));
 assert.throws(()=>parseArgs(['--submit-play']));
 assert.throws(()=>parseArgs(['--build-local','--build-number','2100000001']));
 assert.throws(()=>parseArgs(['--submit-expo','--expo-profile','bad profile']));
});
test('skip actions uses native GitHub marker; skip deploy is separate',()=>{
 assert.equal(pushPlan(parseArgs(['--push','--skip-actions'])).marker,'[skip ci]');
 assert.equal(pushPlan(parseArgs(['--push','--skip-deploy'])).marker,'[skip deploy]');
 assert.deepEqual(pushPlan(parseArgs(['--push'])).push,['push','origin','HEAD:refs/heads/main']);
});
function fakeGit({branch='main',staged=false,message='feat: done'}={}) {
 const calls=[];
 const runner=(exe,args)=>{
  calls.push([exe,...args]);
  if(args[0]==='branch') return branch;
  if(args[0]==='log') return message;
  if(args[0]==='diff'&&staged) throw Error('staged');
  return '';
 };
 return {runner,calls};
}
test('push makes empty marker commit, never amends or stages files',async()=>{
 const git=fakeGit();
 await pushMain(parseArgs(['--push','--skip-deploy']),git.runner);
 assert(git.calls.some(c=>c.includes('--allow-empty')));
 assert(!git.calls.some(c=>c.includes('--amend')||c.includes('add')));
 assert.equal(git.calls.at(-1)[1],'push');
});
test('staged changes and wrong branch stop before commit or push',async()=>{
 for(const config of [{staged:true},{branch:'develop'}]) {
  const git=fakeGit(config);
  await assert.rejects(pushMain(parseArgs(['--push','--skip-actions']),git.runner));
  assert(!git.calls.some(c=>c[1]==='commit'||c[1]==='push'));
 }
});
test('retry reuses marker and dry run has no side effects',async()=>{
 const git=fakeGit({message:'ci: control [skip ci]'});
 await pushMain(parseArgs(['--push','--skip-actions']),git.runner);
 assert(!git.calls.some(c=>c[1]==='commit'));
 const noCalls=()=>{throw Error('unexpected execution');};
 assert.equal((await pushMain(parseArgs(['--push','--skip-actions','--dry-run']),noCalls)).pushed,undefined);
 assert.equal((await buildLocal(parseArgs(['--build-local','--dry-run']))).destination,'files only');
});
const {privateKey,publicKey}=generateKeyPairSync('rsa',{modulusLength:2048});
const credential={type:'service_account',client_email:'test@example.iam.gserviceaccount.com',private_key:privateKey.export({type:'pkcs8',format:'pem'})};
function publisher({pending=false}={}) {
 const calls=[];
 const request=async(url,opts={})=>{
  calls.push({url,opts});
  let data={};
  if(url.includes('oauth2.googleapis.com')) {
   const jwt=opts.body.get('assertion').split('.');
   assert(verify('RSA-SHA256',Buffer.from(jwt[0]+'.'+jwt[1]),publicKey,Buffer.from(jwt[2],'base64url')));
   assert.equal(JSON.parse(Buffer.from(jwt[1],'base64url')).aud,'https://oauth2.googleapis.com/token');
   data={access_token:'fake-token'};
  } else if(url.endsWith('/edits')) data={id:'test-edit'};
  else if(url.includes('/bundles?')) data={versionCode:1002};
  else if(opts.method==='GET'||!opts.method) data={releases:[{versionCodes:['1001'],status:pending?'draft':'completed'}]};
  return {ok:true,status:200,json:async()=>data};
 };
 return {calls,request,readFile:async(file)=>file==='fake-key'?JSON.stringify(credential):Buffer.from('test aab'),now:()=>1700000000};
}
test('direct Play route preserves active version for draft, validates and commits without review',async()=>{
 const api=publisher();
 const result=await submitPlay({...parseArgs(['--submit-play','--package','com.example.app']),'service-account':'fake-key'},'fake-aab',api);
 assert.equal(result.status,'draft');
 const update=api.calls.find(c=>c.opts.method==='PUT');
 assert.equal(JSON.parse(update.opts.body).releases.length,2);
 assert(api.calls.some(c=>c.url.endsWith(':validate')));
 assert(api.calls.at(-1).url.endsWith(':commit?changesNotSentForReview=true'));
 assert(api.calls.every(c=>new URL(c.url).hostname.endsWith('googleapis.com')));
});
test('existing pending release stops before changing track or committing',async()=>{
 const api=publisher({pending:true});
 await assert.rejects(submitPlay({package:'com.example.app',track:'internal',status:'draft','service-account':'fake-key'},'fake-aab',api));
 assert(!api.calls.some(c=>c.opts.method==='PUT'||c.url.includes(':commit')||c.url.includes('/bundles?')));
});
