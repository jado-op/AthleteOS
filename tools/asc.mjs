#!/usr/bin/env node
/**
 * App Store Connect API client — no SDK, per §19.
 *
 * Three details here are the whole reason this file exists rather than a
 * dependency. Each one cost a day on a previous app:
 *
 *  1. The ES256 JWT must be signed with `dsaEncoding: 'ieee-p1363'`. Node's
 *     default is DER, which every App Store Connect endpoint rejects as an
 *     invalid token without ever saying why.
 *
 *  2. `filter[identifier]` on /v1/bundleIds is a PREFIX match, and `included`
 *     pools capabilities across every match. Asking for
 *     `com.studentathlete.app` also returns the watch app, the
 *     complication and the widget, so capabilities must be read through the
 *     exact bundle's own relationship ids rather than off the top-level
 *     `included` array.
 *
 *  3. `GET /v1/builds/{id}/buildBundles` is forbidden for API keys, while
 *     `GET /v1/builds/{id}?include=buildBundles` returns the same records.
 *
 * Environment: ASC_KEY_ID, ASC_ISSUER_ID, ASC_PRIVATE_KEY (the .p8 contents).
 *
 * Usage:
 *   node tools/asc.mjs capabilities <bundle-id>
 *   node tools/asc.mjs apps
 *   node tools/asc.mjs certificates
 *   node tools/asc.mjs versions <bundle-id>
 *   node tools/asc.mjs builds <bundle-id> [limit]
 *   node tools/asc.mjs build-bundles <build-id>
 *   node tools/asc.mjs create-bundle-id <bundle-id> <name>
 *   node tools/asc.mjs enable-capability <bundle-id> <CAPABILITY_TYPE>
 *   node tools/asc.mjs provision <bundle-id> <name>   (create-bundle-id + every capability §19 needs)
 *   node tools/asc.mjs subscriptions <bundle-id>          (read-only: groups, products, prices)
 *   node tools/asc.mjs setup-subscriptions <bundle-id>    (§18: idempotent group + monthly/yearly Pro)
 *   node tools/asc.mjs set-notification-url <bundle-id> <url>   (App Store Server Notifications V2, prod + sandbox)
 *   node tools/asc.mjs upload-screenshots <bundle-id> <dir>   (replaces the editable version's en-US screenshots)
 *   node tools/asc.mjs upload-review-screenshot <bundle-id> <png>   (the paywall, as every Pro product's review screenshot)
 *   node tools/asc.mjs app-store-profiles <cert-serial> <out-dir> <bundle-id>...
 *       (fresh "SA AppStore <bundle>" IOS_APP_STORE profiles for manual signing)
 */

import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';

const BASE = 'https://api.appstoreconnect.apple.com';

function required(name) {
  const value = process.env[name];
  if (!value) {
    console.error(`missing ${name}`);
    process.exit(2);
  }
  return value;
}

const b64url = (input) => Buffer.from(input).toString('base64url');

/** An ES256 App Store Connect token, valid for 15 minutes. */
export function mintToken() {
  const keyId = required('ASC_KEY_ID');
  const issuerId = required('ASC_ISSUER_ID');
  const privateKey = crypto.createPrivateKey(required('ASC_PRIVATE_KEY'));

  const now = Math.floor(Date.now() / 1000);
  const header = { alg: 'ES256', kid: keyId, typ: 'JWT' };
  const payload = {
    iss: issuerId,
    iat: now,
    exp: now + 15 * 60, // Apple rejects anything beyond 20 minutes.
    aud: 'appstoreconnect-v1',
  };

  const signingInput = `${b64url(JSON.stringify(header))}.${b64url(JSON.stringify(payload))}`;
  const signature = crypto.sign('sha256', Buffer.from(signingInput), {
    key: privateKey,
    // (1) Without this the signature is DER-encoded and every call 401s.
    dsaEncoding: 'ieee-p1363',
  });

  return `${signingInput}.${signature.toString('base64url')}`;
}

let cachedToken;
async function api(path, { method = 'GET', body: requestBody } = {}) {
  cachedToken ??= mintToken();
  const res = await fetch(`${BASE}${path}`, {
    method,
    headers: {
      authorization: `Bearer ${cachedToken}`,
      accept: 'application/json',
      ...(requestBody ? { 'content-type': 'application/json' } : {}),
    },
    body: requestBody ? JSON.stringify(requestBody) : undefined,
  });
  const text = await res.text();
  let body;
  try {
    body = text ? JSON.parse(text) : {};
  } catch {
    body = { raw: text };
  }
  if (!res.ok) {
    const detail = body?.errors?.map((e) => `${e.title}: ${e.detail}`).join('; ') ?? text;
    throw new Error(`${res.status} ${path} — ${detail}`);
  }
  return body;
}

/** A plain-text response (e.g. offer code CSVs). */
async function apiText(path) {
  cachedToken ??= mintToken();
  const res = await fetch(`${BASE}${path}`, { headers: { authorization: `Bearer ${cachedToken}`, accept: 'text/csv' } });
  const text = await res.text();
  if (!res.ok) throw new Error(`${res.status} ${path} — ${text.slice(0, 200)}`);
  return text;
}

/**
 * Resolve one bundle id record by its *exact* identifier.
 * (2) The filter is a prefix match, so the result is narrowed here.
 */
async function exactBundle(identifier) {
  const body = await api(
    `/v1/bundleIds?filter[identifier]=${encodeURIComponent(identifier)}&limit=200`,
  );
  const hit = body.data.find((b) => b.attributes.identifier === identifier);
  if (!hit) {
    const seen = body.data.map((b) => b.attributes.identifier).join(', ') || '(none)';
    throw new Error(`no bundle id exactly "${identifier}". Prefix matches: ${seen}`);
  }
  return hit;
}

