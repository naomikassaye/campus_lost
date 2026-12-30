import { readFileSync } from 'node:fs';
import { before, beforeEach, after, test } from 'node:test';
import assert from 'node:assert/strict';

import {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} from '@firebase/rules-unit-testing';

import {
  collection,
  doc,
  getDocFromServer,
  getDocsFromServer,
  setDoc,
  updateDoc,
  deleteDoc,
  deleteField,
  query,
  where,
  writeBatch,
  Timestamp,
} from 'firebase/firestore';

// Use an isolated emulator-only project.
const PROJECT_ID = 'demo-campuslost';

const createdAt = Timestamp.fromMillis(1700000000000);

let env;

// --------------------------------------------------
// Test data factories
// --------------------------------------------------

function profile(uid, role = 'student', overrides = {}) {
  return {
    fullName: uid,
    email: `${uid}@aau.edu.et`,
    role,
    createdAt,
    ...overrides,
  };
}

function item(overrides = {}) {
  const reporterId = overrides.reporterId ?? 'alice';
  const type = overrides.type ?? 'found';

  return {
    type,
    title: 'Calculator',
    description: 'Found outside the library',
    category: 'calculators',
    location: 'Library',
    handoverPoint: 'Campus security office',
    imageUrl: type === 'found'
      ? `item-photos/${reporterId}/${'a'.repeat(32)}`
      : null,
    reporterId,
    createdAt,
    status: 'open',
    ...overrides,
  };
}

function claim(overrides = {}) {
  return {
    itemId: 'item-open',
    claimantId: 'alice',
    claimantName: 'alice',
    message: 'I can identify the calculator.',
    status: 'pending',
    createdAt,
    ...overrides,
  };
}

// --------------------------------------------------
// Authentication contexts
// --------------------------------------------------

function signedIn(uid, claims = uid === 'custodian' ? { custodian: true } : {}) {
  return env.authenticatedContext(uid, {
    email: `${uid}@aau.edu.et`,
    email_verified: true,
    ...claims,
  }).firestore();
}

// A new claim uses the only document ID that the rules accept.
function newClaim(db, data = claim()) {
  return setDoc(doc(db, 'claims', `${data.itemId}_${data.claimantId}`), data);
}

// The same three writes the app commits when a custodian approves.
function approval(db, claimId = 'claim-alice', itemId = 'item-held') {
  const batch = writeBatch(db);
  batch.update(doc(db, 'claims', claimId), { status: 'approved' });
  batch.update(doc(db, 'items', itemId), { status: 'claimed' });
  batch.set(doc(db, 'approvals', itemId), { claimId });
  return batch.commit();
}

function signedOut() {
  return env.unauthenticatedContext().firestore();
}

// --------------------------------------------------
// Emulator setup and cleanup
// --------------------------------------------------

before(async () => {
  const emulatorHost = process.env.FIRESTORE_EMULATOR_HOST;

  if (
    emulatorHost !== '127.0.0.1:8081' &&
    emulatorHost !== 'localhost:8081'
  ) {
    throw new Error(
      'Run these tests through the local Firestore emulator on port 8081.',
    );
  }

  env = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      host: '127.0.0.1',
      port: 8081,
      rules: readFileSync(
        new URL('../../firestore.rules', import.meta.url),
        'utf8',
      ),
    },
  });
});

// Restore a known database state before every test.
beforeEach(async () => {
  await env.clearFirestore();

  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();

    await Promise.all([
      setDoc(doc(db, 'users', 'alice'), profile('alice')),

      setDoc(doc(db, 'users', 'bob'), profile('bob')),

      setDoc(doc(db, 'users', 'finder'), profile('finder')),

      setDoc(
        doc(db, 'users', 'custodian'),
        profile('custodian', 'custodian'),
      ),

      setDoc(doc(db, 'items', 'item-open'), item({ reporterId: 'finder' })),

      setDoc(
        doc(db, 'items', 'item-held'),
        item({ status: 'held', reporterId: 'finder' }),
      ),

      setDoc(
        doc(db, 'items', 'item-lost'),
        item({ type: 'lost', handoverPoint: null, reporterId: 'finder' }),
      ),

      setDoc(
        doc(db, 'items', 'item-claimed'),
        item({ status: 'claimed', reporterId: 'finder' }),
      ),

      setDoc(
        doc(db, 'items', 'item-returned'),
        item({ status: 'returned', reporterId: 'finder' }),
      ),

      setDoc(
        doc(db, 'claims', 'claim-alice'),
        claim({ itemId: 'item-held' }),
      ),

      setDoc(
        doc(db, 'claims', 'claim-bob'),
        claim({
          itemId: 'item-held',
          claimantId: 'bob',
          claimantName: 'bob',
        }),
      ),

      setDoc(
        doc(db, 'claims', 'claim-approved'),
        claim({
          itemId: 'item-claimed',
          status: 'approved',
        }),
      ),

      setDoc(doc(db, 'private', 'example'), {
        secret: 'Synthetic test value',
      }),
    ]);
  });
});

