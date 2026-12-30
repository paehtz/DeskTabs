# DeskTabs: what's new
<!-- One section "## x.y.z" per version with short points "- ...". Each point says what users can now do or what works better, and where to find it; the key phrase at the start in **bold**. DeskTabs shows the sections after an update (newest first, all skipped versions). -->

## 1.1.27
- **Find the Claude windows on this desktop:** Ctrl + Alt + Numpad 0 now opens the search window on the new *Claude on this desktop* tab. It lists all Claude windows on the current desktop and the screen each one is on. If your chats start with numbers, just type the number and press Enter; clicking a row works too. All chats are still on the *Claude chats* tab.
- **Chats go to the right desktop:** When sending chats off to their desktops, some could end up on the wrong one. Fixed.
- **Active chats in the centre:** When spreading fills several screens, chats that are running, waiting for you or recently used go to the main screen. The chats that have rested longest are stacked first, on the side screens.
- **A fixed place for chat 0:** A chat numbered 0 after its tag, for example “[Acme] 0. Overview”, always goes to the far left of the main screen when spreading. If the Claude main window is there, it goes to the first screen next to it.
- **Artifacts move along:** Undocked artifacts now move to their project's desktop when you send off, send or fetch chats. They only get a screen of their own if the chats still fit side by side.
- **Their own taskbar icons:** Undocked artifacts, browsers and documents of the Claude app now have their own icon, so you can tell them from chats in the taskbar.

## 1.1.26
- **Find windows and Claude chats:** Ctrl + Alt + Numpad Plus opens a search window with every open window on every desktop, with program icon, program and desktop. Type to filter; click the arrow ➜ or press Enter to go to the window, Ctrl + Enter brings it to the current desktop. A frame then blinks briefly around the window and its taskbar button, so you see at once which screen it is on. Also under *More settings* › *Find window*.
- **Find and open Claude chats:** With Claude app features on, Ctrl + Alt + Numpad 0 opens the same window on the *Claude chats* tab: all chats, most recently used first, with a colour icon, status dot, sidebar folder and the desktop where a chat is open. Filter by folder, by open chats or by chats waiting for you; click a column header to sort. Enter opens the chat, Ctrl + Enter as its own window without pushing another chat out of the main window. If a chat is already open, DeskTabs goes there. The bottom line shows a summary of its last step. The window remembers its size and position.
- **Main window stays when spreading:** If a Claude main window is in front when you spread chats over the screens, it stays maximised on its screen and the chats go to the other screens.
- **More room when spreading:** If not all chats fit side by side, DeskTabs first uses one more, narrower column on the side screens before stacking windows.
- **No accidental reload of the Claude app:** F5 reloads all windows of the Claude app, and they jump from their desktops to the main screen. DeskTabs now asks first. Can be turned off under *More settings*.
- **Logos on the active tab:** Logos with inner detail or their own tile that stand out too little from the filled active tab now sit unchanged on a light plate instead of a single-colour shape.
- **Evenly sized chats:** A widget embedded in a chat made DeskTabs think a side browser was open, and the chat got double width when arranging. Fixed.
- **Fewer false alarms:** DeskTabs is now built with AutoHotkey 2.0.33, which virus scanners flag less often.

## 1.1.25
- **Window zones by keyboard and dragging:** Ctrl + Alt + Numpad puts the active window into a zone of its screen, pressing the same key again steps to the next width. Drag a window with Ctrl + Alt held and DeskTabs shows the target zone and drops it there. Ctrl + Alt + PgDn minimises, Ctrl + Alt + PgUp brings it back. Set the zones per key under *More settings* › *Window zones*: click and edit steps, drag them between keys, and the window measures the values for you when you size it or another window (whole percent with Ctrl).
- **Survives Explorer restarts:** if Windows Explorer restarted (crash, Task Manager, some updates), DeskTabs froze and stopped responding, shortcuts included. Now the bar simply keeps running.
- **Windows land cleanly on their desktop:** if a program spreads its windows across desktops on start (such as Chrome restoring a session), some stayed visible on the current desktop. DeskTabs now puts them in place right away.
- **Open questions in orange:** if a Claude reply just ends with a question, without a dialog to click, the tab shows an orange instead of a red dot. Red stays for real dialogs such as permission prompts and choices. Scheduled task runs and archived chats no longer show a dot.
- **Which chat is waiting?** Hover over a tab with a Claude dot and the tooltip names the chats that are waiting for you or running there.
- **Claude status no longer gets stuck:** if a tab kept showing “running” although all chats there had finished, it now corrects itself within 15 seconds.

## 1.1.24
- **Bar at the Start button:** drag the bar along the taskbar to the right up to the Windows icon and it snaps in to the left of it, with a divider. It follows when programs come and go on the taskbar and never slides over the icons; when space gets tight, the tabs get more compact. Drag it away to free it again. Also under *More settings* › *Dock left of the Start button*.
- **Claude main windows on the default desktop:** when arranging and spreading there, the main windows of all Claude instances go maximised to the main screen and the chats side by side to the screens next to it. Ctrl + Alt + click on the ≡ grip arranges the default desktop that way right after sending the chats off.
- **No more standstill from hanging programs:** if a program stopped responding (most recently WhatsApp), DeskTabs could hang with it when switching desktops, shortcuts included. DeskTabs now leaves hanging windows alone.
- **No error window from the status plugin:** with very long Claude replies, the status plugin for Claude Code showed an error window. Fixed.
- **Moved chats disappear reliably:** if a chat sent to its desktop still showed here, DeskTabs now clears it away itself.