const commands = {
  /**
   * Manual-signing profiles for CI. Deletes and recreates one App Store
   * profile per bundle id every run — cheap, and it guarantees the profile
   * carries the bundle's CURRENT capabilities (HealthKit, App Groups...) and
   * the distribution certificate CI actually signs with. This is what stops
   * automatic signing from minting a new development certificate per run.
   */
  async 'app-store-profiles'(serial, outDir, ...identifiers) {
    if (!serial || !outDir || identifiers.length === 0) {
      throw new Error('usage: app-store-profiles <cert-serial> <out-dir> <bundle-id>...');
    }
    const fs = await import('node:fs');
    const path = await import('node:path');
    const normalise = (v) => String(v).toUpperCase().replace(/^0+/, '');
    const certs = await api('/v1/certificates?limit=200&fields[certificates]=serialNumber,certificateType,displayName');
    const cert = certs.data.find((c) => normalise(c.attributes.serialNumber) === normalise(serial));
    if (!cert) throw new Error(`no certificate with serial ${serial} in this team`);
    console.log(`certificate ${cert.id} (${cert.attributes.certificateType} ${cert.attributes.displayName})`);
    fs.mkdirSync(outDir, { recursive: true });

    for (const identifier of identifiers) {
      const bundle = await exactBundle(identifier);
      const name = `SA AppStore ${identifier}`;
      const existing = await api(`/v1/profiles?filter[name]=${encodeURIComponent(name)}&limit=200`);
      for (const old of existing.data) {
        await api(`/v1/profiles/${old.id}`, { method: 'DELETE' });
      }
      const created = await api('/v1/profiles', {
        method: 'POST',
        body: {
          data: {
            type: 'profiles',
            attributes: { name, profileType: 'IOS_APP_STORE' },
            relationships: {
              bundleId: { data: { type: 'bundleIds', id: bundle.id } },
              certificates: { data: [{ type: 'certificates', id: cert.id }] },
            },
          },
        },
      });
      const { uuid, profileContent } = created.data.attributes;
      fs.writeFileSync(path.join(outDir, `${uuid}.mobileprovision`), Buffer.from(profileContent, 'base64'));
      console.log(`${name}  uuid ${uuid}`);
    }
  },

  async apps() {
    const body = await api('/v1/apps?limit=200');
    for (const app of body.data) {
      console.log(`${app.id}  ${app.attributes.bundleId}  ${app.attributes.name}`);
    }
  },

  async capabilities(identifier) {
    if (!identifier) throw new Error('usage: capabilities <bundle-id>');
    const bundle = await exactBundle(identifier);
    console.log(`bundle ${bundle.attributes.identifier} (${bundle.id})`);
    console.log(`  name: ${bundle.attributes.name}`);
    console.log(`  platform: ${bundle.attributes.platform}`);

    // (2) Read capabilities through this bundle's own relationship, never the
    // pooled `included` array of a prefix-matched list response. Unlike most
    // list endpoints this one rejects `limit` outright (400: "This
    // relationship does not support this parameter") — a bundle only ever
    // has a handful of capabilities, so there is nothing to paginate anyway.
    const caps = await api(`/v1/bundleIds/${bundle.id}/bundleIdCapabilities`);
    const enabled = caps.data.map((c) => c.attributes.capabilityType).sort();
    console.log(`  capabilities (${enabled.length}):`);
    for (const c of enabled) console.log(`    - ${c}`);

    // §19: these five must all be present before the first archive, because
    // automatic signing builds the profile from the entitlements file and a
    // missing capability fails the *build*.
    const wanted = [
      'HEALTHKIT',
      'APPLE_ID_AUTH',
      'IN_APP_PURCHASE',
      'APP_GROUPS',
      'PUSH_NOTIFICATIONS',
    ];
    const missing = wanted.filter((w) => !enabled.includes(w));
    if (missing.length) {
      console.log(`  MISSING: ${missing.join(', ')}`);
      if (missing.includes('APP_GROUPS')) {
        console.log('    note: enabling APP_GROUPS is an API call, but ATTACHING the');
        console.log('    group to the App ID is a manual portal step — an API key cannot');
        console.log('    do it, and the archive fails with a bearer-token error (§19).');
      }
      process.exitCode = 1;
    } else {
      console.log('  all five required capabilities present');
    }
  },

  /**
   * §19/testflight.yml: every archive with -allowProvisioningUpdates can
   * mint a NEW certificate rather than reuse the one already imported from
   * APPLE_DIST_CERT_P12_BASE64, if Xcode's automatic-signing heuristics
   * don't recognise it as reusable — which is exactly how an account hits
   * "maximum number of certificates" over many CI runs. Read-only: lists
   * what exists so a human can pick which to revoke in the portal, never
   * revokes anything itself (§19: this file does provisioning, not
   * destructive account changes).
   */
  async certificates() {
    const body = await api(
      '/v1/certificates?limit=200'
      + '&fields[certificates]=name,certificateType,displayName,serialNumber,platform,expirationDate',
    );
    for (const c of body.data) {
      const a = c.attributes;
      console.log(`${c.id}  ${a.certificateType}  ${a.displayName ?? a.name}  expires ${a.expirationDate}  serial ${a.serialNumber}`);
    }
    console.log(`\n${body.data.length} certificate(s) total`);
  },

  async versions(identifier) {
    if (!identifier) throw new Error('usage: versions <bundle-id>');
    const apps = await api(`/v1/apps?filter[bundleId]=${encodeURIComponent(identifier)}`);
    const app = apps.data.find((a) => a.attributes.bundleId === identifier);
    if (!app) throw new Error(`no app with bundleId exactly "${identifier}"`);
    const body = await api(
      `/v1/apps/${app.id}/appStoreVersions?limit=20`
      + '&fields[appStoreVersions]=versionString,appStoreState,platform,createdDate',
    );
    for (const v of body.data) {
      const a = v.attributes;
      console.log(`${a.versionString}  ${a.appStoreState}  ${a.platform}  ${a.createdDate}`);
    }
  },

  async builds(identifier, limit = '10') {
    if (!identifier) throw new Error('usage: builds <bundle-id> [limit]');
    const apps = await api(`/v1/apps?filter[bundleId]=${encodeURIComponent(identifier)}`);
    const app = apps.data.find((a) => a.attributes.bundleId === identifier);
    if (!app) throw new Error(`no app with bundleId exactly "${identifier}"`);
    const body = await api(
      `/v1/builds?filter[app]=${app.id}&limit=${encodeURIComponent(limit)}`
      + '&sort=-uploadedDate'
      + '&fields[builds]=version,uploadedDate,processingState,expired,minOsVersion,usesNonExemptEncryption,preReleaseVersion,buildBetaDetail'
      + '&include=preReleaseVersion,buildBetaDetail'
      + '&fields[preReleaseVersions]=version,platform'
      + '&fields[buildBetaDetails]=internalBuildState,externalBuildState,autoNotifyEnabled',
    );
    if (!body.data.length) {
      console.log('no builds uploaded yet');
      return;
    }
    const included = new Map((body.included ?? []).map((r) => [`${r.type}/${r.id}`, r.attributes ?? {}]));
    const related = (b, name) => {
      const ref = b.relationships?.[name]?.data;
      return ref ? included.get(`${ref.type}/${ref.id}`) ?? {} : {};
    };
    for (const b of body.data) {
      const a = b.attributes;
      const pre = related(b, 'preReleaseVersion');
      const beta = related(b, 'buildBetaDetail');
      console.log(
        `${b.id}  version ${pre.version ?? '?'} (${a.version})  ${a.processingState}  `
        + `internal=${beta.internalBuildState ?? '?'} external=${beta.externalBuildState ?? '?'}  `
        + `encryption=${a.usesNonExemptEncryption ?? 'unanswered'}  ${a.uploadedDate}${a.expired ? '  EXPIRED' : ''}`,
      );
    }
    // Which tester groups exist, and whether they get new builds on their own.
    const groups = await api(`/v1/betaGroups?filter[app]=${app.id}&fields[betaGroups]=name,isInternalGroup,hasAccessToAllBuilds`);
    for (const g of groups.data ?? []) {
      const a = g.attributes;
      console.log(`group "${a.name}"  ${a.isInternalGroup ? 'internal' : 'external'}  allBuilds=${a.hasAccessToAllBuilds ?? '?'}`);
    }
  },

  /**
   * Every upload Apple received, including the ones that never became a
   * build because processing rejected them — with Apple's error messages
   * (the same ones it emails). An upload can say "UPLOAD SUCCEEDED" and
   * still be rejected here minutes later.
   */
  async uploads(identifier, limit = '10') {
    if (!identifier) throw new Error('usage: uploads <bundle-id> [limit]');
    const apps = await api(`/v1/apps?filter[bundleId]=${encodeURIComponent(identifier)}`);
    const app = apps.data.find((a) => a.attributes.bundleId === identifier);
    if (!app) throw new Error(`no app with bundleId exactly "${identifier}"`);
    const body = await api(`/v1/apps/${app.id}/buildUploads?limit=${encodeURIComponent(limit)}&sort=-uploadedDate`);
    if (!body.data?.length) {
      console.log('no uploads recorded');
      return;
    }
    for (const u of body.data) {
      const a = u.attributes ?? {};
      const state = a.state ?? {};
      console.log(`${u.id}  ${a.cfBundleShortVersionString ?? '?'} (${a.cfBundleVersion ?? '?'})  ${state.state ?? JSON.stringify(state)}  ${a.uploadedDate ?? a.createdDate ?? ''}`);
      for (const kind of ['errors', 'warnings', 'infos']) {
        for (const m of state[kind] ?? []) console.log(`    ${kind.slice(0, -1)}: ${m.code ?? ''} ${m.description ?? m.message ?? JSON.stringify(m)}`);
      }
    }
  },

  async 'build-bundles'(buildId) {
    if (!buildId) throw new Error('usage: build-bundles <build-id>');
    // (3) The sub-resource path is forbidden for API keys; the include is not.
    const body = await api(`/v1/builds/${buildId}?include=buildBundles`);
    for (const bundle of body.included ?? []) {
      const a = bundle.attributes ?? {};
      console.log(`${a.bundleId ?? '?'}  type=${a.bundleType ?? '?'}`);
      console.log(`  platformBuild: ${a.platformBuild ?? '—'}`);
      console.log(`  sdkBuild: ${a.sdkBuild ?? '—'}`);
      console.log(`  usesNonExemptEncryption: ${a.usesNonExemptEncryption ?? '—'}`);
      console.log(`  includesSymbols: ${a.includesSymbols ?? '—'}`);
      if (a.entitlements) {
        console.log('  entitlements as recorded by App Store Connect:');
        for (const [k, v] of Object.entries(a.entitlements)) {
          console.log(`    ${k} = ${JSON.stringify(v)}`);
        }
      }
    }
  },

  /** Registers a new App ID. Idempotent: if it already exists, returns it. */
  async 'create-bundle-id'(identifier, name) {
    if (!identifier || !name) throw new Error('usage: create-bundle-id <bundle-id> <name>');
    try {
      const existing = await exactBundle(identifier);
      console.log(`already exists: ${existing.attributes.identifier} (${existing.id})`);
      return existing;
    } catch {
      // fall through to create
    }
    const body = await api('/v1/bundleIds', {
      method: 'POST',
      body: {
        data: {
          type: 'bundleIds',
          attributes: { identifier, name, platform: 'IOS' },
        },
      },
    });
    console.log(`created: ${body.data.attributes.identifier} (${body.data.id})`);
    return body.data;
  },

  /**
   * §19: enabling most capabilities is an ordinary POST. Two exceptions this
   * command knows about — Sign in with Apple is rejected as a bare
   * capability (409, "select at least one configuration") without the
   * APPLE_ID_AUTH_APP_CONSENT/PRIMARY_APP_CONSENT setting; App Groups can be
   * *enabled* this way but the actual group container still has to be
   * created and attached in the portal by a human — an API key cannot do
   * that part, and skipping it fails the archive with a bearer-token error.
   */
  async 'enable-capability'(identifier, capabilityType) {
    if (!identifier || !capabilityType) throw new Error('usage: enable-capability <bundle-id> <CAPABILITY_TYPE>');
    const bundle = await exactBundle(identifier);

    const settings = capabilityType === 'APPLE_ID_AUTH'
      ? [{ key: 'APPLE_ID_AUTH_APP_CONSENT', options: [{ key: 'PRIMARY_APP_CONSENT' }] }]
      : [];

    try {
      const body = await api('/v1/bundleIdCapabilities', {
        method: 'POST',
        body: {
          data: {
            type: 'bundleIdCapabilities',
            attributes: { capabilityType, settings },
            relationships: { bundleId: { data: { type: 'bundleIds', id: bundle.id } } },
          },
        },
      });
      console.log(`enabled ${capabilityType} (${body.data.id})`);
    } catch (err) {
      if (/already exists|already enabled/i.test(err.message)) {
        console.log(`${capabilityType} already enabled`);
        return;
      }
      throw err;
    }
    if (capabilityType === 'APP_GROUPS') {
      console.log('  note: the capability flag is on, but the App Group container itself');
      console.log('  (group.com.studentathlete.app) still needs to be created and');
      console.log('  attached in the portal — Certificates, Identifiers & Profiles >');
      console.log('  Identifiers > App Groups tab. An API key cannot do this step (§19).');
    }
  },

  /**
   * Attempts the App Store Connect app record — the thing a TestFlight build
   * actually uploads into. CONFIRMED (not a permission issue with this key,
   * a hard API restriction): `POST /v1/apps` returns 403 "The resource
   * 'apps' does not allow 'CREATE'. Allowed operations are: GET_COLLECTION,
   * GET_INSTANCE, UPDATE" for every key role. Creating a new app has always
   * required the App Store Connect web UI (My Apps > +) — kept here so the
   * error is self-documenting rather than a silent gap, and so `provision`
   * can still report the exact next manual step.
   */
  async 'create-app'(identifier, name, sku) {
    if (!identifier || !name || !sku) throw new Error('usage: create-app <bundle-id> <name> <sku>');
    const apps = await api(`/v1/apps?filter[bundleId]=${encodeURIComponent(identifier)}`);
    const existing = apps.data.find((a) => a.attributes.bundleId === identifier);
    if (existing) {
      console.log(`already exists: ${existing.attributes.name} (${existing.id})`);
      return existing;
    }
    const body = await api('/v1/apps', {
      method: 'POST',
      body: {
        data: {
          type: 'apps',
          attributes: { bundleId: identifier, name, sku, primaryLocale: 'en-US' },
        },
      },
    });
    console.log(`created app: ${body.data.attributes.name} (${body.data.id})`);
    return body.data;
  },

  /** create-bundle-id, then every §19-required capability, in one call. */
  async provision(identifier, name) {
    if (!identifier || !name) throw new Error('usage: provision <bundle-id> <name>');
    await commands['create-bundle-id'](identifier, name);
    const required = ['HEALTHKIT', 'APPLE_ID_AUTH', 'IN_APP_PURCHASE', 'APP_GROUPS', 'PUSH_NOTIFICATIONS'];
    for (const cap of required) {
      try {
        await commands['enable-capability'](identifier, cap);
      } catch (err) {
        console.error(`  FAILED to enable ${cap}: ${err.message}`);
      }
    }
    console.log('');
    await commands.capabilities(identifier);
  },

  // ── §18 subscriptions ────────────────────────────────────────────────────

  async subscriptions(identifier) {
    if (!identifier) throw new Error('usage: subscriptions <bundle-id>');
    const app = await appFor(identifier);
    const groups = await api(`/v1/apps/${app.id}/subscriptionGroups?include=subscriptions&limit=50`);
    if (groups.data.length === 0) console.log('no subscription groups');
    for (const group of groups.data) {
      console.log(`group ${group.attributes.referenceName} (${group.id})`);
      const subs = await api(`/v1/subscriptionGroups/${group.id}/subscriptions?limit=50`);
      for (const sub of subs.data) {
        const a = sub.attributes;
        console.log(`  ${a.productId}  ${a.subscriptionPeriod}  state=${a.state}  familySharable=${a.familySharable}  (${sub.id})`);
      }
    }
    const attrs = app.attributes;
    console.log(`notification url (prod):    ${attrs.subscriptionStatusUrl ?? '(none)'} ${attrs.subscriptionStatusUrlVersion ?? ''}`);
    console.log(`notification url (sandbox): ${attrs.subscriptionStatusUrlForSandbox ?? '(none)'} ${attrs.subscriptionStatusUrlVersionForSandbox ?? ''}`);
  },

  /**
   * §18: "one subscription group, two products — monthly and annual, annual
   * at roughly 60% of twelve months"; §23: "roughly €5–7/month". Idempotent:
   * anything that already exists is left alone. Prices are set for the USA
   * base territory and then equalized to every other territory Apple offers.
   */
  /**
   * What each subscription really costs in a few territories — the price
   * StoreKit shows there (customer price, local currency).
   */
  /**
   * Everything App Store Connect needs before "Add for Review", checked from
   * the API: ✅ done, ❌ missing, ⚠️ worth a look, 👤 can't be read by an API
   * key (the web UI only). Read-only.
   */
  async readiness(identifier) {
    const app = await appFor(identifier);
    const lines = [];
    const ok = (label, detail = '') => lines.push(`✅ ${label}${detail ? ` — ${detail}` : ''}`);
    const missing = (label, detail = '') => lines.push(`❌ ${label}${detail ? ` — ${detail}` : ''}`);
    const warn = (label, detail = '') => lines.push(`⚠️  ${label}${detail ? ` — ${detail}` : ''}`);
    const manual = (label, detail = '') => lines.push(`👤 ${label}${detail ? ` — ${detail}` : ''}`);
    const safe = async (path) => { try { return await api(path); } catch (err) { return { error: err.message }; } };
    const filled = (v) => typeof v === 'string' ? v.trim().length > 0 : v !== null && v !== undefined;

    // The version being submitted.
    const versions = await api(`/v1/apps/${app.id}/appStoreVersions?filter[platform]=IOS&limit=5`);
    const version = versions.data.find((v) => ['PREPARE_FOR_SUBMISSION', 'DEVELOPER_REJECTED', 'REJECTED', 'METADATA_REJECTED'].includes(v.attributes.appStoreState)) ?? versions.data[0];
    if (!version) { missing('App Store version'); console.log(lines.join('\n')); return; }
    const va = version.attributes;
    ok(`Version ${va.versionString}`, va.appStoreState);
    filled(va.copyright) ? ok('Copyright', va.copyright) : missing('Copyright', 'e.g. "2026 <your name>"');

    const build = await safe(`/v1/appStoreVersions/${version.id}/build`);
    if (build.data) ok('Build selected', `build ${build.data.attributes.version}, ${build.data.attributes.processingState}`);
    else missing('Build selected for this version');

    const vLocs = await api(`/v1/appStoreVersions/${version.id}/appStoreVersionLocalizations`);
    const vLoc = vLocs.data.find((l) => l.attributes.locale === 'en-US') ?? vLocs.data[0];
    for (const [field, label, required] of [['description', 'Description', true], ['keywords', 'Keywords', true], ['supportUrl', 'Support URL', true], ['marketingUrl', 'Marketing URL', false], ['promotionalText', 'Promotional text', false]]) {
      const v = vLoc?.attributes?.[field];
      if (filled(v)) ok(label, String(v).length > 60 ? `${String(v).length} characters` : String(v));
      else if (required) missing(label); else warn(`${label} (optional)`, 'empty');
    }

    // Screenshots per device family.
    const sets = vLoc ? await api(`/v1/appStoreVersionLocalizations/${vLoc.id}/appScreenshotSets?limit=50`) : { data: [] };
    const counts = {};
    for (const set of sets.data) {
      const shots = await api(`/v1/appScreenshotSets/${set.id}/appScreenshots?limit=20`);
      counts[set.attributes.screenshotDisplayType] = shots.data.length;
    }
    const has = (re) => Object.entries(counts).filter(([k, n]) => re.test(k) && n > 0);
    const family = (label, re) => { const f = has(re); f.length ? ok(`${label} screenshots`, f.map(([k, n]) => `${k} ×${n}`).join(', ')) : missing(`${label} screenshots`); };
    family('iPhone', /IPHONE/);
    family('iPad', /IPAD/);
    family('Apple Watch', /WATCH/);

    // App information.
    const infos = await api(`/v1/apps/${app.id}/appInfos?include=primaryCategory`);
    const info = infos.data.find((i) => i.attributes.appStoreState !== 'READY_FOR_SALE') ?? infos.data[0];
    info?.relationships?.primaryCategory?.data ? ok('Primary category', info.relationships.primaryCategory.data.id) : missing('Primary category');
    const iLocs = await api(`/v1/appInfos/${info.id}/appInfoLocalizations`);
    const iLoc = iLocs.data.find((l) => l.attributes.locale === 'en-US') ?? iLocs.data[0];
    filled(iLoc?.attributes?.name) ? ok('Name', iLoc.attributes.name) : missing('Name');
    filled(iLoc?.attributes?.subtitle) ? ok('Subtitle', iLoc.attributes.subtitle) : warn('Subtitle (optional)', 'empty');
    filled(iLoc?.attributes?.privacyPolicyUrl) ? ok('Privacy policy URL', iLoc.attributes.privacyPolicyUrl) : missing('Privacy policy URL');
    const appRow = await api(`/v1/apps/${app.id}`);
    filled(appRow.data.attributes.contentRightsDeclaration) ? ok('Content rights', appRow.data.attributes.contentRightsDeclaration) : missing('Content rights declaration');
    const age = await safe(`/v1/appInfos/${info.id}/ageRatingDeclaration`);
    if (age.data) {
      const blanks = Object.entries(age.data.attributes).filter(([, v]) => v === null).map(([k]) => k);
      blanks.length ? warn('Age rating questionnaire', `unanswered: ${blanks.join(', ')}`) : ok('Age rating questionnaire', info.attributes.appStoreAgeRating ?? 'answered');
    } else missing('Age rating questionnaire');

    // Price and availability of the app itself.
    const schedule = await safe(`/v1/apps/${app.id}/appPriceSchedule?include=baseTerritory,manualPrices`);
    schedule.data ? ok('App price', `set (base ${schedule.data.relationships?.baseTerritory?.data?.id ?? '?'})`) : missing('App price (Free)', 'Pricing and Availability → Price');
    const avail = await safe(`/v1/apps/${app.id}/appAvailabilityV2`);
    if (avail.data) ok('Availability', avail.data.attributes?.availableInNewTerritories ? 'set, new territories on' : 'set');
    else {
      const terr = await safe(`/v1/apps/${app.id}/availableTerritories?limit=200`);
      terr.data?.length ? ok('Availability', `${terr.data.length} territories`) : missing('Availability (countries)');
    }

    // App Review information.
    const review = await safe(`/v1/appStoreVersions/${version.id}/appStoreReviewDetail`);
    const r = review.data?.attributes;
    if (!r) missing('App Review information', 'contact, notes');
    else {
      const contact = ['contactFirstName', 'contactLastName', 'contactPhone', 'contactEmail'].filter((f) => !filled(r[f]));
      contact.length ? missing('App Review contact', `missing ${contact.join(', ')}`) : ok('App Review contact', `${r.contactFirstName} ${r.contactLastName}, ${r.contactEmail}`);
      filled(r.notes) ? ok('App Review notes', `${r.notes.length} characters`) : missing('App Review notes');
      r.demoAccountRequired ? (filled(r.demoAccountName) ? ok('Demo account', r.demoAccountName) : missing('Demo account', 'required but empty')) : ok('Sign-in for review', 'no demo account needed (Sign in with Apple)');
    }

    // Subscriptions.
    const groups = await api(`/v1/apps/${app.id}/subscriptionGroups?limit=10`);
    for (const group of groups.data) {
      const gLocs = await api(`/v1/subscriptionGroups/${group.id}/subscriptionGroupLocalizations?limit=10`);
      const g = gLocs.data[0]?.attributes;
      g ? ok('Subscription group display name', `"${g.name}"`) : missing('Subscription group localization');
      const subs = await api(`/v1/subscriptionGroups/${group.id}/subscriptions?limit=10`);
      for (const sub of subs.data) {
        const a = sub.attributes;
        const shot = await safe(`/v1/subscriptions/${sub.id}/appStoreReviewScreenshot`);
        const locs = await api(`/v1/subscriptions/${sub.id}/subscriptionLocalizations?limit=10`);
        const issues = [];
        if (!shot.data) issues.push('no review screenshot');
        if (!locs.data.length) issues.push('no name/description');
        const label = `Subscription ${a.productId}`;
        if (a.state === 'MISSING_METADATA' || issues.length) missing(label, `${a.state}${issues.length ? `; ${issues.join(', ')}` : ''}`);
        else ok(label, `${a.state}${a.state === 'READY_TO_SUBMIT' ? ' — add it on the version page ("In-App Purchases and Subscriptions") so it is reviewed with the app' : ''}`);
      }
    }

    // Anything already submitted?
    const subsNow = await safe(`/v1/reviewSubmissions?filter[app]=${app.id}&filter[platform]=IOS&limit=5`);
    const open = (subsNow.data ?? []).filter((x) => !['COMPLETE', 'CANCELING'].includes(x.attributes.state));
    if (!open.length) ok('Review submissions', 'none open yet');
    for (const submission of open) {
      const items = await safe(`/v1/reviewSubmissions/${submission.id}/items?include=appStoreVersion&limit=20`);
      for (const i of items.data ?? []) {
        const rels = Object.entries(i.relationships ?? {}).map(([k, v]) => `${k}=${v?.data ? `${v.data.type}/${v.data.id}` : (v?.links ? 'link' : 'none')}`);
        console.log(`   item ${i.id}: ${i.attributes.state}; ${rels.join(' ')}`);
      }
      const what = (items.data ?? []).map((i) => {
        const v = (items.included ?? []).find((x) => x.id === i.relationships?.appStoreVersion?.data?.id);
        return v ? `version ${v.attributes.versionString} (${i.attributes.state})` : `${Object.keys(i.relationships ?? {}).find((k) => i.relationships[k]?.data) ?? 'item'} (${i.attributes.state})`;
      });
      warn(`Review submission ${submission.attributes.state}`, `${what.join(', ') || 'no items'}${submission.attributes.submittedDate ? `, submitted ${submission.attributes.submittedDate}` : ' — not submitted yet'}`);
    }

    // What the API can't see.
    manual('App Privacy', 'publish the data-collection answers (App Privacy page) — no API');
    manual('Agreements, Tax and Banking', 'Paid Apps agreement active, tax forms, bank account — required to sell subscriptions');
    manual('EU Digital Services Act', 'trader status (Business → your account) — required to be on the EU App Store');
    console.log(lines.join('\n'));
  },

  /** Picks the build (by build number) for the version that's being prepared. */
  async 'attach-build'(identifier, buildNumber) {
    if (!identifier || !buildNumber) throw new Error('usage: attach-build <bundle-id> <build-number>');
    const app = await appFor(identifier);
    const versions = await api(`/v1/apps/${app.id}/appStoreVersions?filter[platform]=IOS&filter[appStoreState]=PREPARE_FOR_SUBMISSION,DEVELOPER_REJECTED,REJECTED,METADATA_REJECTED`);
    const version = versions.data[0];
    if (!version) throw new Error('no version in preparation');
    const builds = await api(`/v1/builds?filter[app]=${app.id}&filter[version]=${encodeURIComponent(buildNumber)}&limit=5`);
    const build = builds.data.find((b) => b.attributes.version === String(buildNumber));
    if (!build) throw new Error(`no build ${buildNumber}`);
    if (build.attributes.processingState !== 'VALID') throw new Error(`build ${buildNumber} is ${build.attributes.processingState}`);
    await api(`/v1/appStoreVersions/${version.id}/relationships/build`, { method: 'PATCH', body: { data: { type: 'builds', id: build.id } } });
    console.log(`version ${version.attributes.versionString} now uses build ${buildNumber}`);
  },

  /** The app itself is free (Pro is the in-app subscription). */
  async 'set-free'(identifier) {
    const app = await appFor(identifier);
    const points = await api(`/v1/apps/${app.id}/appPricePoints?filter[territory]=USA&limit=200`);
    const free = points.data.find((p) => Number(p.attributes.customerPrice) === 0);
    if (!free) throw new Error('no free price point');
    await api('/v1/appPriceSchedules', {
      method: 'POST',
      body: {
        data: {
          type: 'appPriceSchedules',
          relationships: {
            app: { data: { type: 'apps', id: app.id } },
            baseTerritory: { data: { type: 'territories', id: 'USA' } },
            manualPrices: { data: [{ type: 'appPrices', id: '${free}' }] },
          },
        },
        included: [{
          type: 'appPrices', id: '${free}', attributes: { startDate: null },
          relationships: { appPricePoint: { data: { type: 'appPricePoints', id: free.id } } },
        }],
      },
    });
    console.log('app price: Free (base territory USA)');
  },

  /** On sale in every territory, and in new ones Apple adds. */
  async 'set-availability'(identifier) {
    const app = await appFor(identifier);
    const territories = await api('/v1/territories?limit=200');
    const refs = territories.data.map((t) => ({ local: `\${t-${t.id}}`, id: t.id }));
    await api('/v2/appAvailabilities', {
      method: 'POST',
      body: {
        data: {
          type: 'appAvailabilities',
          attributes: { availableInNewTerritories: true },
          relationships: {
            app: { data: { type: 'apps', id: app.id } },
            territoryAvailabilities: { data: refs.map((r) => ({ type: 'territoryAvailabilities', id: r.local })) },
          },
        },
        included: refs.map((r) => ({
          type: 'territoryAvailabilities', id: r.local,
          attributes: { available: true, releaseDate: null, preOrderEnabled: false },
          relationships: { territory: { data: { type: 'territories', id: r.id } } },
        })),
      },
    });
    console.log(`available in ${refs.length} territories (and new ones)`);
  },

  /** The listing texts and review notes as they are now (JSON between markers). */
  async 'metadata-get'(identifier) {
    const app = await appFor(identifier);
    const versions = await api(`/v1/apps/${app.id}/appStoreVersions?filter[platform]=IOS&limit=5`);
    const version = versions.data.find((v) => v.attributes.appStoreState === 'PREPARE_FOR_SUBMISSION') ?? versions.data[0];
    const vLocs = await api(`/v1/appStoreVersions/${version.id}/appStoreVersionLocalizations`);
    const vLoc = vLocs.data.find((l) => l.attributes.locale === 'en-US') ?? vLocs.data[0];
    const review = await api(`/v1/appStoreVersions/${version.id}/appStoreReviewDetail`).catch(() => ({ data: null }));
    const infos = await api(`/v1/apps/${app.id}/appInfos`);
    const age = await api(`/v1/appInfos/${infos.data[0].id}/ageRatingDeclaration`).catch(() => ({ data: null }));
    const out = {
      description: vLoc.attributes.description, promotionalText: vLoc.attributes.promotionalText,
      keywords: vLoc.attributes.keywords, marketingUrl: vLoc.attributes.marketingUrl, supportUrl: vLoc.attributes.supportUrl,
      notes: review.data?.attributes?.notes ?? null,
      ageRating: age.data?.attributes ?? null,
    };
    console.log('<<<METADATA');
    console.log(JSON.stringify(out, null, 2));
    console.log('METADATA>>>');
  },

  /**
   * Writes listing texts / review notes / age-rating answers from a JSON
   * file with any of: description, promotionalText, keywords, marketingUrl,
   * supportUrl, subtitle, privacyPolicyUrl, notes, ageRating.
   */
  async 'metadata-set'(identifier, file) {
    const fs = await import('node:fs');
    const wanted = JSON.parse(fs.readFileSync(file, 'utf8'));
    const app = await appFor(identifier);
    const versions = await api(`/v1/apps/${app.id}/appStoreVersions?filter[platform]=IOS&limit=5`);
    const version = versions.data.find((v) => v.attributes.appStoreState === 'PREPARE_FOR_SUBMISSION') ?? versions.data[0];
    const vLocs = await api(`/v1/appStoreVersions/${version.id}/appStoreVersionLocalizations`);
    const vLoc = vLocs.data.find((l) => l.attributes.locale === 'en-US') ?? vLocs.data[0];
    const text = Object.fromEntries(['description', 'promotionalText', 'keywords', 'marketingUrl', 'supportUrl'].filter((k) => typeof wanted[k] === 'string').map((k) => [k, wanted[k]]));
    if (Object.keys(text).length) {
      await api(`/v1/appStoreVersionLocalizations/${vLoc.id}`, { method: 'PATCH', body: { data: { type: 'appStoreVersionLocalizations', id: vLoc.id, attributes: text } } });
      console.log(`listing: ${Object.keys(text).join(', ')} updated`);
    }
    // Subtitle and privacy policy URL live on the app info's localization; only
    // the app info that is still editable takes changes.
    const infoText = Object.fromEntries(['subtitle', 'privacyPolicyUrl'].filter((k) => typeof wanted[k] === 'string').map((k) => [k, wanted[k]]));
    if (Object.keys(infoText).length) {
      const infos = await api(`/v1/apps/${app.id}/appInfos`);
      const live = new Set(['READY_FOR_DISTRIBUTION', 'READY_FOR_SALE', 'REPLACED_WITH_NEW_INFO']);
      const info = infos.data.find((i) => !live.has(i.attributes.appStoreState ?? i.attributes.state)) ?? infos.data[0];
      const iLocs = await api(`/v1/appInfos/${info.id}/appInfoLocalizations`);
      const iLoc = iLocs.data.find((l) => l.attributes.locale === 'en-US') ?? iLocs.data[0];
      await api(`/v1/appInfoLocalizations/${iLoc.id}`, { method: 'PATCH', body: { data: { type: 'appInfoLocalizations', id: iLoc.id, attributes: infoText } } });
      console.log(`app info: ${Object.keys(infoText).join(', ')} updated`);
    }
    if (typeof wanted.notes === 'string') {
      const review = await api(`/v1/appStoreVersions/${version.id}/appStoreReviewDetail`);
      await api(`/v1/appStoreReviewDetails/${review.data.id}`, { method: 'PATCH', body: { data: { type: 'appStoreReviewDetails', id: review.data.id, attributes: { notes: wanted.notes } } } });
      console.log(`review notes updated (${wanted.notes.length} characters)`);
    }
    if (typeof wanted.subscriptionReviewNote === 'string') {
      const groups = await api(`/v1/apps/${app.id}/subscriptionGroups?limit=10`);
      for (const group of groups.data) {
        const subs = await api(`/v1/subscriptionGroups/${group.id}/subscriptions?limit=10`);
        for (const sub of subs.data) {
          await api(`/v1/subscriptions/${sub.id}`, { method: 'PATCH', body: { data: { type: 'subscriptions', id: sub.id, attributes: { reviewNote: wanted.subscriptionReviewNote } } } });
          console.log(`review note set on ${sub.attributes.productId}`);
        }
      }
    }
    if (wanted.ageRating && typeof wanted.ageRating === 'object') {
      const infos = await api(`/v1/apps/${app.id}/appInfos`);
      const age = await api(`/v1/appInfos/${infos.data[0].id}/ageRatingDeclaration`);
      await api(`/v1/ageRatingDeclarations/${age.data.id}`, { method: 'PATCH', body: { data: { type: 'ageRatingDeclarations', id: age.data.id, attributes: wanted.ageRating } } });
      console.log(`age rating updated: ${Object.keys(wanted.ageRating).join(', ')}`);
    }
  },

  async 'subscription-prices'(identifier, territories = 'USA,DEU,FRA,ITA,ESP,NLD,AUT,CHE,GBR,CAN,AUS') {
    const app = await appFor(identifier);
    const wanted = new Set(territories.split(','));
    const groups = await api(`/v1/apps/${app.id}/subscriptionGroups?limit=50`);
    for (const group of groups.data) {
      const subs = await api(`/v1/subscriptionGroups/${group.id}/subscriptions?limit=50`);
      for (const sub of subs.data) {
        console.log(`${sub.attributes.productId}`);
        // Every price record (old and new, with the date each starts), all pages.
        const records = [];
        const included = [];
        let next = `/v1/subscriptions/${sub.id}/prices?include=subscriptionPricePoint,territory&limit=200`;
        while (next) {
          const page = await api(next);
          records.push(...page.data);
          included.push(...(page.included ?? []));
          next = page.links?.next ? page.links.next.replace('https://api.appstoreconnect.apple.com', '') : null;
        }
        const points = new Map(included.filter((r) => r.type === 'subscriptionPricePoints').map((r) => [r.id, r.attributes]));
        const territoryCurrency = new Map(included.filter((r) => r.type === 'territories').map((r) => [r.id, r.attributes.currency]));
        console.log(`  ${records.length} price records`);
        for (const price of records) {
          const territory = price.relationships?.territory?.data?.id;
          if (!wanted.has(territory)) continue;
          const point = points.get(price.relationships?.subscriptionPricePoint?.data?.id) ?? {};
          console.log(`  ${territory}  ${point.customerPrice ?? '?'} ${territoryCurrency.get(territory) ?? ''}  from ${price.attributes?.startDate ?? 'the start'}${price.attributes?.preserved ? ' (preserved)' : ''}  (proceeds ${point.proceeds ?? '?'})`);
        }
        const offers = await api(`/v1/subscriptions/${sub.id}/introductoryOffers?include=territory,subscriptionPricePoint&limit=200`);
        const offerPoints = new Map((offers.included ?? []).filter((r) => r.type === 'subscriptionPricePoints').map((r) => [r.id, r.attributes]));
        const shown = offers.data.filter((o) => wanted.has(o.relationships?.territory?.data?.id));
        console.log(`  introductory offers: ${offers.data.length} territories`);
        for (const o of shown) {
          const a = o.attributes;
          const point = offerPoints.get(o.relationships?.subscriptionPricePoint?.data?.id) ?? {};
          console.log(`    ${o.relationships.territory.data.id}  ${a.offerMode} ${a.numberOfPeriods}× ${a.duration}  ${point.customerPrice ?? 'free'}`);
        }
      }
    }
  },

  /**
   * A real introductory offer for new subscribers: `months` months at the
   * USD price `usd` (pay as you go), in every territory at Apple's equalized
   * local price. Replaces any introductory offer the subscription had.
   */
  /**
   * Sets a subscription's regular price: `usd` in the USA and Apple's
   * equalized price everywhere else, effective now (only safe before anyone
   * subscribes — later changes should go through App Store Connect's price
   * change flow so existing subscribers are notified).
   */
  async 'set-price'(identifier, productId, usd) {
    if (!identifier || !productId || !usd) throw new Error('usage: set-price <bundle-id> <product-id> <usd>');
    const app = await appFor(identifier);
    const groups = await api(`/v1/apps/${app.id}/subscriptionGroups?limit=50`);
    let sub;
    for (const group of groups.data) {
      const subs = await api(`/v1/subscriptionGroups/${group.id}/subscriptions?limit=50`);
      sub = sub ?? subs.data.find((x) => x.attributes.productId === productId);
    }
    if (!sub) throw new Error(`no subscription ${productId}`);
    const points = await api(`/v1/subscriptions/${sub.id}/pricePoints?filter[territory]=USA&limit=800`);
    const point = points.data.find((p) => p.attributes.customerPrice === usd);
    if (!point) throw new Error(`no USA price point at ${usd}`);
    const equal = await api(`/v1/subscriptionPricePoints/${point.id}/equalizations?limit=200&include=territory`);
    const targets = [{ id: point.id, territory: 'USA' }, ...equal.data.map((eq) => ({ id: eq.id, territory: eq.relationships?.territory?.data?.id }))];
    // Territories already at this price are left alone (re-runs only fix the rest).
    const current = await api(`/v1/subscriptions/${sub.id}/prices?include=subscriptionPricePoint,territory&limit=200`);
    const already = new Set(current.data
      .filter((p) => targets.some((t) => t.territory === p.relationships?.territory?.data?.id && t.id === p.relationships?.subscriptionPricePoint?.data?.id))
      .map((p) => p.relationships.territory.data.id));
    let ok = already.size;
    const failed = [];
    for (const target of targets.filter((t) => !already.has(t.territory))) {
      try {
        await withRetry(() => api('/v1/subscriptionPrices', {
          method: 'POST',
          body: { data: { type: 'subscriptionPrices', attributes: { preserveCurrentPrice: false },
            relationships: {
              subscription: { data: { type: 'subscriptions', id: sub.id } },
              subscriptionPricePoint: { data: { type: 'subscriptionPricePoints', id: target.id } },
              territory: { data: { type: 'territories', id: target.territory } },
            } } },
        }));
        ok += 1;
      } catch (err) {
        failed.push(`${target.territory}: ${err.message.slice(0, 160)}`);
      }
    }
    console.log(`${productId} → ${usd} USD: ${ok} territories (${already.size} already)${failed.length ? `, ${failed.length} failed` : ''}`);
    for (const f of failed.slice(0, 10)) console.log(`  ${f}`);
    if (!ok) throw new Error('no price was set');
  },

  /**
   * A free trial as the introductory offer (new subscribers only), in every
   * territory: e.g. set-free-trial <bundle> com.studentathlete.app.pro.yearly ONE_WEEK.
   * Replaces any earlier introductory offer on that product.
   */
  async 'set-free-trial'(identifier, productId, duration = 'ONE_WEEK') {
    if (!identifier || !productId) throw new Error('usage: set-free-trial <bundle-id> <product-id> [ONE_WEEK|TWO_WEEKS|ONE_MONTH]');
    const app = await appFor(identifier);
    const groups = await api(`/v1/apps/${app.id}/subscriptionGroups?limit=50`);
    let sub;
    for (const group of groups.data) {
      const subs = await api(`/v1/subscriptionGroups/${group.id}/subscriptions?limit=50`);
      sub = sub ?? subs.data.find((x) => x.attributes.productId === productId);
    }
    if (!sub) throw new Error(`no subscription ${productId}`);
    const old = await api(`/v1/subscriptions/${sub.id}/introductoryOffers?limit=200`);
    for (const offer of old.data) await withRetry(() => api(`/v1/subscriptionIntroductoryOffers/${offer.id}`, { method: 'DELETE' }));
    console.log(`removed ${old.data.length} old introductory offers`);
    const territories = await api('/v1/territories?limit=200');
    let ok = 0;
    const failed = [];
    for (const territory of territories.data) {
      try {
        await withRetry(() => api('/v1/subscriptionIntroductoryOffers', {
          method: 'POST',
          body: { data: {
            type: 'subscriptionIntroductoryOffers',
            attributes: { duration, offerMode: 'FREE_TRIAL', numberOfPeriods: 1 },
            relationships: {
              subscription: { data: { type: 'subscriptions', id: sub.id } },
              territory: { data: { type: 'territories', id: territory.id } },
            },
          } },
        }));
        ok += 1;
      } catch (err) {
        failed.push(`${territory.id}: ${err.message.slice(0, 120)}`);
      }
    }
    console.log(`free trial ${duration} on ${productId}: ${ok} territories${failed.length ? `, ${failed.length} failed` : ''}`);
    for (const f of failed.slice(0, 10)) console.log(`  ${f}`);
    if (!ok) throw new Error('no free trial was created');
  },

  /**
   * Team plan by hand: one-time codes a club or school hands to its players.
   * Creates (once) an offer code giving <duration> of <product> free, then
   * <count> one-time codes valid for 90 days, written as CSV to <out>.
   * team-codes <bundle> com.studentathlete.app.pro.yearly 25 ONE_YEAR codes.csv
   */
  async 'team-codes'(identifier, productId, count = '10', duration = 'ONE_YEAR', out = 'codes.csv') {
    if (!identifier || !productId) throw new Error('usage: team-codes <bundle-id> <product-id> [count] [duration] [out.csv]');
    const app = await appFor(identifier);
    const groups = await api(`/v1/apps/${app.id}/subscriptionGroups?limit=50`);
    let sub;
    for (const group of groups.data) {
      const subs = await api(`/v1/subscriptionGroups/${group.id}/subscriptions?limit=50`);
      sub = sub ?? subs.data.find((x) => x.attributes.productId === productId);
    }
    if (!sub) throw new Error(`no subscription ${productId}`);
    const name = `Team plan ${duration.toLowerCase().replace('_', ' ')}`;
    const existing = await api(`/v1/subscriptions/${sub.id}/offerCodes?limit=200`);
    let offer = existing.data.find((o) => o.attributes.name === name);
    if (!offer) {
      const territories = await api('/v1/territories?limit=200');
      const prices = territories.data.map((t, i) => ({ type: 'subscriptionOfferCodePrices', id: `\${price-${i}}` , territory: t.id }));
      offer = (await api('/v1/subscriptionOfferCodes', {
        method: 'POST',
        body: {
          data: {
            type: 'subscriptionOfferCodes',
            attributes: {
              name,
              customerEligibilities: ['NEW', 'EXPIRED'],
              offerEligibility: 'REPLACE_INTRO_OFFERS',
              offerMode: 'FREE_TRIAL',
              duration,
              numberOfPeriods: 1,
            },
            relationships: {
              subscription: { data: { type: 'subscriptions', id: sub.id } },
              prices: { data: prices.map((p) => ({ type: p.type, id: p.id })) },
            },
          },
          included: prices.map((p) => ({
            type: p.type, id: p.id,
            relationships: { territory: { data: { type: 'territories', id: p.territory } } },
          })),
        },
      })).data;
      console.log(`created offer code "${name}" (${offer.id})`);
    } else {
      console.log(`offer code "${name}" exists (${offer.id})`);
    }
    const expires = new Date(Date.now() + 90 * 86_400_000).toISOString().slice(0, 10);
    const batch = (await api('/v1/subscriptionOfferCodeOneTimeUseCodes', {
      method: 'POST',
      body: { data: {
        type: 'subscriptionOfferCodeOneTimeUseCodes',
        attributes: { numberOfCodes: Number(count), expirationDate: expires },
        relationships: { offerCode: { data: { type: 'subscriptionOfferCodes', id: offer.id } } },
      } },
    })).data;
    // Apple generates the codes in the background; poll for the CSV.
    let csv = '';
    for (let attempt = 0; attempt < 30 && !csv.trim(); attempt += 1) {
      await new Promise((r) => setTimeout(r, 10_000));
      try {
        csv = await apiText(`/v1/subscriptionOfferCodeOneTimeUseCodes/${batch.id}/values`);
      } catch (err) {
        if (attempt === 29) throw err;
      }
    }
    const fs = await import('node:fs');
    fs.writeFileSync(out, csv);
    console.log(`${csv.trim().split('\n').length} codes, valid until ${expires}, written to ${out} (not printed)`);
  },

  /**
   * Creator partnerships (launch roadmap, owner 2026-12-09): one offer code per creator, with one
   * custom code they can say out loud ("MAYA"), so App Store Connect reports redemptions per creator.
   * The discount isn't settled by the roadmap — it is passed in:
   *   free:<ONE_WEEK|ONE_MONTH|TWO_MONTHS|THREE_MONTHS|SIX_MONTHS|ONE_YEAR>   a free period, then the normal price
   *   pay:<usd>:<periods>                                                     <usd> per billing period for <periods> periods
   *   pct:<percent>[:<periods>]   <percent> off the plan's USA price (the nearest price point at or under it);
   *                               owner, 2026-12-09: 10 % — monthly for 3 months, yearly for the first year
   * creator-code <bundle> com.studentathlete.app.pro.monthly MAYA pay:0.99:3 [limit=1000] [days=90]
   * New subscribers only. Prints the redemption link to share; never prints anything else secret.
   */
  async 'creator-code'(identifier, productId, code, offer, limit = '1000', days = '90') {
    if (!identifier || !productId || !code || !offer) {
      throw new Error('usage: creator-code <bundle-id> <product-id> <CODE> <free:DURATION|pay:USD:PERIODS> [limit] [days]');
    }
    const custom = code.toUpperCase();
    if (!/^[A-Z0-9]{3,32}$/.test(custom)) throw new Error('the code must be 3–32 letters or digits');
    let [kind, a, b] = offer.split(':');
    if (!['free', 'pay', 'pct'].includes(kind) || !a || (kind === 'pay' && !b)) throw new Error(`not an offer: ${offer}`);
    const app = await appFor(identifier);
    const groups = await api(`/v1/apps/${app.id}/subscriptionGroups?limit=50`);
    let sub;
    for (const group of groups.data) {
      const subs = await api(`/v1/subscriptionGroups/${group.id}/subscriptions?limit=50`);
      sub = sub ?? subs.data.find((x) => x.attributes.productId === productId);
    }
    if (!sub) throw new Error(`no subscription ${productId}`);
    const period = sub.attributes.subscriptionPeriod; // ONE_MONTH or ONE_YEAR
    if (kind === 'pct') {
      // The plan's list price (setup-subscriptions' PLANS), less the percentage, to the price point at or under it.
      const list = { 'com.studentathlete.app.pro.monthly': 2.99, 'com.studentathlete.app.pro.yearly': 24.99 }[productId];
      if (!list) throw new Error(`no list price known for ${productId}`);
      const target = list * (1 - Number(a) / 100);
      const points = await api(`/v1/subscriptions/${sub.id}/pricePoints?filter[territory]=USA&limit=800`);
      const under = points.data.map((p) => p.attributes.customerPrice).filter((p) => Number(p) > 0 && Number(p) <= target + 1e-9)
        .sort((x, y) => Number(y) - Number(x));
      if (!under.length) throw new Error(`no USA price point under ${target.toFixed(2)}`);
      console.log(`${a} % off ${list} → ${under[0]} USD`);
      kind = 'pay';
      b = b ?? (period === 'ONE_YEAR' ? '1' : '3');
      a = under[0];
    }

    const name = `Creator ${custom}`;
    const existing = await api(`/v1/subscriptions/${sub.id}/offerCodes?limit=200`);
    let offerCode = existing.data.find((o) => o.attributes.name === name);
    if (!offerCode) {
      // Free: one price entry per territory. Pay: the USD price point and its equalizations.
      let prices;
      if (kind === 'free') {
        const territories = await api('/v1/territories?limit=200');
        prices = territories.data.map((t) => ({ territory: t.id }));
      } else {
        const points = await api(`/v1/subscriptions/${sub.id}/pricePoints?filter[territory]=USA&limit=800`);
        const point = points.data.find((p) => p.attributes.customerPrice === a);
        if (!point) throw new Error(`no USA price point at ${a}`);
        const equal = await api(`/v1/subscriptionPricePoints/${point.id}/equalizations?limit=200&include=territory`);
        prices = [{ territory: 'USA', point: point.id },
          ...equal.data.map((eq) => ({ territory: eq.relationships?.territory?.data?.id, point: eq.id }))];
      }
      const included = prices.map((p, i) => ({
        type: 'subscriptionOfferCodePrices', id: `\${price-${i}}`,
        relationships: {
          territory: { data: { type: 'territories', id: p.territory } },
          ...(p.point ? { subscriptionPricePoint: { data: { type: 'subscriptionPricePoints', id: p.point } } } : {}),
        },
      }));
      offerCode = (await api('/v1/subscriptionOfferCodes', {
        method: 'POST',
        body: {
          data: {
            type: 'subscriptionOfferCodes',
            attributes: kind === 'free'
              ? { name, customerEligibilities: ['NEW'], offerEligibility: 'REPLACE_INTRO_OFFERS', offerMode: 'FREE_TRIAL', duration: a, numberOfPeriods: 1 }
              : { name, customerEligibilities: ['NEW'], offerEligibility: 'REPLACE_INTRO_OFFERS', offerMode: 'PAY_AS_YOU_GO', duration: period, numberOfPeriods: Number(b) },
            relationships: {
              subscription: { data: { type: 'subscriptions', id: sub.id } },
              prices: { data: included.map((p) => ({ type: p.type, id: p.id })) },
            },
          },
          included,
        },
      })).data;
      console.log(`created offer "${name}" (${offer}) on ${productId}`);
    } else {
      console.log(`offer "${name}" exists`);
    }
    const expires = new Date(Date.now() + Number(days) * 86_400_000).toISOString().slice(0, 10);
    const customCodes = await api(`/v1/subscriptionOfferCodes/${offerCode.id}/customCodes?limit=200`);
    if (customCodes.data.some((c) => c.attributes.customCode === custom)) {
      console.log(`code ${custom} exists`);
    } else {
      await api('/v1/subscriptionOfferCodeCustomCodes', {
        method: 'POST',
        body: { data: {
          type: 'subscriptionOfferCodeCustomCodes',
          attributes: { customCode: custom, numberOfCodes: Number(limit), expirationDate: expires },
          relationships: { offerCode: { data: { type: 'subscriptionOfferCodes', id: offerCode.id } } },
        } },
      });
      console.log(`code ${custom}: up to ${limit} redemptions, valid until ${expires}`);
    }
    console.log(`share: https://apps.apple.com/redeem?ctx=offercodes&id=${app.id}&code=${custom}`);
  },

  async 'set-intro-offer'(identifier, productId, usd, months = '3') {
    if (!identifier || !productId || !usd) throw new Error('usage: set-intro-offer <bundle-id> <product-id> <usd> [months]');
    const app = await appFor(identifier);
    const groups = await api(`/v1/apps/${app.id}/subscriptionGroups?limit=50`);
    let sub;
    for (const group of groups.data) {
      const subs = await api(`/v1/subscriptionGroups/${group.id}/subscriptions?limit=50`);
      sub = sub ?? subs.data.find((x) => x.attributes.productId === productId);
    }
    if (!sub) throw new Error(`no subscription ${productId}`);

    const old = await api(`/v1/subscriptions/${sub.id}/introductoryOffers?limit=200`);
    for (const offer of old.data) await api(`/v1/subscriptionIntroductoryOffers/${offer.id}`, { method: 'DELETE' });
    console.log(`removed ${old.data.length} old introductory offers`);

    const points = await api(`/v1/subscriptions/${sub.id}/pricePoints?filter[territory]=USA&limit=800`);
    const point = points.data.find((p) => p.attributes.customerPrice === usd);
    if (!point) throw new Error(`no USA price point at ${usd}`);
    const equal = await api(`/v1/subscriptionPricePoints/${point.id}/equalizations?limit=200&include=territory`);
    const targets = [{ id: point.id, territory: 'USA' }, ...equal.data.map((eq) => ({ id: eq.id, territory: eq.relationships?.territory?.data?.id }))];
    let ok = 0;
    const failed = [];
    for (const target of targets) {
      try {
        await api('/v1/subscriptionIntroductoryOffers', {
          method: 'POST',
          body: {
            data: {
              type: 'subscriptionIntroductoryOffers',
              attributes: { duration: 'ONE_MONTH', offerMode: 'PAY_AS_YOU_GO', numberOfPeriods: Number(months) },
              relationships: {
                subscription: { data: { type: 'subscriptions', id: sub.id } },
                territory: { data: { type: 'territories', id: target.territory } },
                subscriptionPricePoint: { data: { type: 'subscriptionPricePoints', id: target.id } },
              },
            },
          },
        });
        ok += 1;
      } catch (err) {
        failed.push(`${target.territory}: ${err.message.slice(0, 120)}`);
      }
    }
    console.log(`introductory offer ${usd} USD × ${months} months: ${ok} territories${failed.length ? `, ${failed.length} failed` : ''}`);
    for (const f of failed.slice(0, 10)) console.log(`  ${f}`);
    if (!ok) throw new Error('no introductory offer was created');
  },

  async 'setup-subscriptions'(identifier, mode) {
    if (!identifier) throw new Error('usage: setup-subscriptions <bundle-id> [--texts-only]');
    // --texts-only: the display names and descriptions, nothing else — the
    // prices set per territory (asc-pricing) stay as they are.
    const textsOnly = mode === '--texts-only';
    const app = await appFor(identifier);
    const PLANS = [
      { productId: 'com.studentathlete.app.pro.yearly', name: 'Pro Yearly', period: 'ONE_YEAR', level: 1, usd: '24.99',
        description: 'A full year of ATHLE Pro.' },
      { productId: 'com.studentathlete.app.pro.monthly', name: 'Pro Monthly', period: 'ONE_MONTH', level: 2, usd: '2.99',
        description: 'One month of ATHLE Pro.' },
    ];

    // The group is the one holding the Pro products (whatever its reference
    // name became); an empty group, e.g. left by an earlier run, is removed.
    const groups = await api(`/v1/apps/${app.id}/subscriptionGroups?limit=50`);
    const productIds = new Set(PLANS.map((p) => p.productId));
    const counts = new Map();
    let group = null;
    for (const g of groups.data) {
      const subs = (await api(`/v1/subscriptionGroups/${g.id}/subscriptions?limit=50`)).data;
      counts.set(g.id, subs.length);
      if (!group && subs.some((sub) => productIds.has(sub.attributes.productId))) group = g;
    }
    group ??= groups.data.find((g) => g.attributes.referenceName === 'Student Athlete Pro');
    for (const g of groups.data) {
      if (g.id !== group?.id && counts.get(g.id) === 0) {
        await tryStep(`remove empty group ${g.attributes.referenceName} (${g.id})`, () =>
          api(`/v1/subscriptionGroups/${g.id}`, { method: 'DELETE' }));
      }
    }
    if (group) {
      console.log(`group exists: ${group.attributes.referenceName} (${group.id})`);
    } else {
      group = (await api('/v1/subscriptionGroups', {
        method: 'POST',
        body: { data: { type: 'subscriptionGroups', attributes: { referenceName: 'Student Athlete Pro' },
          relationships: { app: { data: { type: 'apps', id: app.id } } } } },
      })).data;
      console.log(`created group (${group.id})`);
    }
    await tryStep('group localization', async () => {
      const locs = (await api(`/v1/subscriptionGroups/${group.id}/subscriptionGroupLocalizations?limit=50`)).data;
      const en = locs.find((l) => l.attributes.locale === 'en-US');
      if (en) {
        return api(`/v1/subscriptionGroupLocalizations/${en.id}`, { method: 'PATCH',
          body: { data: { type: 'subscriptionGroupLocalizations', id: en.id, attributes: { name: 'ATHLE Pro' } } } });
      }
      return api('/v1/subscriptionGroupLocalizations', {
        method: 'POST',
        body: { data: { type: 'subscriptionGroupLocalizations', attributes: { name: 'ATHLE Pro', locale: 'en-US' },
          relationships: { subscriptionGroup: { data: { type: 'subscriptionGroups', id: group.id } } } } },
      });
    });

    const existing = (await api(`/v1/subscriptionGroups/${group.id}/subscriptions?limit=50`)).data;
    for (const plan of PLANS) {
      let sub = existing.find((s) => s.attributes.productId === plan.productId);
      if (textsOnly && !sub) {
        console.log(`${plan.productId} missing — run without --texts-only to create it`);
        continue;
      }
      if (sub) {
        console.log(`${plan.productId} exists (${sub.id}, ${sub.attributes.state})`);
      } else {
        sub = (await api('/v1/subscriptions', {
          method: 'POST',
          body: { data: { type: 'subscriptions',
            attributes: { name: plan.name, productId: plan.productId, subscriptionPeriod: plan.period, familySharable: true,
              groupLevel: plan.level, reviewNote: 'No purchase is needed to review Pro: the demo account in the review notes already has Pro granted server-side.' },
            relationships: { group: { data: { type: 'subscriptionGroups', id: group.id } } } } },
        })).data;
        console.log(`created ${plan.productId} (${sub.id})`);
      }

      await tryStep(`${plan.productId} localization`, async () => {
        const locs = (await api(`/v1/subscriptions/${sub.id}/subscriptionLocalizations?limit=50`)).data;
        const en = locs.find((l) => l.attributes.locale === 'en-US');
        if (en) {
          return api(`/v1/subscriptionLocalizations/${en.id}`, { method: 'PATCH',
            body: { data: { type: 'subscriptionLocalizations', id: en.id, attributes: { name: plan.name, description: plan.description } } } });
        }
        return api('/v1/subscriptionLocalizations', {
          method: 'POST',
          body: { data: { type: 'subscriptionLocalizations', attributes: { name: plan.name, locale: 'en-US', description: plan.description },
            relationships: { subscription: { data: { type: 'subscriptions', id: sub.id } } } } },
        });
      });

      if (textsOnly) continue;

      await tryStep(`${plan.productId} availability`, async () => {
        const territories = await api('/v1/territories?limit=200');
        return api('/v1/subscriptionAvailabilities', {
          method: 'POST',
          body: { data: { type: 'subscriptionAvailabilities', attributes: { availableInNewTerritories: true },
            relationships: {
              subscription: { data: { type: 'subscriptions', id: sub.id } },
              availableTerritories: { data: territories.data.map((t) => ({ type: 'territories', id: t.id })) },
            } } },
        });
      });

      await tryStep(`${plan.productId} price ${plan.usd} USD + equalized territories`, async () => {
        const points = await api(`/v1/subscriptions/${sub.id}/pricePoints?filter[territory]=USA&limit=800`);
        const point = points.data.find((p) => p.attributes.customerPrice === plan.usd);
        if (!point) throw new Error(`no USA price point at ${plan.usd}`);
        const setPrice = (pricePointId, territory) => api('/v1/subscriptionPrices', {
          method: 'POST',
          body: { data: { type: 'subscriptionPrices', attributes: { preserveCurrentPrice: false },
            relationships: {
              subscription: { data: { type: 'subscriptions', id: sub.id } },
              subscriptionPricePoint: { data: { type: 'subscriptionPricePoints', id: pricePointId } },
              ...(territory ? { territory: { data: { type: 'territories', id: territory } } } : {}),
            } } },
        });
        await setPrice(point.id, 'USA');
        const equal = await api(`/v1/subscriptionPricePoints/${point.id}/equalizations?limit=200&include=territory`);
        let ok = 0;
        let failed = 0;
        for (const eq of equal.data) {
          try {
            await setPrice(eq.id, eq.relationships?.territory?.data?.id);
            ok += 1;
          } catch {
            failed += 1;
          }
        }
        return `USA + ${ok} equalized territories${failed ? `, ${failed} failed` : ''}`;
      });
    }
    console.log('');
    await commands.subscriptions(identifier);
  },

  /**
   * Uploads every PNG in <dir> (sorted by name) to the editable App Store
   * version's en-US screenshots, replacing what's there. The display type
   * comes from the pixel size: 6.9"/6.7" iPhone, 13"/12.9" iPad and Apple Watch.
   */
  async 'upload-screenshots'(identifier, dir) {
    if (!identifier || !dir) throw new Error('usage: upload-screenshots <bundle-id> <dir>');
    const app = await appFor(identifier);
    const versions = await api(`/v1/apps/${app.id}/appStoreVersions?filter[platform]=IOS`);
    const version = versions.data.find((v) => ['PREPARE_FOR_SUBMISSION', 'DEVELOPER_REJECTED', 'REJECTED', 'METADATA_REJECTED'].includes(v.attributes.appStoreState));
    if (!version) throw new Error('no editable App Store version');
    const locs = await api(`/v1/appStoreVersions/${version.id}/appStoreVersionLocalizations`);
    const loc = locs.data.find((l) => l.attributes.locale === 'en-US');
    if (!loc) throw new Error('no en-US localization');

    const typeFor = (width, height) => {
      const key = `${Math.min(width, height)}x${Math.max(width, height)}`;
      if (['1320x2868', '1290x2796'].includes(key)) return 'APP_IPHONE_67';
      if (['2064x2752', '2048x2732'].includes(key)) return 'APP_IPAD_PRO_3GEN_129';
      if (['416x496', '374x446'].includes(key)) return 'APP_WATCH_SERIES_10';
      if (['410x502', '422x514'].includes(key)) return 'APP_WATCH_ULTRA';
      if (['396x484', '352x430'].includes(key)) return 'APP_WATCH_SERIES_7';
      return null;
    };
    const pngSize = (buffer) => ({ width: buffer.readUInt32BE(16), height: buffer.readUInt32BE(20) });

    const files = fs.readdirSync(dir).filter((f) => f.endsWith('.png')).sort();
    const byType = new Map();
    for (const file of files) {
      const buffer = fs.readFileSync(path.join(dir, file));
      const { width, height } = pngSize(buffer);
      const type = typeFor(width, height);
      if (!type) { console.log(`  skip ${file} (${width}x${height})`); continue; }
      if (!byType.has(type)) byType.set(type, []);
      if (byType.get(type).length < 10) byType.get(type).push({ file, buffer });
    }

    const sets = await api(`/v1/appStoreVersionLocalizations/${loc.id}/appScreenshotSets?limit=50`);
    for (const [type, shots] of byType) {
      let set = sets.data.find((s) => s.attributes.screenshotDisplayType === type);
      if (!set) {
        set = (await api('/v1/appScreenshotSets', { method: 'POST', body: { data: { type: 'appScreenshotSets',
          attributes: { screenshotDisplayType: type },
          relationships: { appStoreVersionLocalization: { data: { type: 'appStoreVersionLocalizations', id: loc.id } } } } } })).data;
      }
      const old = await api(`/v1/appScreenshotSets/${set.id}/appScreenshots?limit=50`);
      for (const shot of old.data) await api(`/v1/appScreenshots/${shot.id}`, { method: 'DELETE' });
      for (const { file, buffer } of shots) {
        const reserved = (await api('/v1/appScreenshots', { method: 'POST', body: { data: { type: 'appScreenshots',
          attributes: { fileName: file, fileSize: buffer.length },
          relationships: { appScreenshotSet: { data: { type: 'appScreenshotSets', id: set.id } } } } } })).data;
        for (const op of reserved.attributes.uploadOperations) {
          const headers = Object.fromEntries((op.requestHeaders ?? []).map((h) => [h.name, h.value]));
          const res = await fetch(op.url, { method: op.method, headers, body: buffer.subarray(op.offset, op.offset + op.length) });
          if (!res.ok) throw new Error(`upload ${file}: ${res.status}`);
        }
        await api(`/v1/appScreenshots/${reserved.id}`, { method: 'PATCH', body: { data: { type: 'appScreenshots', id: reserved.id,
          attributes: { uploaded: true, sourceFileChecksum: crypto.createHash('md5').update(buffer).digest('hex') } } } });
        console.log(`  ok: ${type} ${file}`);
      }
    }
  },

  /** The paywall screenshot App Review needs for each subscription (else "Missing Metadata"). */
  async 'upload-review-screenshot'(identifier, file) {
    if (!identifier || !file) throw new Error('usage: upload-review-screenshot <bundle-id> <png>');
    const app = await appFor(identifier);
    const buffer = fs.readFileSync(file);
    const groups = await api(`/v1/apps/${app.id}/subscriptionGroups?limit=50`);
    for (const group of groups.data) {
      const subs = await api(`/v1/subscriptionGroups/${group.id}/subscriptions?limit=50`);
      for (const sub of subs.data) {
        await tryStep(`${sub.attributes.productId} review screenshot`, async () => {
          const existing = await api(`/v1/subscriptions/${sub.id}/appStoreReviewScreenshot`).catch(() => ({ data: null }));
          if (existing.data) await api(`/v1/subscriptionAppStoreReviewScreenshots/${existing.data.id}`, { method: 'DELETE' });
          const reserved = (await api('/v1/subscriptionAppStoreReviewScreenshots', { method: 'POST', body: { data: {
            type: 'subscriptionAppStoreReviewScreenshots',
            attributes: { fileName: path.basename(file), fileSize: buffer.length },
            relationships: { subscription: { data: { type: 'subscriptions', id: sub.id } } } } } })).data;
          for (const op of reserved.attributes.uploadOperations) {
            const headers = Object.fromEntries((op.requestHeaders ?? []).map((h) => [h.name, h.value]));
            const res = await fetch(op.url, { method: op.method, headers, body: buffer.subarray(op.offset, op.offset + op.length) });
            if (!res.ok) throw new Error(`upload: ${res.status}`);
          }
          await api(`/v1/subscriptionAppStoreReviewScreenshots/${reserved.id}`, { method: 'PATCH', body: { data: {
            type: 'subscriptionAppStoreReviewScreenshots', id: reserved.id,
            attributes: { uploaded: true, sourceFileChecksum: crypto.createHash('md5').update(buffer).digest('hex') } } } });
          return 'uploaded';
        });
      }
    }
    await commands.subscriptions(identifier);
  },

  /** §18: App Store Server Notifications V2 for production and sandbox. */
  async 'set-notification-url'(identifier, url) {
    if (!identifier || !url) throw new Error('usage: set-notification-url <bundle-id> <url>');
    const app = await appFor(identifier);
    await api(`/v1/apps/${app.id}`, {
      method: 'PATCH',
      body: { data: { type: 'apps', id: app.id, attributes: {
        subscriptionStatusUrl: url, subscriptionStatusUrlVersion: 'V2',
        subscriptionStatusUrlForSandbox: url, subscriptionStatusUrlVersionForSandbox: 'V2',
      } } },
    });
    console.log(`notification url set to ${url} (V2, production + sandbox)`);
  },
};