after(async () => {
  if (env) {
    await env.cleanup();
  }
});

// --------------------------------------------------
// User profile security tests
// --------------------------------------------------

test('USER: authenticated student creates own profile', async () => {
  const db = signedIn('new-student');

  await assertSucceeds(
    setDoc(
      doc(db, 'users', 'new-student'),
      profile('new-student'),
    ),
  );
});

test('USER: custodian self-registration is denied', async () => {
  const db = signedIn('new-student');

  await assertFails(
    setDoc(
      doc(db, 'users', 'new-student'),
      profile('new-student', 'custodian'),
    ),
  );
});

test('USER: student reads own profile', async () => {
  const db = signedIn('alice');

  const snapshot = await assertSucceeds(
    getDocFromServer(doc(db, 'users', 'alice')),
  );

  assert.equal(snapshot.data().role, 'student');
});

test('USER: reading another profile is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    getDocFromServer(doc(db, 'users', 'bob')),
  );
});

test('USER: changing own role is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    updateDoc(doc(db, 'users', 'alice'), {
      role: 'custodian',
    }),
  );
});

test('USER: mismatched registration email is denied', async () => {
  const db = signedIn('new-student');

  await assertFails(
    setDoc(
      doc(db, 'users', 'new-student'),
      profile('new-student', 'student', {
        email: 'someone-else@aau.edu.et',
      }),
    ),
  );
});

test('USER: creating another users profile is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    setDoc(
      doc(db, 'users', 'another-user'),
      profile('another-user'),
    ),
  );
});

test('USER: listing all profiles is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    getDocsFromServer(collection(db, 'users')),
  );
});

// --------------------------------------------------
// Item report security tests
// --------------------------------------------------

test('ITEM: authenticated student reads item feed', async () => {
  const db = signedIn('alice');

  const result = await assertSucceeds(
    getDocsFromServer(collection(db, 'items')),
  );

  assert.equal(result.size, 5);
});

test('ITEM: student creates own open report', async () => {
  const db = signedIn('alice');

  await assertSucceeds(
    setDoc(doc(db, 'items', 'new-item'), item()),
  );
});

test('ITEM: nullable and omitted optional fields are valid', async () => {
  const db = signedIn('alice');

  const report = item({
    type: 'lost',
    handoverPoint: null,
  });

  delete report.imageUrl;

  await assertSucceeds(
    setDoc(doc(db, 'items', 'new-item'), report),
  );
});
test('ITEM: found report with owned photo reference is accepted', async () => {
  const db = signedIn('alice');

  await assertSucceeds(
    setDoc(doc(db, 'items', 'new-item'), item()),
  );
});

test('ITEM: found report with null photo is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    setDoc(
      doc(db, 'items', 'new-item'),
      item({ imageUrl: null }),
    ),
  );
});

test('ITEM: found report with omitted photo is denied', async () => {
  const db = signedIn('alice');
  const report = item();

  delete report.imageUrl;

  await assertFails(
    setDoc(doc(db, 'items', 'new-item'), report),
  );
});

test('ITEM: lost report with owned photo is accepted', async () => {
  const db = signedIn('alice');

  await assertSucceeds(
    setDoc(
      doc(db, 'items', 'new-item'),
      item({
        type: 'lost',
        imageUrl: `item-photos/alice/${'a'.repeat(32)}`,
      }),
    ),
  );
});

test('ITEM: lost report with null photo is accepted', async () => {
  const db = signedIn('alice');

  await assertSucceeds(
    setDoc(
      doc(db, 'items', 'new-item'),
      item({ type: 'lost', imageUrl: null }),
    ),
  );
});

