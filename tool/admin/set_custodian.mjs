// Grants or removes the `custodian` custom claim. Needs Node 22 or newer.
//
// Local emulator:
//   node tool/admin/set_custodian.mjs user@aau.edu.et
//   node tool/admin/set_custodian.mjs user@aau.edu.et --remove
//
// Production (project administrator only):
//   set GOOGLE_ACCESS_TOKEN to the output of `gcloud auth print-access-token`
//   node tool/admin/set_custodian.mjs user@aau.edu.et --production
//
// Only the `custodian` claim is changed. Other custom claims are kept.

const args = process.argv.slice(2);
const email = args.find((argument) => !argument.startsWith('--'));
const production = args.includes('--production');
const remove = args.includes('--remove');
const unknown = args.filter(
  (argument) =>
    argument.startsWith('--') &&
    !['--production', '--remove'].includes(argument),
);

function fail(message) {
  console.error(message);
  process.exit(1);
}

if (!email || unknown.length > 0) {
  fail('Usage: node tool/admin/set_custodian.mjs <email> [--remove] [--production]');
}

const projectId = production ? 'campuslost-aau' : 'demo-campuslost';
const origin = production
  ? 'https://identitytoolkit.googleapis.com'
  : 'http://127.0.0.1:9099/identitytoolkit.googleapis.com';
// "owner" is the emulator's built-in administrator token.
const token = production ? process.env.GOOGLE_ACCESS_TOKEN : 'owner';

if (!token) fail('Set GOOGLE_ACCESS_TOKEN before using --production.');

async function call(method, body) {
  const headers = {
    authorization: `Bearer ${token}`,
    'content-type': 'application/json',
  };
  if (production) headers['x-goog-user-project'] = projectId;

  const response = await fetch(
    `${origin}/v1/projects/${projectId}/accounts:${method}`,
    { method: 'POST', headers, body: JSON.stringify(body) },
  );
  const data = await response.json();
  if (!response.ok) fail(data.error?.message ?? `HTTP ${response.status}`);
  return data;
}

try {
  const found = await call('lookup', { email: [email.toLowerCase()] });
  const account = found.users?.[0];
  if (!account) fail(`No account for ${email} in ${projectId}.`);

  const claims = JSON.parse(account.customAttributes || '{}');
  if (remove) delete claims.custodian;
  else claims.custodian = true;

  await call('update', {
    localId: account.localId,
    customAttributes: JSON.stringify(claims),
  });
  console.log(
    `${remove ? 'Removed' : 'Granted'} custodian for ${email} in ${projectId}. ` +
      'The user must sign out and sign in again.',
  );
} catch (error) {
  fail(`Could not reach ${projectId}: ${error.message}`);
}
