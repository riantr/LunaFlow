// THE REGISTRY, AND THE VERSION IT SERVES.
//
// ONE implementation of "which version does the registry serve for this
// module", because two copies of it are two things to forget to update -- and
// the copy nobody updates is the one that keeps pointing at a version the
// registry stopped serving.
//
// THE VERSION IS THE REGISTRY'S, NOT THIS TREE'S.  A check that runs on
// every commit has to measure what a CONSUMER gets today, and a version this
// tree has not published yet is not what a consumer gets: reading the version
// out of `moon.mod` would make the check ask the registry for a version that
// does not exist yet, and the answer to that is "UNKNOWN", which is a false
// alarm on every commit between the version bump and the release.
//
// The caller decides what to do with an unreachable registry; this module
// only says that it could not be reached, and why.
//
// Dependency-free, like the rest of the harness.

export const REGISTRY_API = 'https://mooncakes.io/api/v0/modules';

///|
/// The version the registry currently serves for a module coordinate.
///
/// Throws with the reason when the registry cannot be reached, answers
/// without one, or names no version -- a caller that cannot decide must say
/// UNKNOWN, and it needs the reason to say it with.
export async function latestVersion(module) {
  const url = `${REGISTRY_API}/${module}`;
  let last = '';
  for (let attempt = 1; attempt <= 3; attempt += 1) {
    let res;
    try {
      res = await fetch(url);
    } catch (e) {
      last = `the registry could not be reached: ${e && e.message ? e.message : e}`;
      continue;
    }
    if (!res.ok) {
      last = `the registry query failed: HTTP ${res.status}`;
      continue;
    }
    let body;
    try {
      body = await res.json();
    } catch (e) {
      last = `the registry's answer was not JSON: ${e && e.message ? e.message : e}`;
      continue;
    }
    const version = body && body.latest_version;
    if (!version) {
      last = `the registry named no latest_version for ${module}`;
      continue;
    }
    return version;
  }
  throw new Error(last);
}
