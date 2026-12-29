# Septum

[![BloodPkg](https://bloodpkg.org/badge/sxndmxn/septum.svg)](https://bloodpkg.org/pkg/sxndmxn/septum/)

Septum keeps the parts of a Blood project apart. You say which part may use which. Septum names the file and the line of each use that breaks a rule. Septum is a dependency checker. A *septum* is the wall between the two sides of a heart. It is written in Blood.

`blood lint` takes no rules of your own, and `blood check` lets a package call another one of its workspace that its `package.blood` does not list.

```sh
just install
```

You need Blood 0.0.25, Clang and `just`.

## Use it

```sh
septum start > septum.toml    # first rules, which allow what the code does now
septum check                  # name each break
septum draw > parts.svg       # a picture of the real links, with breaks in red
```

The picture leaves out an allowed link when other arrows already connect the two parts. Its title says how many. This is Septum itself:

<img src="art/septum.svg" alt="The six parts of Septum, and the packages that they use">

Each command takes a folder as its last word. Without one, it uses the current folder. Septum only reads a project. Blood itself can write its store in a `.blood` folder there.

A break looks like this:

```
web/page.blood:4: web may not use store: store.made
```

The status is 0 without breaks and 1 with breaks. It is 2 when Septum cannot tell, such as when the code does not compile.

## The rules

`septum.toml` is in the top folder of the project.

```toml
ignore = ["*_tests.blood"]

[parts]
page = ["web/"]
door = ["web/server.blood"]
store = ["store.blood"]

[outside]
database = ["bsqlite"]
network = ["http", "std.sys.Net"]

[may_use]
door = ["page", "store", "network"]
store = ["database"]
```

`parts` holds files, folders and patterns with `*`. When more than one place fits a file, the most exact one wins: a file before a folder, and a folder before a pattern. A file with code that is in no part is a break, so a new file cannot slip past the rules.

`outside` names packages and names of the library, down to one service such as `std.sys.Net`. Septum does not check other outside code.

`may_use` lists what each part may use. A part without a line may use no other part. `"*"` is everything.

`ignore` holds files that Septum does not check. Only a part with `"*"` may use an ignored file.

`accept` holds single uses that you looked at and allow, as `"FILE: NAME"`:

```toml
accept = ["web/page.blood: store.Box.open"]
```

A name or a place that fits nothing gives status 2, because such a rule protects nothing. An `accept` line does the same after its use is gone.

## Add it to a project

In the `check` recipe of the `justfile`, after `blood lint`:

```
septum check
```

In CI, build Septum before that recipe:

```sh
git clone --depth 1 --branch v0.1.0 https://github.com/sxndmxn/septum
cd septum && BLOOD_TOOLCHAIN_AUTO=1 blood build septum.main -o septum
```

Septum needs Blood 0.0.25 for this build. The second command downloads Blood if necessary. Septum then runs the `blood` version that your project uses. Septum supports projects on Blood 0.0.20, 0.0.23 and 0.0.25.

## How it knows

Septum asks the compiler: `blood map` lists the definitions, and `blood show --callers` lists what uses each one. So it also finds a method call that does not name its package. A large project takes about 5 seconds.

A break that ends with `(a method call)` can be wrong. For a call such as `x.len()`, the compiler sometimes cannot tell the type of `x`. Then it lists methods of that name on other types too. Look at the line, and put a wrong one in `accept`. The rules from `septum start` can hold such a link too.

It cannot see these uses:

1. A program that starts by name, an HTTP call to your own server, and WebAssembly that loads by address.
2. Access through a bundle. When a function needs a bundle that holds `std.sys.Net`, and only passes it on, Septum sees the bundle and not the network. Direct use of the network is always seen. To control the bundle too, name it, such as `std.sys.Host`.
3. A type that another part passes on. When `web` may use only `door`, and `door.row()` gives a `store.Row`, then `web` can read `door.row().n`. A method call on that value is seen.
4. A file that `package.blood` lists in `unloaded`.

Each line names the first use in a definition. The same definition can hold more.

## License

[MIT](LICENSE)
