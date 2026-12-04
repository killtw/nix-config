# Scrypted

Open <https://localhost:10443/> after enabling `killtw.services.scrypted.enable`.

If the interface is unavailable, inspect the LaunchAgent and its error log:

```sh
launchctl print "gui/$(id -u)/app.scrypted.server"
tail ~/.scrypted/scrypted.error.log
```
