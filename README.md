# odin-swift

The Swift library for [Odin](https://odin.iraven.io), the back end for AI agents: sign-in, model calls, traces and each user's own data. For iOS and macOS apps.

- **Sign-in** in the browser of the system or on your own screens, with the session in the Keychain.
- **Data**: files with versions, SQL tables and vector collections in each user's own space.
- **Model calls** through Odin's gateway, whole or as a stream.
- **Traces** of your code, joined to the model calls it makes.
- **Every route** of Odin as a typed function.

It runs on iOS 17 and macOS 14 or later and needs nothing besides the system.

## Install

You need Swift 6 and the address of an Odin installation, version 0.7.0 or later for all that is here. The code of Odin itself is in [iRavenIO/odin](https://github.com/iRavenIO/odin) and the repositories beside it. [Install](https://odin.iraven.io/docs/install/) says how to install it. [odin.iraven.io](https://odin.iraven.io) says what works. In `Package.swift`:

```swift
dependencies: [.package(url: "https://github.com/iRavenIO/odin-swift.git", exact: "0.7.0")],
targets: [.target(name: "MyApp", dependencies: [.product(name: "Odin", package: "odin-swift")])]
```

In Xcode: File, Add Package Dependencies, and the same address.

A version of the library has the number of the Odin release whose routes it knows. Below 1.0 a new version may change names, so pin an exact one.

## State

| Part | State |
|---|---|
| Sign-in, files, tables, collections, model calls, documents | Works; the tests run against servers on the same machine |
| Memory and search of a space | Typed functions only: `MuninnRaw.rememberSpaceMemory`, `recallSpaceMemory`, `searchSpace` |
| Traces | The code is here; [no app can send them yet](#traces) |
| Work without a network | Not built |

## Use

```swift
import Odin

let odin = try OdinClient(
    baseURL: URL(string: "https://odin.example.com")!,
    clientId: "cli_...",
    redirectURL: URL(string: "com.example.app:/callback"),
    scopes: ["huginn.call"])

try await odin.auth.ready()                       // once, when the app starts
if odin.auth.user == nil { try await odin.auth.signIn() }
let models = try await HuginnRaw.listUsableModels(over: odin.http)
```

- The redirect is an own scheme with a dot and one slash, or an https address, exactly as registered with the client.
- The session is kept in the Keychain of this device, readable while it is unlocked. On macOS the app needs a keychain access group for that, which its provisioning profile grants; a Developer ID alone is not enough, and then a sign-in fails with the reason `store_unavailable`. Give another `tokenStore` to keep the session elsewhere.
- The library takes no key, because an app on a device cannot keep one.
- A failure is an `OdinError` with `code`, `status`, `requestId` and, without a whole answer, `reason`.
- A call has 60 seconds in all; `try odin.withTimeout(.seconds(300))` gives the same client with another limit.
- A call stays with the user who was signed in when it began. When they sign out meanwhile, it ends with the code `invalid_grant` and is not sent again, not as the next user either.
- An answer counts as whole only when its end is known. A stream that breaks off throws the reason `incomplete` after its last piece. A stream that ends without a sign that it was all throws `end_unknown`. Over HTTP/1.1 this happens to the live view of Saga, to a provider's own stream without a last event, and to bytes without a length that are not gzip.
- An app and its extension, or two copies of an app, may share one Keychain item. When one signs the user out or signs somebody in, the session of the other ends and its `user` becomes nil. It never becomes the other user before a sign-in or a new start.
- JSON with more than 64 objects and lists inside each other is refused with the reason `unexpected_answer`.
- An app with its own screens uses `odin.auth.signInDirectly()`. When its `finish()` fails because a step is missing, after too many calls, or without a network, call it again within ten minutes of the start.
- `ways.providers` names the outside providers, such as Apple. Their sign-in begins with `odin.auth.signIn(provider:)`: the browser of the system opens and goes to the provider at once. It needs Odin 0.5.3; an older one shows its own sign-in page. At the step `newPassword`, somebody else set the password that the user gave; `newPassword(_:)` takes an own one. It needs Odin 0.7.0. At the step `verifyEmail`, `refresh()` tells when the address was proved, also in another browser.

## An app with its own screens

The owner of the installation marks the client as the installation's own app and gives it its scopes, such as `muninn.user`. Then nobody sees a page of consent, and `signInDirectly()` gives the scopes of the client. The `scopes` of `OdinClient` count for `signIn()` alone. A person who is new gets an account with their first code, if the installation has open registration.

This is a whole sign-in with a code by mail. `askForCode` is a screen of your app.

```swift
func signInWithCode(_ email: String) async throws -> User {
    let signIn = try await odin.auth.signInDirectly()
    try await signIn.sendCode(to: email)
    var step = try await signIn.code(try await askForCode())
    if step == .secondFactor { step = try await signIn.secondFactor(try await askForCode()) }
    guard step == .ready else { throw SignInStopped() }     // an error of your app
    return try await signIn.finish()
}

let user = try await signInWithCode("ada@example.com")
let shared = try await odin.space("spc_...").files.read("data/list.json")      // shared spaces: reading only
try await odin.space().files.write("notes/first.md", "Hello", base: 0)         // the user's own space
```

`deleteAccount()` deletes the account for good, and then forgets the session on the device. The installation asks for a sign-in that is not older than ten minutes:

```swift
do {
    try await odin.auth.deleteAccount()
} catch let error as OdinError where error.reason == .signInAgain {
    // Nothing is deleted yet. Another person may have signed in: never delete their account.
    guard try await signInWithCode(email).id == user.id else { return }
    try await odin.auth.deleteAccount()
}
```

- An error with the code `invalid_grant` means that the session has ended and the device has forgotten it: the account is deleted and the answer was lost, or something else ended the session.
- After any other error the user is still signed in, and the account may still be there. To call it again is safe.
- The owner of the installation cannot be deleted. An app that is not marked is refused. Both errors have the code `forbidden`.

## Data

Each user has a space with files, tables and collections. `odin.space()` is that of the signed-in user, and `try odin.space("spc_...")` one that several share. The app asks for the scope `muninn.user` in `scopes`, and an admin allows it for the client.

```swift
let space = odin.space()

let note = try await space.files.read("notes/today.md")
try await space.files.write("notes/today.md", note.text + "\n- milk", base: note.version.number)
try await space.files.update("notes/today.md") { $0 + "\n- bread" }      // read, change, write; again on a conflict

let meds = space.table("health/records.db")
let rows = try await meds.query("select name from meds where active = ?", [1])
try await meds.exec(base: rows.version, [SQLStatement("insert into meds (name) values (?)", ["aspirin"])])

let docs = space.collection("docs")
try await docs.upsert([CollectionItem(id: "a", vector: vector, text: "The text", tags: ["year": 2026])])
let hits = try await docs.query(vector, k: 5, filter: ["year": 2026])

for try await commit in space.changes(after: last) { last = commit.number }
```

- `base` is the version that a write builds on, and 0 for a new file. When the file has another one by now, the error has the code `version_conflict`, and nothing is written. The function of `update` may run up to six times.
- `files.upload(_:from:base:)`, `files.download(_:to:)` and `space.export(to:)` move large files piece by piece. The upload has the time limit of the client for all of it: use `odin.withTimeout(...)`. For a download the limit is the longest silence.
- A download takes its place only when it is whole and agrees with its checksum. Until then, and after a failure, what was there stays. A folder or a link in that place is refused. A failure of the disk is a `POSIXError`.
- An answer before a large upload was sent whole: an error is the answer, and a success is not (`incomplete`). Read the file again to see what the installation has.
- A write without a `mediaType` leaves the type that the file has.
- An upload of a file that is gone or cannot be read fails at once with a `POSIXError`, and nothing is sent.
- Give values to SQL as `params`, never as a part of the text. A number without a fraction arrives as a whole number: write `cast(? as real)` where SQL has to divide it.
- `query` of a table or a collection is not sent again by itself after a lost connection.
- `changes` waits out a lost connection. When it ends with the code `changes_gone`, list the files again and begin from there.

Known limits:

- Keep a file in place, as it is, until its upload has ended. When it goes in the instant after the last look, the system sends an empty file, and the installation may store it as the newest version. The error is `incomplete`, and the older version is still there.
- A download or an export that ends with the app, as in a crash, leaves a file `.odin-...` in the folder. Delete it.
- An export that comes with a length is kept when the length is right. Its gzip checksum is not looked at.
- An early success is seen only when the request does not fit into the buffers of the system. 300,000 bytes can still fit.
- A `SpaceCollection` that you keep follows the id of the collection, not its path.
- Nothing here has run over HTTP/2 yet. There the count of the bytes sent, which decides whether a write was whole, is not proven.

## A document of the installation

An installation can hold a document for every signed-in user, such as the rules of a company (from Odin 0.6.0):

```swift
switch try await odin.document("example.policy", since: lastVersion) {
case .content(let data, _, let version): apply(data, version)   // the bytes agree with their SHA-384
case .unchanged: break
case .empty, .unknown: removeRules()                            // the only two that say that there are none
}
```

After an error keep what was read before: it says nothing about the document. A version never falls, so refuse a lower one than you have. In an app that is not the platform's own, the owner has to mark the client as own.

## Traces

**No app can send traces yet.** The installation takes them from callers with the scope `saga.ingest`, and Heimdall gives that scope to the keys of servers alone, not to an app that signs users in.

- What works today: your code runs unchanged inside the blocks, model calls carry the ids of the trace, and `capture: .facts` keeps their content out of the gateway.
- What waits: the blocks and scores themselves. They are refused, dropped and counted under the reason `forbidden`. Nobody is signed out by that, and your app gets no error. Only `odin.score(...)`, which you call for its answer, throws it.

```swift
let answer = try await odin.trace("answer", session: chat.id, input: question) { t in
    let found = try await t.span("search", kind: .retrieval) { _ in try await search(question) }
    let answer = try await HuginnRaw.createChatCompletion(over: odin.http, body: ask(question, found))  // joined by itself
    t.score("sources", .number(Double(found.count)))
    return answer
}
```

A block records its time, its result and its failure, and gives back what your function returns or throws. Nothing on the way to the installation slows or fails your code.

**Sending.** Blocks are sent in the background, every 2 seconds or 50 at a time.

- At most 2000 blocks and scores and 16 MiB wait. What does not fit is dropped and counted: `odin.traceStats` has the numbers and the reasons. The log has them too, at most once a minute.
- `await odin.flush()` waits for what has ended so far, at most 10 seconds unless told otherwise. False means that something is still waiting.
- Call it before `odin.auth.signOut()`. Signing out drops what waits, because nothing of one user is sent as another.
- Call it at the end of a command-line tool. Nothing else sends the rest there.
- When an iOS app leaves the screen, the library asks the system for time and sends for at most 5 seconds. The system may give less. When a macOS app quits, all that waits is sent at once, scores too, and the end of the app waits for that at most 2 seconds. An app that is killed or crashes loses what waits.
- A batch is sent again like any other call: at most twice, after a lost connection, after `502`, `503` and `504`, and after a `429` that names a wait of at most 10 seconds. Otherwise it is dropped and counted.

**Which block is the parent.**

| Where the code runs | `odin.span` | `t.span` |
|---|---|---|
| in the block, in `async let`, a task group or `Task { }` | below the block | below `t` |
| in `Task.detached`, on a queue of Dispatch, in a callback | a new trace | below `t` |
| after the block has ended | a new trace | below `t` |

- A model call through `odin.http` joins the block that runs. For a request that you send yourself, add `t.headers` to it.
- A block that returns an `EventStream` or a `ByteStream` ends when the stream does: read, broken, closed or let go. When nobody reads for 60 seconds, the block ends with the meta `unfinished`. Read any other sequence inside the block.
- A block whose task was cancelled has the meta `cancelled`, and is not a failure.
- `trace` and `span` without `await` need iOS 18 or macOS 15. On iOS 17 and macOS 14 the system could stop an app that uses them in a task group. Use the form with `await` there.
- The function that you give to the form with `await` cannot use an `inout` value, such as the group of a `withTaskGroup` around it. Open the group inside the block, or the block inside the task.

**Content.** Inputs, outputs and comments of scores are content. They are sent only when you give them.

- `OdinClient(capture: .facts)` sends none, and asks the model gateway to keep none. Nothing takes that back.
- `odin.trace(..., capture: .facts)` does the same for all that runs inside the block. It does not reach a detached task, a queue of Dispatch or a callback, except through `t`. Inside it, the `t` of a block around it records no content either.
- Names, `session`, `tags` and `meta` are always sent. Put no content there. Of an error only its type is sent.
- A value whose name is that of a secret, such as `password`, `token` or `authorization`, is `[hidden]`. So is a value beside such a name: in `["name": "API_KEY", "value": ...]`, in a list after `"--password"`, and in a list behind `"Authorization: "` or `"--password="` in the same text. Any other secret inside a text is not found.
- Texts, numbers, dates, lists, dictionaries and `JSONValue` are recorded. Any other type shows as its name, so none of your code runs. To record your own type, give a dictionary or a `JSONValue`.

## Development

| Command | What it does |
|---|---|
| `swift test` | runs the tests, against servers on the loopback address |
| `swift Scripts/gen.swift` | writes the raw layer and its test calls from `api/` |
| `swift Scripts/gen.swift --check` | fails when they do not match `api/` |

The tests need macOS and Xcode 26 or later. GitHub runs them for each pull request. A tag such as `0.7.0` runs them again and makes the release.

A change is welcome as a pull request with a test that fails without it. Report a security problem in private, under Security, Report a vulnerability.

## Licence

Apache License 2.0. See [LICENSE](LICENSE). Odin is made by [iRaven](https://iraven.io).
