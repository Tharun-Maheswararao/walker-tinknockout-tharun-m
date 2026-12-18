# Run 3: the title Enter fallback beat the focused button (found by test_menus.gd, 2026-12-17)

- **Observed:** test_menus "T Enter on Quit asks main to quit" failed, with 0 calls, while the focus check just before it printed `focus 'QuitButton', state 0`.
- **Trace (temporary prints, removed afterwards):** `pressed ResumeButton`, `pressed RestartButton` and `pressed TitleButton` appeared; no title-menu button was ever pressed. The earlier "Enter on Start fight starts the round" check had passed only through the old fallback.
- **Cause:** a `Button` fires on key **release**. `main._unhandled_input` still had the A2 fallback, "Enter in TITLE starts the round", which acts on the **press**. So the press started a fight and hid the menu before the release could press the focused button. With Quit focused, Enter started a fight.
- **Fix:** the fallback now acts only when no menu button has focus (`menus.focused() == ""`). Result: test_menus 30/0. On the way, a lambda `func(): quit_calls += 1` did not update the test's member, so the hook is now a method.
- **Who:** Claude found, traced and fixed it in Run 3.