## 1.1.23
- **Claude status on the tab:** a round dot at the top right of a tab shows whether a Claude session is waiting for your decision (red, plus a red frame), has finished (yellow, until you visit the desktop) or is running (grey, pulsing). Sessions without a window of their own count for the default desktop; only with the Claude app features turned on.
- **Status plugin for Claude Code:** right-click the Claude tile › *Set up the status plugin for Claude Code*. With the plugin, Claude sessions report their state instantly themselves; if a reply ends with a question, the tab turns red.
- **Default desktop when spreading:** the main screen stays free for the Claude main window, the chats go to the side screens.
- **Taskbar hint now blue:** when an app on another desktop flashes, its tab shows a blue dot instead of an orange one, so it stands apart from the Claude signals.
- **Default desktop:** tab menu › *Set as default desktop* (without one, a desktop named “Standard” counts). When you remove a desktop its windows move there instead of to the neighbour, and when spreading Claude chats, chats without a matching desktop end up there.
- **Reopen closed desktops:** when you remove a desktop from its tab menu, DeskTabs remembers it. Under ≡ › *New desktop* you can reopen it later with one click, with its name, colour, icon, abbreviation and layouts, and it appears at its old position.
- **Calm desktop switching:** if the sliding screens bother you when switching with Ctrl+Win+Arrow, turn on “Ctrl+Win+Arrow switches without animation” under *More settings*. DeskTabs then jumps straight to the neighbouring desktop, while the other Windows animations stay on.
- **More room for Claude chats on the main screen:** when arranging (Alt + click on the Claude tile), a chat now gets a third of the width on the main screen too, instead of a quarter. Three chats fill the screen; only from four on do they get narrower. A chat with the side browser counts as two: next to a second chat it gets two thirds.
- **Side browser on the main screen:** if a Claude chat with its side browser open is there, the other chats get only the narrowest column when arranging (a fifth on 3440 px), the side browser gets all the rest.
- **Bring chats here:** Ctrl + Alt + click on the tab of the current desktop brings all chats with the desktop's project tag here from other desktops. Ctrl + Alt + click on another tab sends the matching chats of the current desktop there, Ctrl + Alt + click on the grip ≡ sends every chat of the current desktop to the desktop of its tag. Ideal after starting the Claude app, which opens all chats on one desktop. No window moves on its own.
- **Several project tags per desktop:** right-click the Claude tile › *Project tags of this desktop*. Separate several tags with commas, e.g. for a desktop with several private projects.
- **Close all chat windows:** right-click the Claude tile › *Close all chat windows*. Closes the undocked windows of every Claude instance on all desktops; only the main windows stay. The Claude app then no longer starts with a flood of old windows.
- **Spread with one click:** Ctrl + Shift + click on the Claude tile spreads all chats of the desktop across the screens, like *Spread across screens* in the menu.
- **Undocked panes stay in the background:** an undocked browser or files pane of the Claude app is no longer put into the columns like a chat when arranging or spreading; it is maximised and placed behind the other windows. When spreading, it gets a side screen of its own if the other screens still hold the chats, the right one first.
- **Spreading with the side browser:** *Spread across screens* gives a Claude chat with its side browser open a side screen to itself, the left one first. The other chats share the remaining screens.
- **Clearer name:** the Claude Code features are now called *Claude app features*, because they arrange the windows of the Claude desktop app for Windows, not Claude Code in a terminal. Your setting is kept.

## 1.1.22
- **Claude chats with the side browser:** a Claude chat with its side browser open gets twice the width when arranging (Alt + click on the Claude tile); alone on a side screen the full width, next to a second chat two thirds.
- **Context menus stay on top:** the coloured line above the taskbar and the bar covered open context menus, for instance from the notification area. Menus of all programs now stay above them.

## 1.1.21
- **Claude Code features (optional):** if you use many chats of the Claude app, turn them on under *More settings*. A Claude tile on every desktop brings all Claude chats to the front with one click. Alt + click on it arranges the chats of each screen neatly side by side, in your order; a chat dragged below another shares its column. Right-click a tab › *Spread across screens* spreads all chats by their number across all screens. A Claude chat can trigger this itself via `DeskTabs.exe /cmd`.
- **Time log stays on the right desktop:** when Windows reported a desktop switch late or wrongly, for instance right after waking up, the time log kept booking the old desktop until the next switch. DeskTabs now checks every second.
- **Shortcuts in the menus:** menus show, faintly at the edge, which click does the same (such as Ctrl + click, Alt + click). Ctrl + click on a layout tile now aligns all windows of the desktop flush, also on an empty slot. Ctrl + click on a tab now cycles between icon only, abbreviation and name, bundled in the tab menu under *Appearance*.
- **No jumps from foreign flashing:** when an app on another desktop wanted attention, Windows showed its button flashing on every desktop's taskbar, and clicking it switched desktops. DeskTabs now stops that flashing; the call stays as a dot on the tab (can be turned off under *More settings*).
- **Tiles after reordering:** after moving a desktop, its tile showed another desktop's layout and its menu did nothing. Fixed; the tile menu now shows its icons too.

