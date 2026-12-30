import { initializeTestEnvironment, assertSucceeds, assertFails } from '@firebase/rules-unit-testing';
import { doc, collection, query, where, setDoc, getDoc, deleteDoc, updateDoc, getDocs, limit,
         writeBatch, arrayUnion, arrayRemove, increment, serverTimestamp, setLogLevel } from 'firebase/firestore';
import { readFileSync } from 'node:fs';
setLogLevel('silent');
const env = await initializeTestEnvironment({
  projectId:'demo-echat',
  firestore:{host:'127.0.0.1', port:8778, rules:readFileSync('firestore.rules','utf8')}
});
let count = 0;
async function yes(task) {await assertSucceeds(task);count++}
async function no(task) {await assertFails(task);count++}
try {
 await env.clearFirestore();
 const [a,b,c]=['alice','bob','charlie'].map(u=>env.authenticatedContext(u).firestore());
 const anon=env.unauthenticatedContext().firestore();
 await env.withSecurityRulesDisabled(async admin=>{
   await setDoc(doc(admin.firestore(),'appConfig/google'),{webClientId:'123-demo.apps.googleusercontent.com'});
 });
 await yes(getDoc(doc(anon,'appConfig/google')));
 await no(getDocs(collection(a,'appConfig')));
 await no(updateDoc(doc(a,'appConfig/google'),{webClientId:'other'}));
 await no(deleteDoc(doc(b,'appConfig/google')));
 function register(db,uid,phone,previous) {
   const batch=writeBatch(db);
   const key='20'+phone;
   batch.set(doc(db,'users/'+uid),{uid,phone,phone_key:key,country_code:'+20',phone_version:2});
   batch.set(doc(db,'directory/'+uid),{uid,name:uid,profile_pic_url:null});
   batch.set(doc(db,'phoneOwners/'+key),{uid});
   if(previous)batch.delete(doc(db,'phoneOwners/20'+previous));
   return batch.commit();
 }
 await yes(register(a,'alice','1234567890'));
 await no(register(b,'bob','1234567890'));
 await no(setDoc(doc(b,'users/bob'),{uid:'bob',phone:'1234567890',country_code:'+20',phone_version:2,phone_key:'201234567890'}));
 await no(setDoc(doc(b,'users/bob'),{uid:'bob',phone_key:'01234567890'}));
 await no(setDoc(doc(a,'phoneOwners/201999999999'),{uid:'alice'}));
 await no(deleteDoc(doc(a,'phoneOwners/201234567890')));
 await no(deleteDoc(doc(b,'phoneOwners/201234567890')));
 await no(getDoc(doc(anon,'phoneOwners/201234567890')));
 await no(getDocs(collection(b,'phoneOwners')));
 await no(register(a,'alice','1234567891'));
 await yes(register(a,'alice','1234567891','1234567890'));
 await yes(register(b,'bob','1234567890'));
 await no(register(a,'alice','1234567890','1234567891'));
 await yes(updateDoc(doc(a,'users/alice'),{name:'Alicia'}));
 await no(updateDoc(doc(a,'users/alice'),{phone:'1234567890'}));
 await no(updateDoc(doc(a,'users/alice'),{phone_version:1}));
 const race=await Promise.allSettled(['dave','eve'].map(id=>register(env.authenticatedContext(id).firestore(),id,'1888888888')));
 if (race.filter(r=>r.status==='fulfilled').length!==1) throw Error('Expected exactly one owner');
 count++;
 await yes(getDoc(doc(a,'users/alice')));
 await no(getDoc(doc(b,'users/alice')));
 await no(getDocs(collection(a,'users')));
 await no(getDoc(doc(anon,'directory/alice')));
 await yes(getDocs(collection(b,'directory')));
 await no(updateDoc(doc(a,'directory/alice'),{email:'sample@example.com'}));
 await no(updateDoc(doc(b,'directory/alice'),{name:'Bob'}));
 await yes(getDocs(query(collection(b,'phoneLookup/01234567890/entries'),limit(10))));
 await no(getDocs(collection(b,'phoneLookup')));
 await env.withSecurityRulesDisabled(async admin=>{
   const legacy=admin.firestore();
   await setDoc(doc(legacy,'users/charlie'),{uid:'charlie',phone:'01012345678',phone_key:'01012345678'});
   await setDoc(doc(legacy,'phoneLookup/01012345678/entries/charlie'),{uid:'charlie'});
 });
 const upgrade=writeBatch(c);
 upgrade.set(doc(c,'users/charlie'),{uid:'charlie',phone:'1012345678',country_code:'+20',phone_key:'201012345678',phone_version:2});
 upgrade.set(doc(c,'phoneOwners/201012345678'),{uid:'charlie'});
 upgrade.delete(doc(c,'phoneLookup/01012345678/entries/charlie'));
 await yes(upgrade.commit());
 await no(setDoc(doc(c,'phoneLookup/01012345678/entries/charlie'),{uid:'charlie'}));
 await no(register(b,'bob','1012345678','1234567890'));
 const room='chats/alicebob';
 await yes(getDoc(doc(a,room)));
 await yes(setDoc(doc(a,room),{id:'alicebob',members:['alice','bob']}));
 await no(getDoc(doc(c,room)));
 await no(getDocs(collection(b,'chats')));
 await yes(getDocs(query(collection(b,'chats'),where('members','array-contains','bob'))));
 await no(updateDoc(doc(b,room),{members:['bob','charlie']}));
 const msg={id:'m',message:'Hello',from_id:'alice',to_id:'bob',read:''};
 const path=room+'/messages/m';
 await no(setDoc(doc(b,path),msg));
 await yes(setDoc(doc(a,path),msg));
 await no(getDoc(doc(c,path)));
 await no(updateDoc(doc(b,path),{message:'edited'}));
 await yes(updateDoc(doc(b,path),{read:'123'}));
 await yes(setDoc(doc(a,'groups/g'),{id:'g',admin_ids:['alice'],members:['alice','bob']}));
 await no(updateDoc(doc(b,'groups/g'),{admin_ids:['bob']}));
 await yes(setDoc(doc(a,'groups/g/messages/m'),{...msg,to_id:''}));
 await no(getDoc(doc(c,'groups/g/messages/m')));
 await yes(updateDoc(doc(b,'groups/g'),{'unread_counts.bob':0}));
 const voice = JSON.stringify({url:'https://res.cloudinary.com/sample/video/upload/v1/test.m4a',seconds:2,levels:[30,60]});
 for (const target of [room,'groups/g']) {
   const batch = writeBatch(a);
   const note = target + '/messages/voice';
   batch.set(doc(a,note),{...msg,id:'voice',type:'voice',message:voice,to_id:target===room?'bob':'',created_at:serverTimestamp()});
   batch.update(doc(a,target),{last_message:'Voice message',last_message_time:serverTimestamp(),
     ...(target===room?{}:{'unread_counts.bob':increment(1)})});
   await yes(batch.commit());
   await yes(getDoc(doc(b,note)));
   await no(getDoc(doc(c,note)));
 }
 await yes(setDoc(doc(a,'products/p'),{id:'p',user_id:'alice',fav_by:[],fav_count:0}));
 await no(updateDoc(doc(b,'products/p'),{price:'999'}));
 await no(updateDoc(doc(b,'products/p'),{fav_by:['charlie'],fav_count:1}));
 await yes(updateDoc(doc(b,'products/p'),{fav_by:arrayUnion('bob'),fav_count:increment(1)}));
 await yes(updateDoc(doc(b,'products/p'),{fav_by:arrayRemove('bob'),fav_count:increment(-1)}));
 await yes(updateDoc(doc(a,'products/p'),{price:'100'}));
 await yes(setDoc(doc(a,'posts/p'),{id:'p',user_id:'alice',liked_by:[],likes_count:0,comments_count:0}));
 await yes(updateDoc(doc(b,'posts/p'),{liked_by:arrayUnion('bob'),likes_count:increment(1)}));
 await no(updateDoc(doc(b,'posts/p'),{comments_count:1}));
 const comment=writeBatch(b);
 comment.set(doc(b,'posts/p/comments/test'),{id:'test',user_id:'bob',post_id:'p'});
 comment.update(doc(b,'posts/p'),{comments_count:increment(1),last_comment_id:'test'});
 await yes(comment.commit());
 const pathComment='posts/p/comments/test';
 await yes(updateDoc(doc(a,pathComment),{liked_by:['alice'],likes_count:1}));
 await no(updateDoc(doc(b,pathComment),{liked_by:[],likes_count:0}));
 await no(updateDoc(doc(a,pathComment),{liked_by:['alice','alice'],likes_count:2}));
 await no(updateDoc(doc(b,pathComment),{liked_by:['alice','bob'],likes_count:42}));
 await yes(updateDoc(doc(b,pathComment),{liked_by:['alice','bob'],likes_count:2}));
 await yes(updateDoc(doc(a,pathComment),{liked_by:['bob'],likes_count:1}));
 await no(updateDoc(doc(b,pathComment),{comment_text:'edited'}));
 await no(updateDoc(doc(anon,pathComment),{liked_by:[],likes_count:0}));
 function reply(id,parent,likes=[]){
   const batch=writeBatch(a);
   batch.set(doc(a,'posts/p/comments/'+id),{id,user_id:'alice',post_id:'p',parent_id:parent,liked_by:likes,likes_count:likes.length});
   batch.update(doc(a,'posts/p'),{comments_count:increment(1),last_comment_id:id});
   return batch.commit();
 }
 await no(reply('bad','missing'));
 await no(reply('fake','test',['bob']));
 await yes(reply('reply','test'));
 await yes(reply('second','reply'));
 await yes(updateDoc(doc(b,'posts/p/comments/reply'),{liked_by:['bob'],likes_count:1}));
 await no(updateDoc(doc(a,'posts/p/comments/reply'),{parent_id:'second'}));
 await no(deleteDoc(doc(b,'posts/p')));
 await yes(setDoc(doc(a,'stories/s'),{id:'s',userId:'alice',createdAt:serverTimestamp()}));
 await no(deleteDoc(doc(b,'stories/s')));
 await yes(updateDoc(doc(a,'stories/s'),{gradientColors:[4279389031,4280765872,4278613896]}));
 await no(updateDoc(doc(b,'stories/s'),{gradientColors:[]}));
 await no(updateDoc(doc(a,'stories/s'),{createdAt:serverTimestamp()}));
 await no(updateDoc(doc(a,'stories/s'),{userId:'bob'}));
 await no(getDocs(collection(anon,'products')));
 await yes(deleteDoc(doc(a,'stories/s')));
 console.log('Passed',count,'Firestore permission checks');
} finally {console.log('Finished',count);await env.cleanup()}
