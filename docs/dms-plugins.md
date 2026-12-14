# DMS plugins

`home/.config/dms/plugins.lock.json` pins every plugin to a commit and
is tracked; the clones under `plugins/` are gitignored. `make home` re-clones the
ones a machine is missing, and `plugin_settings.json` / `settings.json` enable them.

```bash
dms plugins install <id>   # or the DMS settings GUI; rewrites the lockfile
dms plugins update         # then commit the lockfile
```