test('ITEM: empty photo reference is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    setDoc(
      doc(db, 'items', 'new-item'),
      item({ imageUrl: '' }),
    ),
  );
});

test('ITEM: invalid photo identifier is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    setDoc(
      doc(db, 'items', 'new-item'),
      item({ imageUrl: 'item-photos/alice/invalid' }),
    ),
  );
});

test('ITEM: photo reference with extra path segments is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    setDoc(
      doc(db, 'items', 'new-item'),
      item({
        imageUrl: `item-photos/alice/${'a'.repeat(32)}/extra`,
      }),
    ),
  );
});

test('ITEM: uppercase photo identifier is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    setDoc(
      doc(db, 'items', 'new-item'),
      item({
        imageUrl: `item-photos/alice/${'A'.repeat(32)}`,
      }),
    ),
  );
});

test('ITEM: external photo URL is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    setDoc(
      doc(db, 'items', 'new-item'),
      item({ imageUrl: 'https://example.com/photo.jpg' }),
    ),
  );
});

test('ITEM: another users photo reference is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    setDoc(
      doc(db, 'items', 'new-item'),
      item({
        imageUrl: `item-photos/bob/${'a'.repeat(32)}`,
      }),
    ),
  );
});

test('ITEM: legacy found report can still be marked returned', async () => {
  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();

    await setDoc(
      doc(db, 'items', 'legacy-item'),
      item({
        status: 'claimed',
        imageUrl: null,
      }),
    );
  });

  const db = signedIn('custodian');

  await assertSucceeds(
    updateDoc(doc(db, 'items', 'legacy-item'), {
      status: 'returned',
    }),
  );
});

test('ITEM: custodian cannot change photo reference during status update', async () => {
  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();

    await setDoc(
      doc(db, 'items', 'photo-protected-item'),
      item({
        status: 'claimed',
        imageUrl: `item-photos/alice/${'a'.repeat(32)}`,
      }),
    );
  });

  const db = signedIn('custodian');
  const itemRef = doc(db, 'items', 'photo-protected-item');

  await assertFails(
    updateDoc(itemRef, {
      status: 'returned',
      imageUrl: `item-photos/alice/${'b'.repeat(32)}`,
    }),
  );

  await assertSucceeds(
    updateDoc(itemRef, {
      status: 'returned',
    }),
  );
});

test('ITEM: forged reporter ID is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    setDoc(
      doc(db, 'items', 'new-item'),
      item({ reporterId: 'bob' }),
    ),
  );
});
test('ITEM: other category is accepted', async () => {
  const db = signedIn('alice');

  await assertSucceeds(
    setDoc(
      doc(db, 'items', 'new-other-item'),
      item({ category: 'other' }),
    ),
  );
});
test('ITEM: invalid category is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    setDoc(
      doc(db, 'items', 'new-item'),
      item({ category: 'invalid-category' }),
    ),
  );
});

test('ITEM: missing required field is denied', async () => {
  const db = signedIn('alice');

  const report = item();
  delete report.title;

  await assertFails(
    setDoc(doc(db, 'items', 'new-item'), report),
  );
});

test('ITEM: incorrect field type is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    setDoc(
      doc(db, 'items', 'new-item'),
      item({ handoverPoint: 123 }),
    ),
  );
});

test('ITEM: creating an already claimed report is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    setDoc(
      doc(db, 'items', 'new-item'),
      item({ status: 'claimed' }),
    ),
  );
});

test('ITEM: student status update is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    updateDoc(doc(db, 'items', 'item-open'), {
      status: 'claimed',
    }),
  );
});

test('ITEM: an open item cannot skip receipt', async () => {
  const db = signedIn('custodian');

  await assertFails(
    updateDoc(doc(db, 'items', 'item-open'), { status: 'claimed' }),
  );
});

test('ITEM: custodian confirms receipt of an open item', async () => {
  const db = signedIn('custodian');

  await assertSucceeds(
    updateDoc(doc(db, 'items', 'item-open'), { status: 'held' }),
  );
});

test('ITEM: student cannot confirm receipt', async () => {
  const db = signedIn('alice');

  await assertFails(
    updateDoc(doc(db, 'items', 'item-open'), { status: 'held' }),
  );
});

test('ITEM: a held item cannot be claimed without an approval', async () => {
  const db = signedIn('custodian');

  await assertFails(
    updateDoc(doc(db, 'items', 'item-held'), { status: 'claimed' }),
  );
});

