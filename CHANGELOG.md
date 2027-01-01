# Changelog

Notable changes, newest first. The format follows [Keep a Changelog](https://keepachangelog.com/).

## 1.3.1 — 2027-01-01

The first website and Homebrew release since 1.2.4: it also brings everything in 1.3.0, which went only to the Mac App Store: the drivers built in, only signed code in the app, Help → Acknowledgements.

### Fixed
- **ClickHouse: a table name without its database means the database picked in the left
  panel**, as on MySQL and PostgreSQL. Statements went without one, so ClickHouse looked
  in `default` and `db.table` had to be typed. `USE db` picks a database there too; a
  database that doesn't exist is refused, as on MySQL. A connection saved without a
  database starts on the server's current one (`default`), not on the first by name.

### Added
- **Delete rows with ⌫ or the right-click menu** in the Content tab, as well as with −.
  Both ask first, saying how many rows go.

## 1.3.0 — Mac App Store only

### Changed
- **The MySQL, PostgreSQL and SQLite drivers are built into the app.** The first
  connection to each kind of server no longer downloads its driver (about 30 MB, from
  DuckDB's site): it needs no internet beyond the server, and doesn't wait.
- A query across servers that reads a file over https or from S3, or needs another
  DuckDB extension the app doesn't build in, fails naming the extension, where DuckDB
  used to download it.

### Security
- **Only signed code runs in the app.** The downloaded drivers were unsigned, so the app
  let macOS load unsigned code into it. It doesn't any more, and DuckDB can't install or
  load an extension on its own.

### Added
- **SequelBridge on the Mac App Store**: a second, sandboxed build, which the App Store
  updates. It asks once for your `~/.ssh` folder and once for each folder holding a SQLite
  file, and has no socket connections and no ssh-agent; the DMG and Homebrew build is as
  before.
- **Help → Acknowledgements**: the projects whose code is built into the app, with their
  licenses.

## 1.2.4 — 2026-10-22

### Added
- A Help menu, which was empty:
  - **SequelBridge Help** (⌘?): the guide
  - **How Queries Run**: where each statement runs, joins across servers, limits
  - **Keyboard Shortcuts**: Settings, on its Shortcuts tab
  - **Release Notes**: what changed in each version
  - **Report an Issue…**: GitHub's form for a bug or a feature request
  - **SequelBridge Website** and **SequelBridge on GitHub**
- The About window links the website and GitHub.

## 1.2.3 — 2026-10-21

### Fixed
- PostgreSQL, in a schema other than public picked in the left panel: inside a
  transaction begun in the Query tab, a statement that changed data ran in public, not
  in that schema, so it failed ("relation … does not exist") or changed public's table
  of the same name; and a read ran on a connection of its own, so it didn't see what the
  transaction had written. Both run in the transaction now, in the picked schema.
- PostgreSQL: a SET typed inside a transaction begun in the Query tab ran in DuckDB, not
  on the server: most failed ("unrecognized configuration parameter"), SET LOCAL was
  "not implemented", and SET timezone changed DuckDB's own time zone. SET LOCAL now runs
  in the transaction and ends with it; any other SET or RESET there is refused, saying to
  write SET LOCAL, since it would outlast the transaction on a connection the app reuses.

## 1.2.2 — 2026-10-21

### Fixed
- PostgreSQL: once the left panel had picked the public schema (it always does), every
  read in the Query tab ran in DuckDB, not on the server, so results could be wrong
  without an error: 7 / 2 gave 3.5, a regular expression matched nothing, arrays showed
  NULL, an enum its number, and PostgreSQL's own functions didn't exist. Reads run on the
  server now, and in another schema on the app's own client, with search_path set.
  Writes run as psql runs them, so VACUUM, CREATE INDEX CONCURRENTLY and CREATE DATABASE
  work and RETURNING shows its rows (inside a BEGIN typed in the Query tab, they still
  join that transaction). A function or DO body in $$ … $$ is no longer cut at its
  semicolons, #>> is no longer taken for a comment, and SET search_path TO x picks
  that schema, as USE does on MySQL. COPY … TO STDOUT shows its rows; COPY … FROM STDIN
  says to use Import CSV, where it waited for data that never came.
- SQLite: statements typed in the Query tab ran in DuckDB, so a table made there
  numbered nothing (INTEGER PRIMARY KEY gave NULL ids, and a duplicate id went in), and
  SQLite's functions (datetime, strftime), PRAGMA, INSERT OR REPLACE, upserts, RETURNING,
  triggers and WITHOUT ROWID failed. They run in SQLite itself now; a script runs in
  one go, as in the sqlite3 shell. A read using SQLite newer than the copy reads stream
  through (RIGHT JOIN, concat, string_agg) runs in macOS's own SQLite.
- ClickHouse: every INSERT … VALUES typed in the Query tab failed ("Cannot parse
  input"), as did DELETE and a query with its own FORMAT: the app added a FORMAT clause
  to every statement. It asks for its format another way now.
- MySQL: a CALL to a procedure that returns rows failed ("Commands out of sync"); a
  SELECT with two columns of one name, such as SELECT * over a join, failed ("duplicate
  column name"); a statement starting with a # comment failed. All three run.
- Import SQL file ran each statement on a connection of its own, so what a dump sets
  first was lost: a mysqldump file's FOREIGN_KEY_CHECKS=0 (a table that refers to one
  later in the file failed) and the settings it puts back at the end, a pg_dump file's
  check_function_bodies = off. A file runs on one connection now, as mysql and psql run
  it; pg_dump's own \restrict and \connect lines are left out.
- MySQL 8's WITH … UPDATE / DELETE runs on the server as typed.
- Saving a SQLite connection left an empty item in the login Keychain.
- Relations: Add Foreign Key asked for the column's name to be typed unless Structure
  had been opened first; it offers the table's columns now.
- Relations in a narrow window (as a 1024×768 screen opens it): the table was centered
  and cut off on both sides, and the foreign key's name didn't show at all. A table
  wider than its pane scrolls sideways now, from the left, as Structure's does.
- MySQL and MariaDB: legacy dates broke Content. A zero date (0000-00-00) showed as
  NULL, and a date with a zero month or day (2026-00-15) failed the whole page. Content
  now shows them as the server keeps them. In the Query tab such a read runs on the
  app's own client.
- A procedure, function, trigger or event with a BEGIN … END body, typed without a
  DELIMITER line as SHOW CREATE PROCEDURE gives it, was cut at its first semicolon; so
  was a SQLite trigger. Each is one statement now, as is MariaDB's BEGIN NOT ATOMIC
  block, whose rows show.
- A script's statements run on one connection when one sets what a later one reads:
  SET @d = …; SELECT … WHERE placed > @d counted nothing, without an error, and a
  temporary table, PREPARE/EXECUTE, LAST_INSERT_ID() or LOCK TABLES … UNLOCK TABLES
  vanished between statements. A SET run on its own says it lasts for its run.
- With two connections open, a write naming one of them ran in DuckDB rather than on
  that server, and an open read-only connection refused every write, also to a writable
  one. Only a write to the read-only connection is refused now.
- A query returning 'infinity' as a timestamp or date (PostgreSQL allows it) closed the
  app. A DECIMAL(10,2) showed 12345678.9 for 12345678.90; UUIDs were in capitals and
  whole numbers read 2026.0; a PostgreSQL read ending in a -- comment failed.
- Over SSH, picking another database on a MySQL connection logged in to SSH again:
  a password or one-time code was asked at every pick, and once more right after
  connecting when the connection had no database saved. The tunnel stays up now.
- With two connections open, a statement could read a table of the same name on the
  other connection: DuckDB's one default database was tracked per connection, and moved
  by the other connection, Test Connection or adding a server.
- The SSH login dialog's field didn't have the cursor: what was typed went nowhere, and
  Log In sent an empty password or code ("That didn't work").
- The app's own MySQL and PostgreSQL clients gave up on any statement over 10 seconds
  on an encrypted connection (every PostgreSQL one over TCP/IP or SSH); Cancel didn't
  stop them.
- In a workspace, + then New Connection… then Cancel connected every saved favorite not
  open yet, each SSH one asking to log in; a server added with + that failed to connect
  said nothing, and one that connected stayed open, its SSH tunnel running, after the
  next Connect from Home. A Connect that failed part-way left the connections before
  the failure open the same way.
- Test Connection used an id of its own, so a password saved during it in the Keychain
  belonged to no connection, and a saved password wasn't used by the test.
- The SSH login dialog had no field to type a one-time code in ("Enter PASSCODE:"):
  it shrank to nothing, and a password's or passphrase's to half the dialog. It is
  the dialog's width now, with the cursor in it.
- An SSH server whose key had changed (a rebuilt server, or another machine on its
  address) failed with ssh's warning banner and advice to check the host and username.
  It says now which server, the key it sent and where the old one is remembered, and
  **Forget the Old Key and Connect…** (on Home; **…and Test Again…** on the form) removes
  the old key once you confirm the new one, as `ssh-keygen -R` does, keeping a copy of
  the file. Nothing is sent to a server whose key changed.
- The SSH form said only a key could log in and that a blank SSH Key meant
  `~/.ssh/id_rsa`. With it blank, ssh uses your usual keys and ssh-agent, or a password.
- Home cut the reason a connection failed to the narrow space beside Connect ("…wasn't
  trusted, so Seque…"). It has a row of its own above the button now, in full.
- On MySQL, editing a cell, adding or deleting a row in Content, or editing a query
  result went through DuckDB, which first read the column list of every table in the
  database: on a database of thousands of tables the edit seemed to hang (16 s for
  3,275 tables on a local MariaDB 10.0, minutes over a network), and the Content tab
  loaded nothing meanwhile. It goes to the server as MySQL's own statement now, as
  Sequel Ace sends it, at once; a TINYINT(1) or BIT(1) the grid shows as true or false
  is written as 1 or 0 (sent as text, MariaDB stored true as 0 and MySQL 8 refused it).
- A Query-tab result couldn't be edited when two connections were open and the
  statement named no server ("isn't one table's rows"): it runs on the server picked
  in the left panel, and is edited there now.
- Editing a cell of a table made after connecting failed with "Catalog Error: Table …
  does not exist" until a reconnect: a table or schema made in the Query tab on
  PostgreSQL, or by another tool on MySQL or PostgreSQL. DuckDB's copy of the server's
  tables is read again after a statement, on Refresh, and when an edit or a picked
  database meets a table or schema it doesn't know. Found by the new PostgreSQL
  click-through tests.
- The Create Table sheet offered MySQL's storage engine and charset on PostgreSQL and
  SQLite, which ignore them; the Triggers tab showed "NULL" where a server keeps no
  definer or time.
- An SSH server's one-time code asked as "One-time password:" was taken for a password,
  so the login dialog offered to keep it in the Keychain and sent it again next time.
  It counts as a code now; ssh's own `user@host's password:` stays a password whatever
  the host is called.
- On a Mac with Apple Silicon, the app run once under Rosetta (or the other way round)
  left the other CPU's build of a scanner in its cache, and every later connect failed
  to load it. The cache keeps one build per CPU now.
- On PostgreSQL the left panel listed no tables: its picker lists the database's
  schemas, and picking one, `public` included right after connecting, tried to open a
  database of that name ("database "public" does not exist"). Picking a schema now lists
  its tables, and the connection stays on its database.
- On PostgreSQL, Routines failed ("duplicate column name coalesce"), and the Triggers tab
  showed a trigger's event as its timing and its table as its event, as it did on a
  SQLite file, where a trigger whose body inserts also read as an INSERT trigger. A
  trigger that fires on several events lists them all (INSERT OR UPDATE).
- On PostgreSQL the Explain button, and a typed `EXPLAIN` or `SHOW`, failed: DuckDB's
  passthrough nests every statement in a subquery, where PostgreSQL takes neither. They
  run on the app's own PostgreSQL client now, which logs in with SCRAM-SHA-256, MD5 or a
  password, uses SSL as libpq does, and on a read-only connection starts read-only.
- On MySQL, `SHOW CREATE TABLE`, `SHOW PROCESSLIST`, `SHOW GRANTS`, `SHOW WARNINGS`,
  `HELP`, `CHECK TABLE` and `CHECKSUM TABLE` typed in the Query tab failed ("Failed to
  fetch return types"): MySQL can't prepare them, and DuckDB's passthrough prepares every
  statement. They run on the app's own MySQL client, in the database picked.
- Read-only mode held only in the app's own write functions. Below them, a statement
  DuckDB ran still wrote to a read-only connection, as did an `EXPLAIN ANALYZE` of a
  `DELETE` (which runs it), a stored function a `SELECT` called, Kill on PostgreSQL, and
  a statement sent to ClickHouse. Now DuckDB attaches the connection read-only, the
  server's own session is read-only (ClickHouse's `readonly=2`, left alone for an account
  the server already holds read-only), and Kill is off for it.
- On a SQLite file, Create Table sent MySQL's DDL (backticks, `ENGINE=`), so it failed,
  and Structure refused every change. Both run in SQLite itself now, in SQLite's own
  SQL: Create Table makes the types you pick and a single integer key that numbers new
  rows (DuckDB, writing a SQLite schema, turns `DATE` into `VARCHAR` and an `INTEGER`
  key into `BIGINT`, which numbers nothing); Structure adds, renames and drops columns
  and indexes, and says why a type, NULL or default change can't be made. Triggers can
  be added and dropped there too. A change while another connection holds the file says
  the file is busy and what to do.
- On a MySQL connection with Use SSL, EXPLAIN, a table's own `CREATE TABLE` (Table Info,
  dumps) and Table Maintenance didn't work: they run on the app's own MySQL client,
  which couldn't use SSL. It switches to TLS after MySQL's greeting now, as MySQL asks,
  so all three work on SSL-only servers such as Amazon RDS or Azure. Like the rest of
  the app it encrypts without checking the certificate, and refuses a server without SSL.
- On MySQL 8.0 and 8.4, saving a change in Structure to a column whose default is
  `CURRENT_TIMESTAMP` (a `created_at` column) failed with a syntax error: MySQL 8 reports
  such a column's Extra as `DEFAULT_GENERATED`, which was copied into the `ALTER`. A
  generated column (VIRTUAL or STORED) can't be edited there any more, since its
  expression isn't shown and would be lost; and a text default ending in a bracket, such
  as `n/a (none)`, stays text. Found by testing against MariaDB 11.4 and MySQL 8.0, now
  part of every test run beside MariaDB 10.0 and MySQL 8.4.
- The Console didn't show the app's own reads (the tables, columns and keys behind the
  panels), though the README promised every statement. They're there now, marked as the
  app's, with All and Yours to show only what you ran; the Recent menu lists only what
  you typed.
- On MySQL, a Query-tab statement that returns no rows runs on the server as typed, as
  in Sequel Ace, and says how many rows it changed. DuckDB used to read it first: it
  refused MySQL's own syntax (`AUTO_INCREMENT`, `UNSIGNED`, `TINYINT(1)`, backticks,
  "double-quoted" strings, `ON DUPLICATE KEY UPDATE`, `REPLACE`, `INSERT IGNORE`,
  `MODIFY`, `AFTER`, `SET @x`, `DATE_FORMAT`, `CREATE INDEX`) and changed some of what
  it accepted: a `VARCHAR(40)` column was made `TEXT`. Inside a `BEGIN` typed in the
  Query tab, these statements wait for its `COMMIT` or `ROLLBACK`. `LOCK TABLES` and
  `SET autocommit` are refused, saying why: SequelBridge's statements don't share one
  server connection, so they would stay on a connection the app reuses.
- On PostgreSQL likewise: DuckDB refused `SERIAL`, `RETURNING`, `to_char`, `ALTER
  COLUMN … TYPE`, `COMMENT ON`, `GRANT`, `CREATE FUNCTION`, `DO` and `VACUUM`, dropped
  a `VARCHAR(40)` column's length, and divides integers as floats (`5 / 2` is 2.5 in
  DuckDB, 2 in PostgreSQL). Such statements run on the server as typed now; PostgreSQL
  reports no row count this way, so the run says Done. `SET` and `RESET` stay as they
  were.
- Keyboard shortcuts could act on the wrong table or connection: a button's shortcut
  kept the action from when it was first drawn. ⌘R in the Structure tab reloaded the
  first table opened there, under the name of the table on screen; ⇧⌘R and ⌃⌘R
  refreshed the first connection shown, not the one picked. Each table and connection
  gets its own panel now, and ⌘W closes the query tab you're on (it closed another).
- Picking another database left the table from the one before open: the Content tab
  kept its rows while reads and edits went to the newly picked database. Another
  database now closes it, as in Sequel Ace.
- The Structure tab could sit on "loading" on MariaDB, and on MySQL before 8. The
  Relations tab's foreign-key lookup made the server open every table in every database
  to answer for one table, and Structure waits behind it on the same connection. The
  lookup now reads that one table's constraints: on a test server with 3,051 tables it
  opens 1 table instead of 3,104, in about 1 ms instead of 260 ms.
- Picking another database at the top of the left panel could show no tables. Each
  pick detached the connection and attached it again on its own, so two picks close
  together interleaved: the second list failed and the connection was left on the
  first database. A database that couldn't be opened left no working connection. Now
  one switch runs at a time and the last pick wins; a database that can't be opened
  says why, with Try Again, and the connection stays on the one it had. The list says
  "Loading tables…" while it loads and "No tables in …" when there are none. Found by
  a tester coming from Sequel Pro and Sequel Ace.
- `USE other_db` in the Query tab picks that database at the top of the left panel, and
  the statements after it run there; before, the next statement went back to the picked
  database. CREATE, ALTER, DROP and RENAME refresh the table list, and creating or
  dropping a database refreshes the database list; dropping the picked database goes
  back to the connection's own. These are Sequel Ace's rules.
- With several servers open, a statement that names no server (`SHOW TABLES`,
  `SELECT * FROM orders`) runs on the one picked at the top of the left panel; before,
  it was refused. Explain follows the same rule.
- A connection whose database was dropped on the server failed every statement and
  couldn't switch to another database; it switches now.
- An SSH tunnel could only log in with a key file without a passphrase: ssh ran in
  BatchMode, so a server that asked for a password, a key's passphrase or a one-time
  code from an RSA token got no answer and the login failed. Each question now opens
  a dialog with the server's own words; Remember in Keychain saves a password or a
  passphrase (never a one-time code). Cancel on a password or a code stops the login
  at once; on a key's passphrase it skips that key, as ssh does. Reported by a tester
  who logs in with an RSA token.
- Several statements run at once on a MySQL or PostgreSQL connection, such as
  `SELECT 1; SELECT 2`, failed with a syntax error: a read went to the server as one
  prepared statement. Now each statement runs in turn, as in Sequel Ace; the first
  that fails stops the run and says which it was, and `DELIMITER` works for procedure
  bodies.
- Copy as SQL INSERT turned a text value that reads NULL into a real NULL.
- Highlighting: `--` inside a string greyed out the rest of it, `#` and `/* */`
  comments weren't marked, and a backticked name such as `from` showed as a keyword.

### Changed
- Deleting rows in the Content tab, dropping a foreign key or a trigger, and removing a
  favorite (with its saved password) ask first, as in Sequel Ace. Each went on one click.
- Connecting to an SSH server for the first time asks whether to trust it and shows its
  key's fingerprint, as ssh in Terminal and Sequel Ace do; its key was trusted unasked.
  A server you don't trust is neither connected to nor remembered.
- Settings' Shortcuts list and the guide's table list every key the app binds (they
  listed six); a test now checks both against the keys the buttons bind.
- The left panel's **+** sits at its top right, above the database menu's **…**, and a
  connection's engine badge (MY, PG, LITE, CH) stays on one line beside a long alias.
- From a screen-by-screen review in light and dark mode: Structure's Default and Extra
  cells stay on one line (`CURRENT_TIMESTAMP` wrapped mid-word), with the whole value in
  a tooltip; the left panel's table information calls a collation a collation and
  leaves out what the server doesn't record (it showed the word NULL); counts read
  "1 row", "1 of 1 table", "2 indexes"; Run Current matches Format and Explain beside
  it, and ⌘↵ moved into Run's tooltip; Content's refresh matches its neighbours; Go in
  the page options works (it stayed off); an empty field in the row sheet says what the
  server puts there (a default, NULL, its own number) or that a value is required; Home
  spells the app's name SequelBridge, as everywhere else.
- The connection tabs at the top of the left panel wrap onto more rows instead of
  scrolling sideways, so with several servers open none slides out of sight. A tab's
  tooltip shows the connection's name and the database picked on it.
- The table filter ignores spaces around what you type.
- ⌘1–⌘6 switch the main tabs as in Sequel Ace (Structure, Content, Relations, Triggers,
  Table Info, Query), and ⌘7–⌘9 open Routines, Server and Console.

### Added
- Updates: the app checks once a day for a new version (asking first) and installs it
  when you say so, from the project's GitHub releases (Sparkle); an update not signed
  with the project's key is refused. SequelBridge → Check for Updates… checks at once,
  Settings → Updates turns the daily check off. And `brew install --cask
  wadekarg/tap/sequelbridge`.
- When an SSH tunnel closes on its own (the Mac slept, the network dropped, the server
  restarted), the workspace says so and offers Reconnect. Statements on it failed naming
  only an internal port until the next Connect from Home.
- Table Maintenance on a table's right-click menu, as in Sequel Ace (MySQL): Analyze,
  Check, Optimize, Repair, Flush and Checksum, each showing the server's answer. A
  read-only connection offers only Check and Checksum, which leave the table as it is.
- Add Database… and Delete Database… in the database menu, as in Sequel Ace (MySQL):
  a new database takes the encoding and collation picked from the server's own lists,
  each starting at its default, and is picked; deleting one asks first, then goes back
  to the connection's own database.
- A cell of a foreign key's column leads to the row it points at, as in Sequel Ace: its
  right-click menu has Go to customers where id = 2, which opens that table's Content
  tab filtered to the row. Keys of several columns too.
- The Content tab's Filter picks a column, an operator (=, ≠, <, >, ≤, ≥, contains,
  doesn't contain, begins with, ends with, is in, between, is NULL, isn't NULL) and a
  value, as in Sequel Ace. A `%`, `_`, quote or backslash in the value is matched as
  itself. Type WHERE shows the rule as SQL, to adjust or replace by hand.
- In the Content tab, ⌘J jumps to a page and sets the rows a page shows (100 to 5,000,
  kept across launches); ⌘D duplicates the selected row in the row sheet, its
  auto-increment key left to the server. Both as in Sequel Ace.
- Refresh beside the database picker: ⇧⌘R re-reads the databases and tables, ⌃⌘R the
  tables, for changes made outside the app. ⌘R refreshes the Content and Structure tabs.
- Table Info shows the server's own `CREATE TABLE` on MySQL and ClickHouse, and the file's
  own on SQLite, foreign keys and options included. PostgreSQL keeps none, so it is rebuilt
  there and says so.
- Rename Table… and Duplicate Table… (with or without its rows) on a table's context menu,
  for MySQL and PostgreSQL.
- Run Current (⌘R, as in Sequel Ace) runs the statement under the cursor, or the
  selection; ⌥⌘R runs them all.
- In the editor: ⌘/ comments or uncomments the selected lines, ⌘] and ⌘[ indent and
  outdent them, and ⌘F opens the find bar.
- Open and save `.sql` files in the Query tab (⌘O, ⌘S, ⇧⌘S), and Import SQL file… in the
  database menu: the file's statements run in order, with progress and Stop, and the first
  that fails stops the import and says which. MySQL's `/*! … */` statements run; a
  pg_dump made without `--inserts` (its `COPY … FROM stdin`) is refused with that advice.
- A Sequel Ace checklist in the guide: each of its features, whether SequelBridge has it,
  and the test that proves it.

## 1.2.1 — 2026-10-19

### Fixed
- macOS 15: the left panel's connection tabs and its **+**, and the query tab bar's tabs
  and **+**, did nothing when clicked. Both strips are scroll views at the top of their
  pane; on macOS 15 a scroll view touching the window's top edge grows up under the
  toolbar, and its buttons draw in place but stop taking clicks. macOS 26 was not
  affected. Found by a tester on an Apple Silicon Mac, reproduced and verified on macOS
  15 by the new UI tests.
- macOS 15: a grid showing a NULL value could crash the app.
- A query tab takes a click anywhere on it, not only on its title.

### Added
- UI tests that click the workspace's tab strips and **+** buttons, run on GitHub's
  Apple Silicon machines with macOS 15 and 26 for every change.

## 1.2.0 — 2026-10-13

### Added
- Cross-server joins stream server to server: the smaller side's keys filter the bigger
  side on its own server, the server's own EXPLAIN decides between a key list and the
  whole table, and both sides stream through the join as they arrive. Works for
  `JOIN … ON` and the comma form, and for a SQLite file on one side.
- WHERE conditions a server can be trusted with are pushed to it; the statement is bound
  against the table shapes before any row is fetched.
- ClickHouse joins are planned like every other cross-server join (the ClickHouse side
  is copied, reduced to the other side's keys when it is the bigger one); `Enum8`/`Enum16`
  conditions are pushed.
- A statement naming only the ClickHouse server runs on its native client even when
  other servers are connected.
- Query-tab results can be edited: a double-click opens the value in a popup with Copy,
  Cancel, Edit and Save, and Save writes it when the result is one table's rows with
  that table's primary key in it (Sequel Ace's rule). Otherwise the popup says why.
- Results stream out of DuckDB as they are produced, into a compact columnar store; no
  row cap. A typed `EXPLAIN …` takes the Explain button's path on MySQL and PostgreSQL.
- A collapsible note above the editor explains how queries are written for the servers
  you have open.
- Demo and screenshot instances: `-SBConnectionsFile` (a fixture connection list with
  inline passwords) and `-SBSupportDir` (their own history and saved queries).
- The README and the guide (`guide/`), with screenshots regenerated by
  `scripts/capture-screenshots.sh` on synthetic data.

### Fixed
- Content-tab edits work in the cell, as in Sequel Ace: Return or a click elsewhere
  saves, Esc cancels. The text being typed was drawn white on the editor's white
  background, and a save the server refused failed silently while the cell kept the
  typed text; now the old value comes back with the server's message, and Edit Again
  or Discard. A cell that can't be edited says why.
- A cell edit, insert or delete on a connection marked read-only is refused; the
  Content tab's writes used a path without the read-only check.
- MySQL 8 and later: EXPLAIN works, table and database dumps keep the server's own
  `CREATE TABLE` with its foreign keys, and the join planner gets the server's row
  estimates again. The app's own MySQL client, which runs those statements, now logs in
  with `caching_sha2_password` (the MySQL 8 default) and follows a server's request to
  switch login methods; before, it spoke only `mysql_native_password`.
- **Use SSL** works. On MySQL the option was sent in a form DuckDB's driver doesn't
  read, so every connection with it ticked failed with "Connection query failed";
  PostgreSQL ignored it. It now makes both require an encrypted session.
- A failed connection says why, in the server's words (a wrong password, SSL required
  but not offered), instead of "Connection query failed". The drivers' messages carry
  the connection string with the password; the app removes both before showing or
  logging a message.
- The app's own MySQL client no longer waits forever when a server refuses the
  connection, or on a connection with Use SSL: it fails at once and says why.
- SSH connects to old servers that offer only the `ssh-rsa` host key type, which
  current macOS `ssh` refuses by default ("no matching host key type found").
- ClickHouse connections use their SSH tunnel; before, an SSH ClickHouse connection
  went straight to the server address. A ClickHouse socket, which cannot work over
  HTTP, is no longer offered.
- PostgreSQL connects over a Unix socket, given as the directory or the socket file.
- EXPLAIN works on MySQL connections over a Unix socket.
- A ClickHouse server reached by host name over plain HTTP connects; App Transport
  Security used to refuse it.
- SSH tunnels close when the app quits instead of running on in the background.
- A SQLite connection no longer needs a stored password to connect.
- PostgreSQL row estimates for tables never analyzed fall back to the live count, so
  the join planner picks the right side.
- Query time in the toolbar and the status bar come from one clock.
- A re-saved connection password persists even when the Keychain item cannot be updated.

### Changed
- Cancel is described honestly: it stops the app's work, not a statement a server is
  already running.

## 1.1.0 — 2026-10-07

- DuckDB upgraded from 1.1 to 1.5.6, linked statically from vendored libraries with a
  streaming result type and bulk column readers (see `vendor/DuckDB/README.md`).
- Server-side table metadata and statistics, faster on large schemas.
- Removed the ER diagram, schema diff, Content-tab paste-rows and column statistics to
  keep the app focused.
- Zero compiler warnings in the app and the tests; the full local suite green.
