# Mission Ready – build package

Mission Ready is a Power Apps follow-on to the *Mission Ready: From Chaos to Completion* PDC. It runs on SharePoint lists in your Team's site, with no premium licences.

| File | What it is | Sprint |
|---|---|---|
| `00-architecture.md` | Decisions, data model, permissions, licensing, delegation, risks | 0 |
| `01-sharepoint-build.md` | Click-by-click: channel, permission level, group, lists, indexes, privacy | 1 |
| `02-powerapps-build.md` | Click-by-click: app setup, paste formulas and screens, test, publish (**generated**) | 1 |
| `../powerapps/formulas/*.fx` | App.Formulas, App.OnStart, save patterns | 1 |
| `../powerapps/screens/*.pa.yaml` | Paste-ready screens | 1+ |
| `../email/*.docx` | Each sprint as **one Word file** to email to your work address | all |

**Maintainers:** `docs/02-powerapps-build.md` and the Word files are generated. Edit `tools/templates/` or the code files, then run `python3 tools/build.py` (needs pandoc and python-docx).