test('ITEM: custodian can mark claimed item returned', async () => {
  const db = signedIn('custodian');

  await assertSucceeds(
    updateDoc(doc(db, 'items', 'item-claimed'), {
      status: 'returned',
    }),
  );
});

test('ITEM: invalid status transition is denied', async () => {
  const db = signedIn('custodian');

  await assertFails(
    updateDoc(doc(db, 'items', 'item-open'), {
      status: 'returned',
    }),
  );
});

test('ITEM: custodian cannot change report ownership', async () => {
  const db = signedIn('custodian');

  await assertFails(
    updateDoc(doc(db, 'items', 'item-held'), {
      status: 'claimed',
      reporterId: 'custodian',
    }),
  );
});

test('ITEM: custodian cannot delete report', async () => {
  const db = signedIn('custodian');

  await assertFails(
    deleteDoc(doc(db, 'items', 'item-open')),
  );
});

// --------------------------------------------------
// Claim security tests
// --------------------------------------------------

test('CLAIM: student creates valid pending claim', async () => {
  const db = signedIn('alice');

  await assertSucceeds(
    newClaim(db, claim()),
  );
});

test('CLAIM: student reads own claim', async () => {
  const db = signedIn('alice');

  await assertSucceeds(
    getDocFromServer(doc(db, 'claims', 'claim-alice')),
  );
});

test('CLAIM: another students claim is private', async () => {
  const db = signedIn('alice');

  await assertFails(
    getDocFromServer(doc(db, 'claims', 'claim-bob')),
  );
});

test('CLAIM: student can query only own claims', async () => {
  const db = signedIn('alice');

  const ownClaims = query(
    collection(db, 'claims'),
    where('claimantId', '==', 'alice'),
  );

  const result = await assertSucceeds(
    getDocsFromServer(ownClaims),
  );

  assert.equal(result.size, 2);

  for (const entry of result.docs) {
    assert.equal(entry.data().claimantId, 'alice');
  }
});

test('CLAIM: unrestricted student query is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    getDocsFromServer(collection(db, 'claims')),
  );
});

test('CLAIM: custodian can read all claims', async () => {
  const db = signedIn('custodian');

  const result = await assertSucceeds(
    getDocsFromServer(collection(db, 'claims')),
  );

  assert.equal(result.size, 3);
});

test('CLAIM: forged claimant ID is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    newClaim(db, claim({
        claimantId: 'bob',
        claimantName: 'bob',
      })),
  );
});

test('CLAIM: forged claimant name is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    newClaim(db, claim({ claimantName: 'bob' })),
  );
});

test('CLAIM: creating an approved claim is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    newClaim(db, claim({ status: 'approved' })),
  );
});

test('CLAIM: nonexistent item is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    newClaim(db, claim({ itemId: 'missing-item' })),
  );
});

test('CLAIM: lost item cannot be claimed', async () => {
  const db = signedIn('alice');

  await assertFails(
    newClaim(db, claim({ itemId: 'item-lost' })),
  );
});

test('CLAIM: returned item cannot be claimed', async () => {
  const db = signedIn('alice');

  await assertFails(
    newClaim(db, claim({ itemId: 'item-returned' })),
  );
});

test('CLAIM: student cannot approve own claim', async () => {
  const db = signedIn('alice');

  await assertFails(
    updateDoc(doc(db, 'claims', 'claim-alice'), {
      status: 'approved',
    }),
  );
});

test('CLAIM: custodian approves and claims the item together', async () => {
  await assertSucceeds(approval(signedIn('custodian')));
});

test('CLAIM: approval without claiming the item is denied', async () => {
  const db = signedIn('custodian');

  await assertFails(
    updateDoc(doc(db, 'claims', 'claim-alice'), { status: 'approved' }),
  );
});

test('CLAIM: approval before receipt is denied', async () => {
  await env.withSecurityRulesDisabled(async (context) => {
    await updateDoc(doc(context.firestore(), 'items', 'item-held'), {
      status: 'open',
    });
  });

  await assertFails(approval(signedIn('custodian')));
});

test('CLAIM: a second approval for the same item is denied', async () => {
  const db = signedIn('custodian');

  await assertSucceeds(approval(db));

  await assertFails(
    updateDoc(doc(db, 'claims', 'claim-bob'), { status: 'approved' }),
  );
});

