# Mission Control API

The phone serves this API and the dashboard from the same address, `http://<phone>:8090`, while Mission Control is open.
`test/server/api_doc_test.dart` compares the two tables below with the code, so they cannot go stale.

It is plain HTTP on the local network. It is **not encrypted**: use it on networks you trust. The phone says the same before the first start.

## Connecting

1. `POST /api/v1/pair` returns an `id` and a six-digit `code`. The browser shows the code.
2. The phone shows the same code and asks: *Trust this browser*, *Allow once* or *Deny*. The request ends after 60 seconds.
3. `GET /api/v1/pair/<id>` answers with the state `pending`, `approved`, `denied` or `expired`. With `approved` it sets the cookie `apogee_session`
   (HttpOnly, SameSite=Strict). The phone stores only a hash of it.

Every other route needs the cookie. Without it the answer is `401 not_paired`, with no data and no counts.

## Rules for every request

- `Host` must be an address of the phone (or `localhost` on the same device), otherwise `421 wrong_host`. This stops DNS rebinding.
- Everything except `GET`, and the live connection, needs an `Origin` equal to that host, otherwise `403 wrong_origin`.
- Bodies are JSON objects of 2 MB at most. Commands and calendar files may have 6 MB, a backup 40 MB. Larger ones get `413 too_large`.
- Too many requests get `429 too_many`.
- Errors look like `{"error": {"code": "invalid", "message": "…", "field": "…"}}`. Internals are never sent.
- Days are `YYYY-MM-DD` and follow the start of day set on the phone. Instants are UTC epoch milliseconds, clock times are minutes from midnight.
- Private fields (notes, journal) and data from Apple Health are left out unless the phone allows them.

## Routes

All paths start with `/api/v1`.

| Method | Path | What it does |
|---|---|---|
| GET | `/hello` | Is this Apogee, and is this browser connected? Public |
| POST | `/pair` | Ask to be connected. Public |
| GET | `/pair/<id>` | Has the phone answered? Public |
| GET | `/live` | WebSocket with every change |
| DELETE | `/session` | Disconnect this browser for good |
| POST | `/stop` | End Mission Control, so the phone may be locked while a session on the laptop carries on alone |
| GET | `/bootstrap` | Everything the dashboard needs at the start |
| GET | `/state` | Day, settings (with the finished practices and the usual focus length), station, the running season, identities, sleep average |
| GET | `/entities/<type>` | All entries of one type |
| GET | `/entities/<type>/<id>` | One entry |
| POST | `/entities/<type>` | Create: `{data, id?, opId?}` |
| PATCH | `/entities/<type>/<id>` | Change: `{patch, revision, base?, opId?}` |
| DELETE | `/entities/<type>/<id>` | Move to the trash |
| GET | `/days` | Planned days with free time, `from` and `to`, 45 days at most |
| GET | `/goals` | Pace of every goal |
| GET | `/insights` | Measures per day, `from` and `to` |
| GET | `/insights/link` | Two measures `a` and `b` compared, with an honest "not enough days yet" |
| GET | `/review` | Numbers of a week or month, `from` and `to` |
| POST | `/autoplan` | Suggest times, changes nothing: `{from, to, taskIds?}` |
| POST | `/parse` | Read a quick-capture line: `{text}` |
| GET | `/ai/prompt` | The text to paste into an AI assistant |
| POST | `/ai/preview` | Check an AI plan, changes nothing: `{text}` |
| POST | `/rules/preview` | Trial run of a rule over 28 days, changes nothing |
| POST | `/calendar/preview` | Read an `.ics` file, changes nothing: `{text}` |
| POST | `/commands` | Run a command: `{name, args?, opId?}` |
| GET | `/export/backup` | Backup as JSON |
| GET | `/export/tasks` | Tasks as CSV |
| GET | `/export/habits` | Habits as CSV |
| GET | `/export/calendar` | The plan as `.ics`, `from` and `to` |
| POST | `/phone-requests` | Ask the phone to restore a backup or delete everything: `{kind, backup?}` |

## Commands

