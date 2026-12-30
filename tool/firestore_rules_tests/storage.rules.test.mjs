import { randomBytes } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { before, beforeEach, after, test } from 'node:test';
import { initializeTestEnvironment, assertSucceeds, assertFails } from '@firebase/rules-unit-testing';
import { ref, uploadBytes, getMetadata, getBytes, deleteObject, listAll } from 'firebase/storage';

const projectId = 'demo-campuslost';
const bucket = 'gs://demo-campuslost.appspot.com';
let path;
const jpeg = new Uint8Array([255, 216, 255, 224]);
const metadata = { contentType: 'image/jpeg' };
let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId,
    storage: {
      host: '127.0.0.1',
      port: 9199,
      rules: readFileSync(new URL('../../storage.rules', import.meta.url), 'utf8'),
    },
  });
});
beforeEach(async () => {
  await env.clearStorage();
  path = `item-photos/owner/${randomBytes(16).toString('hex')}`;
});
after(async () => env?.cleanup());

function object(uid, objectPath = path, claims = { email_verified: true }) {
  const context = uid
    ? env.authenticatedContext(uid, { email: `${uid}@aau.edu.et`, ...claims })
    : env.unauthenticatedContext();
  return ref(context.storage(bucket), objectPath);
}

test('owner can upload and another signed-in user can read', async () => {
  await assertSucceeds(uploadBytes(object('owner'), jpeg, metadata));
  await assertSucceeds(getMetadata(object('seeker')));
  await assertSucceeds(getBytes(object('seeker'), 1024));
  await assertFails(getBytes(object(null), 1024));
  await assertFails(getMetadata(object(null)));
});

test('anonymous and wrong owner cannot upload', async () => {
  await assertFails(uploadBytes(object(null), jpeg, metadata));
  await assertFails(uploadBytes(object('other'), jpeg, metadata));
});

test('invalid path, content type and size are denied', async () => {
  await assertFails(uploadBytes(object('owner', 'private/proof.jpg'), jpeg, metadata));
  await assertFails(uploadBytes(object('owner'), jpeg, { contentType: 'text/plain' }));
  await assertFails(uploadBytes(object('owner'), new Uint8Array(0), metadata));
  await assertFails(uploadBytes(object('owner'), new Uint8Array(5 * 1024 * 1024 + 1), metadata));
});

test('objects cannot be overwritten or listed; only owner can delete', async () => {
  await assertSucceeds(uploadBytes(object('owner'), jpeg, metadata));
  await assertFails(uploadBytes(object('owner'), jpeg, metadata));
  await assertFails(listAll(object('owner', 'item-photos/owner')));
  await assertFails(deleteObject(object('other')));
  await assertSucceeds(deleteObject(object('owner')));
});

test('an unverified university account cannot upload, read or delete', async () => {
  await assertSucceeds(uploadBytes(object('owner'), jpeg, metadata));

  for (const claims of [{}, { email_verified: false }, { email_verified: 'true' }]) {
    const newPath = `item-photos/owner/${randomBytes(16).toString('hex')}`;
    await assertFails(uploadBytes(object('owner', newPath, claims), jpeg, metadata));
    await assertFails(getBytes(object('seeker', path, claims), 1024));
    await assertFails(deleteObject(object('owner', path, claims)));
  }
});

test('a non-university account cannot upload, read or delete even if verified', async () => {
  await assertSucceeds(uploadBytes(object('owner'), jpeg, metadata));
  const outsiderCtx = env.authenticatedContext('owner', {
    email: 'owner@example.com',
    email_verified: true,
  });
  const newPath = `item-photos/owner/${randomBytes(16).toString('hex')}`;
  await assertFails(
    uploadBytes(ref(outsiderCtx.storage(bucket), newPath), jpeg, metadata),
  );
  const outsider = ref(outsiderCtx.storage(bucket), path);
  await assertFails(getBytes(outsider, 1024));
  await assertFails(deleteObject(outsider));
});
