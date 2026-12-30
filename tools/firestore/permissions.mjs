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
 const profile=writeBatch(a);
 profile.set(doc(a,'users/alice'),{uid:'alice',email:'sample@example.com',phone_key:'01234567890'});
 profile.set(doc(a,'directory/alice'),{uid:'alice',name:'Alice',profile_pic_url:null});
 profile.set(doc(a,'phoneLookup/01234567890/entries/alice'),{uid:'alice'});
 await yes(profile.commit());
 await yes(getDoc(doc(a,'users/alice')));
 await no(getDoc(doc(b,'users/alice')));
 await no(getDocs(collection(a,'users')));
 await no(getDoc(doc(anon,'directory/alice')));
 await yes(getDocs(collection(b,'directory')));
 await no(updateDoc(doc(a,'directory/alice'),{email:'sample@example.com'}));
 await no(updateDoc(doc(b,'directory/alice'),{name:'Bob'}));
 await yes(getDocs(query(collection(b,'phoneLookup/01234567890/entries'),limit(10))));
 await no(getDocs(collection(b,'phoneLookup')));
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
 await no(deleteDoc(doc(b,'posts/p')));
 await yes(setDoc(doc(a,'stories/s'),{id:'s',userId:'alice',createdAt:serverTimestamp()}));
 await no(deleteDoc(doc(b,'stories/s')));
 await no(getDocs(collection(anon,'products')));
 await yes(deleteDoc(doc(a,'stories/s')));
 console.log('Passed',count,'Firestore permission checks');
} finally {console.log('Finished',count);await env.cleanup()}