Every change is a command, also the ones made through `/entities`. A command runs completely or not at all.
Send your own `opId` (80 characters at most): sending the same one again returns the first result and changes nothing, so a retry is safe.

The answer holds `opId`, `value`, `label` (what happened, in words), `changes`, `events` (level up, goal reached and so on),
`undoable` and `replayed`. To undo, run the command `undo` with `{"opId": "…"}`.

| Area | Commands |
|---|---|
| Tasks and plan | `task.create`, `task.capture`, `task.paste`, `task.complete`, `task.drop`, `task.reopen`, `task.schedule`, `task.duplicate`, `task.status`, `task.focus`, `task.frog`, `task.prepare`, `task.stuck`, `plan.apply`, `calendar.import` |
| Goals | `goal.create`, `goal.status`, `milestone.set` |
| Habits | `habit.create`, `habit.update`, `habit.log`, `habit.skip`, `habit.clear`, `habit.archive` |
| Routines | `routine.save`, `routine.start`, `routine.pause`, `routine.resume`, `routine.extend`, `routine.next`, `routine.abandon` |
| Focus and work | `focus.start`, `focus.pause`, `focus.resume`, `focus.extend`, `focus.finish`, `focus.cancel`, `focus.sync`, `work.start`, `work.stop`, `work.log` |
| Screen time without measuring | `screen.manual` |
| Body and books | `sleep.plan`, `sleep.shift`, `sleep.stopShift`, `sleep.log`, `workout.log`, `book.create`, `book.status`, `reading.log` |
| Day and review | `learn.done`, `learn.offer`, `checkin.morning`, `checkin.evening`, `day.lowPower`, `review.save` |
| Seasons | `season.start`, `season.update`, `season.finish`, `season.end` |
| Game | `shop.buy`, `shop.equip`, `reward.save`, `reward.delete`, `station.arrange` |
| Rules and import | `rule.save`, `ai.import` |
| General | `entity.create`, `entity.update`, `entity.updateMany`, `entity.delete`, `entity.restore`, `settings.set`, `undo` |

Everything else answers `403`: those commands belong to the phone.

## Focus without the phone

`focus.sync` brings over a session that ran on the laptop while the phone was away:

```json
{"session": {"id": "…", "status": "done", "startedAt": 0, "endedAt": 0, "pausedMs": 0, "plannedMin": 25, "outcome": "done",
 "taskId": null, "intention": ""}, "revision": null, "changedAt": 0, "completeTask": false, "replace": []}
```

It describes how the session looks now, so sending it twice changes nothing. `status` is `running`, `paused` (with `pausedAt`), `done` or `abandoned`.
`revision` is the revision the laptop took over, or `null` for a session that began there. All times are in the clock of the phone.

- Changed on one side only: that side counts. Finished on both sides: the earlier finish counts, and it is paid once.
- Times in the future, older than 30 days or that do not fit together answer `400`.
- Another session at the same time answers `409` with its `id`. Send the ids that should make way in `replace`, or drop your own session.
- Minutes, task time, habits, XP, streak, altitude and quests go to the day on which the session began.

## Conflicts

`revision` is the revision you edited, `base` holds the old values of the fields you change. If somebody else changed *other* fields,
both changes are kept. If the *same* field differs, the answer is `409 conflict` with the current entry, and the person decides.

## Live connection

`/live` sends `{"t": "hello", "today", "now"}` first and then, for every change on the phone or another browser:

```json
{"t": "update", "opId": "…", "origin": "phone", "label": {"text": "Habit kept", "args": {}},
 "changes": [{"type": "habitLog", "id": "…", "data": {}}], "events": [], "today": "2026-01-31"}
```

`data` is `null` when an entry was removed. Send `{"t": "ping"}` to get `{"t": "pong"}`, and `{"t": "active"}` while somebody is working,
so Mission Control does not switch itself off. After a broken connection, load `/bootstrap` again. `{"t": "phoneRequest", "id", "state"}` reports what the person answered on the phone.
Before Mission Control ends it sends `{"t": "bye"}` and closes with `4000`. Close code `4001` means the phone removed this browser.
