# DataGhar

Search and chart spreadsheets on your own devices, with no server.

Status: milestones 1 (import) and 2 (search, editing, encryption) in progress. Reads `.xlsx`, `.xlsm`, `.xls` and `.csv` up to
20 MB, and updates a dataset from a newer copy of the file by its key column.

## Run

```sh
flutter pub get
dart run build_runner build
flutter run -d linux        # or an Android device, or -d chrome
flutter test
```

`web/sqlite3.wasm` comes from the
[sqlite3.dart releases](https://github.com/simolus3/sqlite3.dart/releases)
(3.9.3) and `web/drift_worker.js` from the
[drift releases](https://github.com/simolus3/drift/releases) (2.36.0). Update
them together with those packages.

Never commit real spreadsheets; `.gitignore` excludes them.

## License

Apache-2.0
