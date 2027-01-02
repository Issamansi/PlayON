// Run against the local demo project only. No admin credentials.
import assert from 'node:assert/strict';
import {randomUUID} from 'node:crypto';
const auth='http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:';
const root='projects/demo-playon/databases/(default)/documents';
const base='http://127.0.0.1:8088/v1/'+root;
async function request(url,body,token,method='POST',status=200){
 const r=await fetch(url,{method,headers:{'content-type':'application/json',...(token?{Authorization:'Bearer '+token}:{})},body:body&&JSON.stringify(body)});
 const data=await r.json();
 assert.equal(r.status,status,JSON.stringify(data.error??{status:r.status}));
 return data;
}
async function account(){
 const email=randomUUID()+'@example.com',password=randomUUID();
 const credentials={email,password,returnSecureToken:true};
 const created=await request(auth+'signUp?key=local',credentials);
 const user=await request(auth+'signInWithPassword?key=local',credentials);
 assert.equal(created.localId,user.localId);
 await request(auth+'signInWithPassword?key=local',{...credentials,password:'incorrect'},null,'POST',400);
 return user;
}
const a=await account(),b=await account();
const collection='/users/'+a.localId+'/sessions',path=collection+'/run';
function write(minutes,token,status=200){
 const fields={title:{stringValue:'Evening run'},sport:{integerValue:'7'},date:{timestampValue:'2027-01-02T00:00:00Z'},minutes:{integerValue:String(minutes)},notes:{stringValue:''},done:{booleanValue:false}};
 return request(base+':commit',{writes:[{update:{name:root+path,fields},updateTransforms:[{fieldPath:'updatedAt',setToServerValue:'REQUEST_TIME'}]}]},token,'POST',status);
}
await write(35,a.idToken);
await write(45,a.idToken);
assert.equal((await request(base+path,null,a.idToken,'GET')).fields.minutes.integerValue,'45');
assert.equal((await request(base+collection,null,a.idToken,'GET')).documents.length,1);
await write(0,a.idToken,403);
await write(615,a.idToken,403);
await write(60,b.idToken,403);
for(const token of [undefined,b.idToken]){
 await request(base+path,null,token,'GET',403);
 await request(base+collection,null,token,'GET',403);
 await request(base+path,null,token,'DELETE',403);
}
await request(base+path,null,a.idToken,'DELETE');
await request(base+path,null,a.idToken,'GET',404);
for(const user of [a,b])await request(auth+'delete?key=local',{idToken:user.idToken});
console.log('PASS Auth registration/login/wrong password; Firestore create/read/list/update/delete; duration validation; cross-user and guest access denied.');
