# Shisho

## Before you add a library

By default, Shisho reorganizes a library when it scans it. It moves and renames
files into `[Author] Title` folders, and saves covers and metadata next to them.

If another app such as Plex reads the same folders, turn off **Organize file
structure during scans** when you create the library. Back up your files first
either way.

## Set up

1. If your books are on a NAS, fill in the network share options (see below).
2. Start the app. The first start takes longer while the image is built.
3. Select **Open web UI**, or go to `http://homeassistant.local:5173`.
4. Create the admin account, then add a library using one of these folders:

| Where your books are | Folder to enter in Shisho |
| --- | --- |
| A share from the **Network shares** option | `/mnt/<last part of the share path>` |
| Network storage added in Home Assistant | `/media/<name>` or `/share/<name>` |
| Home Assistant's own disk | `/media/...` or `/share/...` |

## Sidebar

To open Shisho from Home Assistant's sidebar, turn on **Show in sidebar** on the
app's page. Only Home Assistant admins see it there. You still sign in with your
Shisho account.

Copy links for e-readers, sharing, and invites from Shisho's own address, not
from the sidebar. Links copied from the sidebar point to Home Assistant and
don't work.

## Network shares

```yaml
networkdisks: //192.168.1.10/media/books, //192.168.1.10/media/audiobooks
cifsusername: me
cifspassword: secret
```

This gives you `/mnt/books` and `/mnt/audiobooks`. All shares use the same
username and password, and the last part of each path must be different. The
server has to support SMB 2.1 or newer.

If a share can't be mounted, the app stops and the reason is in its log.
Shisho removes books whose files are missing, so it must not start without them.
Turn on **Watchdog** to have Home Assistant try again, for example when the NAS
starts more slowly than Home Assistant after a power cut.

Files that another computer adds to a network share show up at the next
scheduled scan, which runs every hour.

## Data and backups

Shisho's database and plugins are in this app's folder under `/app_configs`.
Home Assistant backups include them, but not your books or Shisho's cache. The
app stops briefly while it is backed up so that the database is copied safely.

To change [other Shisho settings](https://www.shishobooks.com/docs/configuration),
put a `shisho.yaml` file in the same folder and restart the app.

## Remote access and e-readers

To reach Shisho without going through Home Assistant, forward an address to port
5173. Shisho has to be at the root of that address, such as
`https://books.example.com`, not `https://example.com/books`.

Kobo sync needs port 5173 to stay as it is, unless you use a reverse proxy.
