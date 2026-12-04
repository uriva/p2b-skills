import { createGithubPullRequest, mergeGithubPullRequest } from "../scripts/github.ss"

mockMergeSuccess = (host, method, path, headers, body) => {
  isMergeEndpoint = method == "PUT" && path == "/repos/acme/app/pulls/42/merge"
  hasSquash = stringIncludes({ haystack: body, needle: "\"merge_method\":\"squash\"" }).result
  ok = isMergeEndpoint && hasSquash
  return ok ? { status: 200, body: "{\"sha\":\"abc123def\",\"merged\":true,\"message\":\"Pull Request successfully merged\"}" } : { status: 400, body: "{\"message\":\"bad request\"}" }
}

mockMergeFailure = (host, method, path, headers, body) => {
  return { status: 405, body: "{\"message\":\"Pull Request is not mergeable\"}" }
}

mockCrossRepoPr403 = (host, method, path, headers, body) => {
  return { status: 403, body: "{\"message\":\"Resource not accessible by integration\",\"status\":\"403\"}" }
}

mergesPullRequestWithSquash = () => {
  f = override(mergeGithubPullRequest, { httpRequest: mockMergeSuccess })
  res = f({ githubToken: "tok", owner: "acme", repo: "app", pullNumber: "42", mergeMethod: "squash", commitTitle: "Ship feature (#42)" })
  assert({ condition: res.success == true, message: "expected merge to succeed" })
  assert({ condition: res.result == "abc123def", message: "expected merged commit sha in result" })
  return true
}

reportsMergeFailure = () => {
  f = override(mergeGithubPullRequest, { httpRequest: mockMergeFailure })
  res = f({ githubToken: "tok", owner: "acme", repo: "app", pullNumber: "42", mergeMethod: "squash", commitTitle: "" })
  assert({ condition: res.success == false, message: "expected merge to fail" })
  assert({ condition: stringIncludes({ haystack: res.error, needle: "GITHUB_MERGE_PULL_REQUEST_ERROR" }).result, message: "expected GITHUB_MERGE_PULL_REQUEST_ERROR" })
  return true
}

explainsCrossRepoAppBoundaryOn403 = () => {
  f = override(createGithubPullRequest, { httpRequest: mockCrossRepoPr403 })
  res = f({ githubToken: "tok", owner: "upstream", repo: "awesome-list", title: "Add entry", body: "Details", head: "forkuser:add-entry", base: "main" })
  assert({ condition: res.success == false, message: "expected 403 PR creation to fail" })
  assert({ condition: stringIncludes({ haystack: res.error, needle: "GitHub App" }).result, message: "expected GitHub App cross-repo hint on 403" })
  return true
}