test('CLAIM: custodian can reject pending claim', async () => {
  const db = signedIn('custodian');

  await assertSucceeds(
    updateDoc(doc(db, 'claims', 'claim-alice'), {
      status: 'rejected',
    }),
  );
});

test('CLAIM: reopening a rejected claim is denied', async () => {
  const db = signedIn('custodian');

  await assertSucceeds(
    updateDoc(doc(db, 'claims', 'claim-alice'), {
      status: 'rejected',
    }),
  );

  await assertFails(
    updateDoc(doc(db, 'claims', 'claim-alice'), {
      status: 'pending',
    }),
  );
});

test('CLAIM: custodian cannot change claimant identity', async () => {
  const db = signedIn('custodian');

  await assertFails(
    updateDoc(doc(db, 'claims', 'claim-alice'), {
      status: 'rejected',
      claimantId: 'bob',
    }),
  );
});

test('CLAIM FLOW: receipt, approval and return', async () => {
  await env.withSecurityRulesDisabled(async (context) => {
    await updateDoc(doc(context.firestore(), 'items', 'item-held'), {
      status: 'open',
    });
  });
  const db = signedIn('custodian');
  const itemRef = doc(db, 'items', 'item-held');

  await assertSucceeds(updateDoc(itemRef, { status: 'held' }));
  await assertSucceeds(approval(db));
  await assertSucceeds(updateDoc(itemRef, { status: 'returned' }));

  const returned = await getDocFromServer(itemRef);
  assert.equal(returned.data().status, 'returned');
});

// --------------------------------------------------
// Unauthenticated access and default-deny tests
// --------------------------------------------------

test('SECURITY: unauthenticated item read is denied', async () => {
  const db = signedOut();

  await assertFails(
    getDocFromServer(doc(db, 'items', 'item-open')),
  );
});

test('SECURITY: unauthenticated item creation is denied', async () => {
  const db = signedOut();

  await assertFails(
    setDoc(doc(db, 'items', 'new-item'), item()),
  );
});

test('SECURITY: unauthenticated profile read is denied', async () => {
  const db = signedOut();

  await assertFails(
    getDocFromServer(doc(db, 'users', 'alice')),
  );
});

test('SECURITY: unauthenticated claim read is denied', async () => {
  const db = signedOut();

  await assertFails(
    getDocFromServer(doc(db, 'claims', 'claim-alice')),
  );
});

test('SECURITY: unknown collection remains inaccessible', async () => {
  const db = signedIn('custodian');

  await assertFails(
    getDocFromServer(doc(db, 'private', 'example')),
  );
});

// --------------------------------------------------
// Additional authorization regression tests
// --------------------------------------------------

test('ITEM: extra document field is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    setDoc(
      doc(db, 'items', 'new-item'),
      item({ unexpectedField: 'not allowed' }),
    ),
  );
});

test('ITEM: lost item status change is denied', async () => {
  const db = signedIn('custodian');

  await assertFails(
    updateDoc(doc(db, 'items', 'item-lost'), {
      status: 'claimed',
    }),
  );
});

test('CLAIM: extra document field is denied', async () => {
  const db = signedIn('alice');

  await assertFails(
    newClaim(db, claim({ unexpectedField: 'not allowed' })),
  );
});

test('CLAIM: student cannot edit own claim message', async () => {
  const db = signedIn('alice');

  await assertFails(
    updateDoc(doc(db, 'claims', 'claim-alice'), {
      message: 'Changed ownership explanation',
    }),
  );
});

test('CLAIM: student cannot delete own claim', async () => {
  const db = signedIn('alice');

  await assertFails(
    deleteDoc(doc(db, 'claims', 'claim-alice')),
  );
});

test('CLAIM: approval after item is claimed is denied', async () => {
  const db = signedIn('custodian');
  await assertSucceeds(approval(db));

  await assertFails(approval(db, 'claim-bob'));
});

test('SECURITY: unauthenticated item update is denied', async () => {
  const db = signedOut();

  await assertFails(
    updateDoc(doc(db, 'items', 'item-open'), {
      status: 'claimed',
    }),
  );
});

test('SECURITY: unauthenticated item deletion is denied', async () => {
  const db = signedOut();

  await assertFails(
    deleteDoc(doc(db, 'items', 'item-open')),
  );
});

