# orm

Table models for Ura. Sits on `@/db`. Schema, migrate, bound CRUD, joins, JSON in and out.

```ura
use "@/core"
use "@/orm"

fn main():
    db Orm = Orm::new(Driver::SQLITE)
    match db.connect("app.db"):
        case fail(why):
            io::err(why.chars())
            return
        case pending():
            io::err("orm: connect pending\n")
            return
        case ok():
            io::out("orm ready\n")

    slot Table
    slot.tableName = "slots"
    slot.col("id", Col::serial().primary())
    slot.col("label", Col::text().need())
    slot.col("taken", Col::flag().fallback("0"))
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

## Examples

This is a reusable library. It stays in [uranest](https://github.com/uranest).
Apps and demos that use it live on [mohammedhrima](https://github.com/mohammedhrima).
