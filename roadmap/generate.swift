// Builds roadmap/README.md from the "Ideas" discussions of this repository.
//
// Votes are GitHub upvotes on each discussion (one per GitHub account).
// Status comes from labels: "in progress", "planned", "done". Closed
// discussions without "done" are left out (declined or duplicates).
//
// Needs GITHUB_TOKEN and GITHUB_REPOSITORY (set by GitHub Actions).
// Foundation only:  swift roadmap/generate.swift

import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

// MARK: Input

let env = ProcessInfo.processInfo.environment
let repo = env["GITHUB_REPOSITORY"] ?? "iamtulioleite/scalefy-workspaces-releases"
guard let token = env["GITHUB_TOKEN"], !token.isEmpty else { fail("Set GITHUB_TOKEN.") }
let parts = repo.split(separator: "/").map(String.init)
guard parts.count == 2 else { fail("GITHUB_REPOSITORY must be owner/name.") }
let output = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("README.md")

let query = """
query($owner: String!, $name: String!, $cursor: String) {
  repository(owner: $owner, name: $name) {
    discussions(first: 100, after: $cursor, orderBy: {field: CREATED_AT, direction: DESC}) {
      pageInfo { hasNextPage endCursor }
      nodes {
        number title url upvoteCount closed createdAt
        category { slug }
        comments { totalCount }
        labels(first: 10) { nodes { name } }
      }
    }
  }
}
"""

// MARK: Model

struct Response: Decodable {
    struct Payload: Decodable { let repository: Repository }
    struct Repository: Decodable { let discussions: Page }
    struct Page: Decodable { let pageInfo: PageInfo; let nodes: [Idea] }
    struct PageInfo: Decodable { let hasNextPage: Bool; let endCursor: String? }
    struct GraphQLError: Decodable { let message: String }
    let data: Payload?
    let errors: [GraphQLError]?
}

struct Idea: Decodable {
    struct Category: Decodable { let slug: String }
    struct Count: Decodable { let totalCount: Int }
    struct Labels: Decodable { struct Label: Decodable { let name: String }; let nodes: [Label] }
    let number: Int
    let title: String
    let url: String
    let upvoteCount: Int
    let closed: Bool
    let createdAt: String
    let category: Category
    let comments: Count
    let labels: Labels

    enum Status: String, CaseIterable { case inProgress, planned, suggested, done }

    /// nil: closed without "done" (declined or a duplicate).
    var status: Status? {
        let names = Set(labels.nodes.map { $0.name.lowercased() })
        if names.contains("done") { return .done }
        if closed { return nil }
        if names.contains("in progress") { return .inProgress }
        if names.contains("planned") { return .planned }
        return .suggested
    }
}

// MARK: GitHub

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(1)
}

func fetchPage(cursor: String?) -> Response.Page {
    var request = URLRequest(url: URL(string: "https://api.github.com/graphql")!, timeoutInterval: 30)
    request.httpMethod = "POST"
    request.setValue("bearer \(token)", forHTTPHeaderField: "Authorization")
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    var variables: [String: Any] = ["owner": parts[0], "name": parts[1]]
    variables["cursor"] = cursor ?? NSNull()
    request.httpBody = try? JSONSerialization.data(withJSONObject: ["query": query, "variables": variables])

    let done = DispatchSemaphore(value: 0)
    nonisolated(unsafe) var result: Result<Data, Error> = .failure(URLError(.unknown))
    URLSession.shared.dataTask(with: request) { data, _, error in
        result = data.map { .success($0) } ?? .failure(error ?? URLError(.badServerResponse))
        done.signal()
    }.resume()
    done.wait()

    do {
        let response = try JSONDecoder().decode(Response.self, from: result.get())
        if let errors = response.errors, !errors.isEmpty {
            fail("GraphQL error: " + errors.map(\.message).joined(separator: "; "))
        }
        guard let page = response.data?.repository.discussions else { fail("GraphQL: no data") }
        return page
    } catch {
        fail("GitHub request failed: \(error)")
    }
}

func fetchIdeas() -> [Idea] {
    var ideas: [Idea] = []
    var cursor: String?
    while true {
        let page = fetchPage(cursor: cursor)
        ideas += page.nodes.filter { $0.category.slug == "ideas" }
        guard page.pageInfo.hasNextPage else { return ideas }
        cursor = page.pageInfo.endCursor
    }
}

// MARK: Markdown

func clean(_ title: String) -> String {
    title.replacingOccurrences(of: "|", with: "\\|")
        .replacingOccurrences(of: "\n", with: " ")
        .trimmingCharacters(in: .whitespaces)
}

func table(_ items: [Idea]) -> String {
    guard !items.isEmpty else { return "_Nothing here yet._\n" }
    var rows = ["| Votes | Suggestion | Comments |", "|---:|---|---:|"]
    for d in items {
        rows.append("| **\(d.upvoteCount)** | [\(clean(d.title))](\(d.url)) | \(d.comments.totalCount) |")
    }
    return rows.joined(separator: "\n") + "\n"
}

var groups: [Idea.Status: [Idea]] = [:]
for idea in fetchIdeas() {
    if let status = idea.status { groups[status, default: []].append(idea) }
}
// Most votes first; ties go to the oldest suggestion.
for key in groups.keys {
    groups[key]?.sort { ($0.upvoteCount, $1.createdAt) > ($1.upvoteCount, $0.createdAt) }
}

let base = "https://github.com/\(repo)"
let stamp: String = {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.timeZone = TimeZone(identifier: "UTC")
    f.dateFormat = "yyyy-MM-dd HH:mm"
    return f.string(from: Date()) + " UTC"
}()

let body = """
# Scalefy Workspaces — Roadmap

What's being built, what's next and what people ask for most.
Suggestions come from the app (**Suggest an Improvement…** in the menu) and from
[Ideas](\(base)/discussions/categories/ideas).

**Vote:** open a suggestion and click ▲ (sign in to GitHub; one vote per account).
**Suggest:** [new idea](\(base)/discussions/new?category=ideas).

## 🚧 In progress
\(table(groups[.inProgress] ?? []))
## 🗓️ Planned
\(table(groups[.planned] ?? []))
## 💡 Most voted suggestions
\(table(groups[.suggested] ?? []))
## ✅ Done
\(table(Array((groups[.done] ?? []).prefix(30))))
<sub>Updated automatically from the discussions, sorted by votes. Last update: \(stamp).</sub>

"""

// Don't rewrite (and commit) when only the timestamp changed.
func withoutStamp(_ s: String) -> Substring {
    s.range(of: "Last update:", options: .backwards).map { s[..<$0.lowerBound] } ?? s[...]
}
let old = (try? String(contentsOf: output, encoding: .utf8)) ?? ""
if withoutStamp(old) == withoutStamp(body) {
    print("Roadmap unchanged")
} else {
    do { try body.write(to: output, atomically: true, encoding: .utf8) } catch { fail("Can't write \(output.path): \(error)") }
    print("Roadmap updated")
}