test('SECURITY: unauthenticated claim update is denied', async () => {
  const db = signedOut();

  await assertFails(
    updateDoc(doc(db, 'claims', 'claim-alice'), {
      status: 'approved',
    }),
  );
});

test('SECURITY: unauthenticated claim deletion is denied', async () => {
  const db = signedOut();

  await assertFails(
    deleteDoc(doc(db, 'claims', 'claim-alice')),
  );
});

test('REVIEW: atomic claim approval succeeds', async () => {
  const db = signedIn('custodian');
  const batch = writeBatch(db);

  batch.update(doc(db, 'claims', 'claim-alice'), {
    status: 'approved',
  });
  batch.update(doc(db, 'claims', 'claim-bob'), {
    status: 'rejected',
  });
  batch.update(doc(db, 'items', 'item-held'), {
    status: 'claimed',
  });

  batch.set(doc(db, 'approvals', 'item-held'), { claimId: 'claim-alice' });

  await assertSucceeds(batch.commit());

  const first = await getDocFromServer(
    doc(db, 'claims', 'claim-alice'),
  );
  const second = await getDocFromServer(
    doc(db, 'claims', 'claim-bob'),
  );
  const item = await getDocFromServer(
    doc(db, 'items', 'item-held'),
  );

  assert.equal(first.data().status, 'approved');
  assert.equal(second.data().status, 'rejected');
  assert.equal(item.data().status, 'claimed');
});

test('REVIEW: failed approval leaves all records unchanged', async () => {
  const db = signedIn('custodian');
  const batch = writeBatch(db);

  batch.update(doc(db, 'claims', 'claim-alice'), {
    status: 'approved',
  });
  batch.update(doc(db, 'claims', 'claim-bob'), {
    status: 'rejected',
  });
  batch.update(doc(db, 'items', 'item-held'), {
    status: 'returned',
  });

  batch.set(doc(db, 'approvals', 'item-held'), { claimId: 'claim-alice' });

  await assertFails(batch.commit());

  const first = await getDocFromServer(
    doc(db, 'claims', 'claim-alice'),
  );
  const second = await getDocFromServer(
    doc(db, 'claims', 'claim-bob'),
  );
  const item = await getDocFromServer(
    doc(db, 'items', 'item-held'),
  );

  assert.equal(first.data().status, 'pending');
  assert.equal(second.data().status, 'pending');
  assert.equal(item.data().status, 'held');
});

// --------------------------------------------------
// Place service configuration
// --------------------------------------------------

async function seedPlaceService() {
  await env.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), 'config', 'placeService'), {
      baseUrl: 'https://nominatim.openstreetmap.org',
    });
  });
}

test('CONFIG: signed-in user reads the place service', async () => {
  await seedPlaceService();

  await assertSucceeds(
    getDocFromServer(doc(signedIn('alice'), 'config', 'placeService')),
  );
});

test('CONFIG: signed-out read is denied', async () => {
  await seedPlaceService();

  await assertFails(
    getDocFromServer(doc(signedOut(), 'config', 'placeService')),
  );
});

test('CONFIG: client update is denied', async () => {
  await seedPlaceService();

  await assertFails(
    setDoc(doc(signedIn('custodian'), 'config', 'placeService'), {
      baseUrl: 'https://example.com',
    }),
  );
});

test('CONFIG: client creation is denied', async () => {
  await assertFails(
    setDoc(doc(signedIn('custodian'), 'config', 'placeService'), {
      baseUrl: 'https://example.com',
    }),
  );
});

test('CONFIG: client deletion is denied', async () => {
  await seedPlaceService();

  await assertFails(
    deleteDoc(doc(signedIn('custodian'), 'config', 'placeService')),
  );
});

test('CONFIG: listing the collection is denied', async () => {
  await seedPlaceService();

  await assertFails(
    getDocsFromServer(collection(signedIn('custodian'), 'config')),
  );
});
// --------------------------------------------------
// Custom claim, university account and duplicate guards
// --------------------------------------------------

test('ROLE: a custodian profile role without the claim grants nothing', async () => {
  // The seeded custodian profile says custodian, but the token has no claim.
  const db = signedIn('custodian', {});

  await assertFails(
    updateDoc(doc(db, 'items', 'item-open'), { status: 'held' }),
  );
  await assertFails(getDocFromServer(doc(db, 'claims', 'claim-alice')));
});