async function appFor(identifier) {
  const apps = await api(`/v1/apps?filter[bundleId]=${encodeURIComponent(identifier)}`);
  const app = apps.data.find((a) => a.attributes.bundleId === identifier);
  if (!app) throw new Error(`no App Store Connect app for ${identifier} — create it in the web UI first`);
  return app;
}

/** One idempotent step: an "already exists"-style 409 is fine, anything else is reported, never fatal. */
/** Apple's API sometimes answers 500 under load: try again a little later. */
async function withRetry(fn, attempts = 4) {
  for (let i = 1; ; i += 1) {
    try {
      return await fn();
    } catch (err) {
      if (i >= attempts || !/\b5\d\d\b/.test(err.message)) throw err;
      await new Promise((r) => setTimeout(r, 1500 * i));
    }
  }
}

async function tryStep(label, fn) {
  try {
    const result = await fn();
    console.log(`  ok: ${label}${typeof result === 'string' ? ` — ${result}` : ''}`);
  } catch (err) {
    const benign = /409|already|duplicate/i.test(err.message);
    console.log(`  ${benign ? 'exists' : 'FAILED'}: ${label} — ${err.message}`);
  }
}

// Only dispatch when run as a script, so the module stays importable by tests.
if (process.argv[1] && import.meta.url === `file://${process.argv[1]}`) {
  const [command, ...args] = process.argv.slice(2);
  const handler = commands[command];
  if (!handler) {
    console.error(`unknown command ${JSON.stringify(command)}`);
    console.error(`available: ${Object.keys(commands).join(', ')}`);
    process.exit(2);
  }
  handler(...args).catch((err) => {
    console.error(err.message);
    process.exit(1);
  });
}