## 1.1.20
- **Window layouts:** DeskTabs remembers windows that belong together as a named layout per desktop (≡ menu › *Save window layout…*). A tile next to the tabs brings them back to the front with one click, Shift + click saves the current state anew, Ctrl + click aligns windows you dragged roughly side by side flush to the pixel.
- **One click makes a tab compact:** **Ctrl + click** a tab to show it as an icon only, again to bring its name back. Handy for projects that rest for a while.

## 1.1.19
- **Windows stay normal:** after a desktop switch, windows could end up permanently “always on top”, so others could no longer be brought to the front. This no longer happens. If it happened to you, restarting the affected programs returns them to normal.

## 1.1.18
- **Timer instead of call:** “Start a call” becomes **Start timer** (right-click a tab or Ctrl + Win + T). It is for anything that belongs to one client but makes you switch desktops: a phone call while you look something up elsewhere, or work with tools on several desktops. All that time counts for the desktop you started it for. When you stop it, you can add a **note** such as “Call with Christian”; it shows in the time log and the time report. DeskTabs suggests your recent notes per desktop as bubbles: click one to use it, ✎ renames it (in earlier entries too, if you like), × removes it, and a right-click pins regular entries.
- **Faster desktop switching:** after a switch DeskTabs no longer waits for Windows before arranging windows and the bar. A click on a tab also no longer jumps back to the previous desktop when that desktop's last front window has meanwhile moved to another desktop.

## 1.1.17
- **Time report:** the menu now has **Time report…**. It shows in your browser how much time you spent on which desktop and sub-project. Browse day by day with the arrow keys, or pick a week, month, year or any range. Each day appears as a coloured timeline, plus hours per day, your typical working hours across the day, weekdays, all calls and the comparison with last week. Hide desktops you don't need, export any table as CSV straight into Excel, and use **Print / PDF** for a timesheet. Everything stays on your computer.
- **One click shows a window on all desktops:** **Shift + click ≡** shows the active window on every desktop, just that window, not the whole app. **Shift + click a tab** brings it back: from then on it shows only on that desktop, including the one you are on.

## 1.1.16
- **Each desktop keeps its windows in front:** windows shown on all desktops no longer push themselves to the front everywhere. When you return to a desktop, the windows you last worked with there are back in front, on all monitors, and the last one used has the focus. Turn it off under **More settings**.
- **Calls with a timer:** when a client calls, right-click their tab and choose **Start a call**, or press **Ctrl + Win + T**. A timer runs above the tab, and the time log assigns the whole call to that client, even while you look things up on other desktops. Click the timer to end it.
- **A more precise time log:** breaks are now rows of their own (no input, locked, sleep, DeskTabs off), stays across midnight are split, and every row carries a stable desktop ID. For testing you can pause the log under **More settings › Time log**.
- **Customise DeskTabs with AI:** the program folder now contains a guide for AI assistants such as Claude Code or Codex. Just tell your assistant what you want, say "give the desktop Acme a green colour", and it knows where to set it. Find it under **Help › Guide for AI assistants**.
- **Umlauts stay intact:** desktop names with accents or umlauts in the settings no longer get garbled, even after another program edited the file.
- **Smoother reordering:** even the first tab you drag after a start glides calmly into place.

## 1.1.15
- **Leaves nothing behind:** after a one-click update, DeskTabs removes the downloaded setup file again, so your disk stays tidy.

## 1.1.14
- **Catch up after a break:** if you skipped a few updates, this window lists what's new in every version you missed, one below the other. If it gets taller than your screen, just scroll with the mouse wheel.

## 1.1.13
- **One-click updates:** no need to look for new versions yourself any more. When one is out, a notice appears above the taskbar on the left. One click on **Update now** is all it takes: DeskTabs downloads the new version, checks it, installs it and restarts. Your desktops, colours, icons and time logs stay as they are.
- **Always know what's new:** after every update this window shows what you can do now. Open it again any time under **Help → New in this version**.
- **Rather decide yourself?** Turn the update notice off under **More settings**.

## 1.1.12
- **Keep several projects apart on one desktop:** if you work on several small projects on one desktop, say for different clients, add **sub-projects** to it: **Alt + click** the tab. The active one shows in small type under the desktop name, and the **time log** records it in its own column, so you can see later exactly how much time went into which project.
- **Switch sub-projects quickly:** a **click on the active tab** opens a small picker right above it.
- **No more accidental Task View:** clicking the active tab no longer opens Windows Task View. If you want it back, set `ClickActiveTaskView = 1` in settings.ini.
- **Menus like Windows 11:** light, calm and with clear icons.
- **More reliable:** the bar stays visible when you open the Start menu, reordering by dragging can no longer get stuck, and switching no longer flickers.
