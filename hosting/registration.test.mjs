import test from 'node:test';
import assert from 'node:assert/strict';

process.env.SUPABASE_URL = 'https://test.supabase.co';
process.env.SUPABASE_PUBLISHABLE_KEY = 'sb_publishable_test';
process.env.WEB_ORIGIN = 'https://app.example.org';

const { api } = await import('./server.mjs');

test('registration returns 202 when Supabase requires email confirmation', async (t) => {
  const calls = [];
  const server = api(async (url, options) => {
    calls.push({ url, options });
    return Response.json({
      user: { id: '11111111-1111-4111-8111-111111111111' },
      // Supabase omits access_token until the email confirmation flow is complete.
    });
  });

  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  t.after(() => server.close());

  const response = await fetch(
    'http://127.0.0.1:' + server.address().port + '/v1/register',
    {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({
        fullName: 'New Traveller',
        email: 'new@example.org',
        password: 'valid-password-123',
      }),
    },
  );

  assert.equal(response.status, 202);
  assert.deepEqual(await response.json(), { requires_email_confirmation: true });
  assert.equal(calls.length, 1);
  assert.equal(calls[0].url.pathname, '/auth/v1/signup');
  assert.equal(
    calls[0].url.searchParams.get('redirect_to'),
    'https://app.example.org/auth/sign-in',
  );
  assert.deepEqual(JSON.parse(calls[0].options.body), {
    email: 'new@example.org',
    password: 'valid-password-123',
    data: { full_name: 'New Traveller' },
  });
});