test('ROLE: the claim must be the boolean true', async () => {
  const db = signedIn('custodian', { custodian: 'true' });

  await assertFails(
    updateDoc(doc(db, 'items', 'item-open'), { status: 'held' }),
  );
});

test('ACCOUNT: a verified university account can read items', async () => {
  const db = signedIn('alice');

  await assertSucceeds(getDocFromServer(doc(db, 'items', 'item-open')));
});

test('ACCOUNT: an unverified university account is denied', async () => {
  for (const claims of [{}, { email_verified: false }, { email_verified: 'true' }]) {
    const db = env
      .authenticatedContext('unverified', {
        email: 'unverified@aau.edu.et',
        ...claims,
      })
      .firestore();

    await assertFails(getDocFromServer(doc(db, 'items', 'item-open')));
    await assertFails(
      setDoc(doc(db, 'users', 'unverified'), profile('unverified')),
    );
    await assertFails(
      setDoc(
        doc(db, 'items', 'unverified-item'),
        item({ reporterId: 'unverified' }),
      ),
    );
    await assertFails(
      newClaim(
        db,
        claim({ claimantId: 'unverified', claimantName: 'unverified' }),
      ),
    );
  }
});

test('ACCOUNT: a non-university account cannot read items even if verified', async () => {
  const db = env
    .authenticatedContext('outsider', {
      email: 'outsider@example.com',
      email_verified: true,
    })
    .firestore();

  await assertFails(getDocFromServer(doc(db, 'items', 'item-open')));
  await assertFails(
    setDoc(
      doc(db, 'users', 'outsider'),
      profile('outsider', 'student', { email: 'outsider@example.com' }),
    ),
  );
});

test('CLAIM: a random document ID is denied', async () => {
  const db = signedIn('alice');

  await assertFails(setDoc(doc(db, 'claims', 'random-id'), claim()));
});

test('CLAIM: a second claim for the same item is denied', async () => {
  const db = signedIn('alice');

  await assertSucceeds(newClaim(db));
  await assertFails(newClaim(db, claim({ message: 'Trying again.' })));
});

test('CLAIM: the reporter cannot claim their own report', async () => {
  const db = signedIn('finder');

  await assertFails(
    newClaim(db, claim({ claimantId: 'finder', claimantName: 'finder' })),
  );
});

// --------------------------------------------------
// One winning claim per item
// --------------------------------------------------

// Reads with rules disabled, so the check sees the real stored state.
async function assertNothingChanged() {
  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    const read = (name, id) => getDocFromServer(doc(db, name, id));

    assert.equal((await read('items', 'item-held')).data().status, 'held');
    assert.equal((await read('claims', 'claim-alice')).data().status, 'pending');
    assert.equal((await read('claims', 'claim-bob')).data().status, 'pending');
    assert.equal((await read('approvals', 'item-held')).exists(), false);
  });
}

// Builds a batch from any mix of the three approval writes.
function commit(db, { item: claimItem, claims = [], winner }) {
  const batch = writeBatch(db);
  if (claimItem) {
    batch.update(doc(db, 'items', 'item-held'), { status: 'claimed' });
  }
  for (const id of claims) {
    batch.update(doc(db, 'claims', id), { status: 'approved' });
  }
  if (winner) {
    batch.set(doc(db, 'approvals', 'item-held'), { claimId: winner });
  }
  return batch.commit();
}

for (const [name, writes] of [
  ['claiming an item with no approved claim', { item: true }],
  ['a winner record without approving the claim', { item: true, winner: 'claim-alice' }],
  ['approving without the winner record', { item: true, claims: ['claim-alice'] }],
  ['approving without claiming the item', { claims: ['claim-alice'], winner: 'claim-alice' }],
  ['approving two claims in one batch', { item: true, claims: ['claim-alice', 'claim-bob'], winner: 'claim-alice' }],
  ['a winner that is not the approved claim', { item: true, claims: ['claim-alice'], winner: 'claim-bob' }],
]) {
  test(`APPROVAL: ${name} is denied and changes nothing`, async () => {
    await assertFails(commit(signedIn('custodian'), writes));
    await assertNothingChanged();
  });
}

