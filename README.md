<p align="center">
  <img src="assets/icon/icon.png" alt="DataGhar icon: a house holding a bar chart" width="128">
</p>

<h1 align="center">DataGhar</h1>

<p align="center">
  Search, edit and chart your spreadsheets on your own devices, with no server.
</p>

*Ghar* means "home" in Hindi: a home for your data. You pick a spreadsheet,
DataGhar keeps a copy on your device, and everything after that happens locally.

![A dashboard with a count tile, bar charts and a pie chart, using made-up data](docs/screenshots/dashboard.png)

## Status

DataGhar is in early development (`v0.0.1`). The single-device app works, and can send
data to another device. Keeping two devices in sync is not built yet.

- **Web app:** https://subhn23.github.io/dataghar/
- **Downloads:** [GitHub Releases](https://github.com/subhn23/dataghar/releases)

| Platform | State |
| --- | --- |
| Linux | Builds and runs |
| Web (WebAssembly) | Builds and runs ([live demo](https://subhn23.github.io/dataghar/)) |
| Android | Builds and runs |

## Features

**Import**

- `.xlsx`, `.xlsm`, `.xls` and `.csv` files, up to 20 MB.
- Every sheet is read. The first non-empty row gives the column names.
- Column types (text, code, number, date, yes/no) are detected, and you can
  correct them before importing.
- A **key column**, such as a vehicle number, identifies each row.

**Update from a newer file**

- Rows are matched by the key column: changed cells are updated and new rows
  added. Rows missing from the new file are kept.
- If the file would overwrite a value you edited in the app, you choose which to
  keep.
- A sheet without a key column is left unchanged.

**Search**

- Search all columns or only the ones you pick.
- Filter by the values in any column, combining several filters.
- Codes match whatever their spacing: `XX01AB0001` finds `XX01AB 0001`.
- Link two sheets on their key columns to see and search them together.
- Save a search as a named view.

**Edit**

- Select a row to edit it. Every change is recorded with its old value.
- The key column is fixed, because updates from a file depend on it.

**Dashboards**

- An **Overview** dashboard is auto-generated on import, and you can also
  **Auto-generate** or create custom dashboards anytime.
- Count/sum/average KPI tiles, bar charts (optionally split by a second
  column), pie charts and filtered tables.
- Reuse a dashboard's layout on another dataset with the same column names. Only
  the configuration is copied, never the data.

## Connecting & sending to another device

The **Connect** button on the home screen links two devices on the same Wi-Fi
network with WebRTC. No external server is involved:

1. **Nearby devices (Android & Linux):** Open **Connect** on both devices. They
   discover each other automatically on your Wi-Fi; tap a device and tap
   **Accept** on the other screen.
2. **QR + 4-digit PIN (including Web):** Tap **Show QR** on Android or Linux,
   then **Scan QR** on the other device (or browser) and enter the 4-digit PIN.
   *(A manual `DG1:` code fallback is also available.)*
3. Choose a dataset and send it. The other device must accept.

- **With data** sends the rows, edit history, saved views and dashboards. If the
  other device already has that dataset, it can replace it or keep its own.
- **Setup only** sends sheet and column names, saved views and dashboards, but no
  rows, search text or filter values. Add them to a dataset with the same column
  names, or to a new empty one. Names you typed, such as dashboard titles, are
  included.

The Android and web apps can scan QR codes with a camera. Linux has no camera
scanner, so use **Nearby devices**, **Show QR**, or paste a code there.

## Privacy and security

- There is no account, server, analytics or telemetry in DataGhar's own code.
- On Android, QR scanning uses Google's ML Kit, which may report usage
  statistics to Google. This is to be resolved before an Android release.
- On Linux and Android the database is encrypted with
  [SQLite3 Multiple Ciphers](https://github.com/utelle/SQLite3MultipleCiphers).
  A random 256-bit key is generated on first launch and kept in the system's
  secure storage (on Linux, a Secret Service keyring such as GNOME Keyring).
- **If that key is lost, the data cannot be recovered.** Keep your original
  spreadsheets.
- **The web version does not encrypt its data**, and a browser may clear it when
  space runs low. The save button on the home screen asks the browser to keep it.

## Using it

1. Choose **Import file** and pick a spreadsheet.
2. Check the column types and key column of each sheet, then **Import**.
3. Open the dataset to search, filter, link sheets or edit rows.
4. Open the dashboard icon to create a dashboard and add widgets.
5. Use the update icon when you have a newer copy of the file.

## Build from source

You need [Flutter](https://docs.flutter.dev/get-started/install) (developed with
3.50, Dart 3.14).

On Linux you also need the
[Flutter desktop requirements](https://docs.flutter.dev/platform-integration/linux/setup)
(clang, CMake, Ninja, GTK 3), the `libsecret` development package and a running
keyring.

```sh
git clone https://github.com/subhn23/dataghar.git
cd dataghar
flutter pub get
dart run build_runner build   # generates the freezed, drift and JSON code
flutter run -d linux          # or -d chrome, or an Android device
```

The first build downloads the SQLite library used for encryption.

Release builds:

```sh
flutter build linux --release
flutter build web --wasm --no-web-resources-cdn
```

`--no-web-resources-cdn` makes the web app serve its own engine files instead of
loading them from Google's servers.

### Linux launcher entry

To get DataGhar and its icon into your application menu, put the built
`dataghar` program on your `PATH` (keeping its `lib` and `data` folders beside
it), then:

```sh
install -Dm644 linux/packaging/org.dataghar.dataghar.desktop \
  ~/.local/share/applications/org.dataghar.dataghar.desktop
install -Dm644 linux/packaging/org.dataghar.dataghar.png \
  ~/.local/share/icons/hicolor/256x256/apps/org.dataghar.dataghar.png
```

## How it is built

| Part | Used for |
| --- | --- |
| [flutter_bloc](https://pub.dev/packages/flutter_bloc) | State |
| [freezed](https://pub.dev/packages/freezed) | Immutable models, events and states |
| [drift](https://pub.dev/packages/drift) | SQLite database, on all platforms |
| [excel_plus](https://pub.dev/packages/excel_plus), [csv_plus](https://pub.dev/packages/csv_plus) | Reading spreadsheets |
| [fl_chart](https://pub.dev/packages/fl_chart) | Pie charts |
| [flutter_webrtc](https://pub.dev/packages/flutter_webrtc) | The direct connection between devices |
| [qr_flutter](https://pub.dev/packages/qr_flutter), [mobile_scanner](https://pub.dev/packages/mobile_scanner) | Showing and scanning QR codes |
| [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage) | The database key |

```
lib/
  core/        normalization, ids, the logical clock
  data/        database, spreadsheet parsing, search and dashboard logic
  features/    import, datasets, search, dashboard screens and their state
```

Every workbook has different columns, so rows are stored generically: each row
keeps its original values as JSON, keyed by column id, plus a normalized copy
for searching. A change log, stamped with a hybrid logical clock, records every
added row and edited cell so that sync can be built on it later.

`web/sqlite3.wasm` comes from the
[sqlite3.dart releases](https://github.com/simolus3/sqlite3.dart/releases)
(3.9.3) and `web/drift_worker.js` from the
[drift releases](https://github.com/simolus3/drift/releases) (2.36.0). Update
them together with those packages. `web/zxing.min.js` is
[@zxing/library](https://github.com/zxing-js/library) 0.23.0 (Apache-2.0), served
with the app so that the scanner loads nothing from other sites.

The icons are drawn in `assets/icon/*.svg`. After changing them, run
`tool/make_icons.sh` (needs `rsvg-convert`).

## Roadmap

- [x] Import spreadsheets
- [x] Search, saved views and editing
- [x] Encrypted storage (Linux, Android)
- [x] Dashboards and templates
- [x] Connection trial over the local network (WebRTC)
- [ ] Bluetooth fallback, which needs an Android phone as one of the two devices
- [x] Send datasets or their setup to another device
- [ ] Sync between devices, with per-device view or edit permission
- [ ] Optional Google Drive backup, encrypted or not

Devices will only ever connect on the same network or over Bluetooth, never
through the internet. Google Drive backup will be the one optional feature that
needs it.

## Known limits

- Large files are slow and memory-hungry. In one desktop test, a 12.6 MB file
  with 140,000 rows took about 25 seconds to import and about 900 MB of memory.
- `.xlsb`, `.ods` and tab-separated files are not supported yet.

## Contributing

Issues and pull requests are welcome. Before opening a pull request, run:

```sh
dart format lib test
flutter analyze
flutter test
```

Never commit real spreadsheets or data. `.gitignore` excludes spreadsheet files,
and the tests generate their own made-up data.

## License

[Apache License 2.0](LICENSE)
