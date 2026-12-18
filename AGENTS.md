# AGENTS.md — Kingdoms: The Age of Crowns

See `.agent/rules/kingdoms_standards.md` for full design tokens, typography, z-index hierarchy, GDScript strict-typing rules, performance budgets, and mandatory QA/verification workflows.

## Quick Commands (Windows PowerShell 5.1 — always use `;`, never `&&`)
- **Import new classes:** `C:\Users\ntvvi\AppData\Local\A3Game\bin\godot4.cmd --headless --path c:\Users\ntvvi\Downloads\7King\godot_project --import`
- **Export Web:** `C:\Users\ntvvi\AppData\Local\A3Game\bin\godot4.cmd --headless --path c:\Users\ntvvi\Downloads\7King\godot_project --export-release "Web" c:\Users\ntvvi\Downloads\7King\build\web\index.html`
- **Export PC:** `C:\Users\ntvvi\AppData\Local\A3Game\bin\godot4.cmd --headless --path c:\Users\ntvvi\Downloads\7King\godot_project --export-release "Windows Desktop" c:\Users\ntvvi\Downloads\7King\build\7King_Mega.exe`
- **Deploy Live Web:** `git branch -D gh-pages 2>$null; git subtree split --prefix build/web -b gh-pages; git push -f origin gh-pages`