test('APPROVAL: the winner record cannot be replaced', async () => {
  const db = signedIn('custodian');
  await assertSucceeds(approval(db));

  await assertFails(
    setDoc(doc(db, 'approvals', 'item-held'), { claimId: 'claim-bob' }),
  );
  await assertFails(deleteDoc(doc(db, 'approvals', 'item-held')));
});

test('APPROVAL: students cannot read or write the winner record', async () => {
  await assertSucceeds(approval(signedIn('custodian')));
  const db = signedIn('alice');

  await assertFails(getDocFromServer(doc(db, 'approvals', 'item-held')));
  await assertFails(
    setDoc(doc(db, 'approvals', 'item-open'), { claimId: 'claim-alice' }),
  );
});

test('APPROVAL: a pending claim for another item cannot win', async () => {
  await env.withSecurityRulesDisabled(async (context) => {
    await setDoc(
      doc(context.firestore(), 'claims', 'claim-elsewhere'),
      claim({ itemId: 'item-open' }),
    );
  });

  await assertFails(
    commit(signedIn('custodian'), {
      item: true,
      claims: ['claim-elsewhere'],
      winner: 'claim-elsewhere',
    }),
  );
  await assertNothingChanged();
});

// Linked found reports. item-lost belongs to finder.
function linked(uid, matchedItemId, overrides = {}) {
  return item({ reporterId: uid, matchedItemId, ...overrides });
}

function createReport(uid, data) {
  return setDoc(doc(signedIn(uid), 'items', 'new-report'), data);
}

async function closeLostItem() {
  await env.withSecurityRulesDisabled(async (context) => {
    await updateDoc(doc(context.firestore(), 'items', 'item-lost'), {
      status: 'returned',
    });
  });
}

test('MATCH: finder links an open lost item', async () => {
  await assertSucceeds(createReport('bob', linked('bob', 'item-lost')));
});

test('MATCH: unlinked report is allowed', async () => {
  await assertSucceeds(createReport('bob', item({ reporterId: 'bob' })));
});

test('MATCH: missing target is denied', async () => {
  await assertFails(createReport('bob', linked('bob', 'no-such-item')));
});

test('MATCH: found target is denied', async () => {
  await assertFails(createReport('bob', linked('bob', 'item-open')));
});

test('MATCH: closed lost target is denied', async () => {
  await closeLostItem();
  await assertFails(createReport('bob', linked('bob', 'item-lost')));
});

test('MATCH: linking your own lost item is denied', async () => {
  await assertFails(createReport('finder', linked('finder', 'item-lost')));
});

test('MATCH: a lost report cannot carry a link', async () => {
  await assertFails(
    createReport('bob', linked('bob', 'item-lost', { type: 'lost' })),
  );
});

test('MATCH: a path or non-text link is denied', async () => {
  await assertFails(createReport('bob', linked('bob', 'items/item-lost')));
  await assertFails(createReport('bob', linked('bob', 7)));
});

test('MATCH: a linked report goes through receipt, approval and return', async () => {
  await assertSucceeds(createReport('bob', linked('bob', 'item-lost')));
  await closeLostItem();
  await assertSucceeds(
    newClaim(signedIn('alice'), claim({ itemId: 'new-report' })),
  );
  const db = signedIn('custodian');
  const ref = doc(db, 'items', 'new-report');

  await assertSucceeds(updateDoc(ref, { status: 'held' }));
  await assertSucceeds(approval(db, 'new-report_alice', 'new-report'));
  await assertSucceeds(updateDoc(ref, { status: 'returned' }));
});

test('MATCH: the link cannot be added or changed later', async () => {
  await assertFails(
    updateDoc(doc(signedIn('bob'), 'items', 'item-open'), {
      matchedItemId: 'item-lost',
    }),
  );
  await assertFails(
    updateDoc(doc(signedIn('custodian'), 'items', 'item-open'), {
      status: 'claimed',
      matchedItemId: 'item-lost',
    }),
  );
});

test('MATCH: an existing link cannot be changed or removed', async () => {
  await assertSucceeds(createReport('bob', linked('bob', 'item-lost')));

  for (const uid of ['bob', 'custodian']) {
    const ref = doc(signedIn(uid), 'items', 'new-report');

    for (const matchedItemId of ['item-open', deleteField()]) {
      await assertFails(
        updateDoc(ref, { status: 'claimed', matchedItemId }),
      );
    }
  }
});
