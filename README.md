<p align="center">
  <img src="https://raw.githubusercontent.com/uranest/core/main/assets/logo.png" width="110" alt="Ura">
</p>

<h1 align="center">orm</h1>

<p align="center">
  Table models for <a href="https://github.com/uranest/ura">ura</a>. Schema, migrate, CRUD, joins, JSON.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/version-0.0.1-2F74E8" alt="version 0.0.1">
</p>

---

Table models for Ura. Sits on `@/db`. Schema, migrate, bound CRUD, joins, JSON in and out. Typed rows use `findAll` / `findById`. Request and response objects inherit `Orm::DTO` and implement `json()` / `text()`.

```ura
use "@/core"
use "@/orm"

fn main():
    db Orm = Orm::new(Db::Driver::SQLITE)
    match db.open("app.db"):
        case fail(why): io::fatal(why)
        case ok():
    io::out("orm ready\n")

    slot Orm::Table = Orm::Table::named("slots")
        .col("id", Orm::Col::serial().primary())
        .col("label", Orm::Col::text().need())
        .col("taken", Orm::Col::flag().fallback("0"))
    match db.add(&slot):
        case fail(why):
            io::err(why.chars())
            return
        case pending():
            io::err("orm: add pending\n")
            return
        case ok():
            io::out("table ready\n")

    match db.migrate():
        case fail(why):
            io::err(why.chars())
            return
        case pending():
            io::err("orm: migrate pending\n")
            return
        case ok():
            io::out("migrated\n")

    match slot.insert("label", "Mon 10:00", "taken", False):
        case fail(why):
            io::err(why.chars())
            return
        case pending():
            io::err("orm: insert pending\n")
            return
        case ok():
            io::out("inserted\n")

    match db.close():
        case fail(why):
            io::err(why.chars())
        case pending():
            io::err("orm: close pending\n")
        case ok():
            io::out("closed\n")
```

`Orm::Table::named(name).col(...)` chains columns in that order. `store.table(name)` returns a registered table. `table.count()` and `table.drop()` work on that table.

`.pointsTo(table, key)` marks a foreign key. `.with(table)` joins through that key. `.countOn(table, key, alias)` adds a correlated count. `.where(key, value)` and `.order(key)` chain into `.readAll<T>()` and `.readOne<T>(id, miss)`.

```ura
rows Array<Review> = match store.table("reviews")
    .with("users")
    .with("venues")
    .order("id")
    .readAll<Review>():
                     case fail(why):
                         io::err(why.chars())
                         return
                     case pending():
                         io::err("orm: read pending\n")
                         return
                     case ok(got):
                         got
```

## Typed rows

`findAll` and `findById` run a `Db::Query`, then call `T::fromRow` on each result. `readAll` and `readOne` do the same from a `Orm::Table`.

```ura
q Db::Query = {
    cmd: "select",
    table: "users",
    cols: ["id", "name"],
    order: "id"
}
rows Array<User> = match findAll<User>(q):
                   case fail(why):
                       io::err(why.chars())
                       return
                   case pending():
                       io::err("orm: read pending\n")
                       return
                   case ok(got):
                       got
```

## DTO

Incoming request bodies and outgoing responses inherit `Orm::DTO`. Override `json()`. `text()` encodes that JSON. `listText(rows)` writes a JSON array without building a list node.

```ura
struct UserDTO from Orm::DTO:
    id i32
    name String

    fn json() Json:
        node Json = Json::object()
        node.put("id", Json::num(self.id as i64))
        node.put("name", Json::text(self.name))
        return node

    pub fn fromJson(doc Json) UserDTO:
        return {
            id: doc.field("id").asNum() as i32,
            name: doc.field("name").asText()
        }
```

`fromDoc<UserDTO>(doc)` reads a parsed JSON object. `fromText<UserDTO>(body)` parses the body first. HTTP handlers can pass `req.json()` into `fromDoc`.

## Native library

orm has no C library of its own. It uses `@/db`, which uses `libsqlite3` and `libpq`.

```
make          # install sqlite and postgres C libraries if they are missing
make check
```

`ura install` installs the Ura package. The C library is installed by `make` in that package folder. If the C library is missing, the package prints the full folder path and the command to copy: `make -C` followed by that path.

## Used by

This library stays in [uranest](https://github.com/uranest). These apps use it:

- [Atelier](https://github.com/mohammedhrima/ura-booking) — Open studios, held sessions, and notes.

## Ura

- Compiler: [uranest/ura](https://github.com/uranest/ura)
- Site: [uranest.github.io/website](https://uranest.github.io/website)
- Repos: [github.com/uranest](https://github.com/uranest)
