---
name: boox-screenshot
description: Capture a fresh screenshot from Onyx BOOX via BooxDrop screen sharing. Use when Leon asks to see his BOOX screen or use the sketch, diagram, or notes currently on it as visual context.
---

# BOOX Screenshot

Use the BooxDrop screen-sharing address from the user if provided. Otherwise use `http://192.168.0.106:8086/`. Choose a temporary output path in a writable location and run the bundled Python 3 helper. It fetches one JPEG from `/mjpeg` and exits.

```bash
python3 ~/.agents/skills/boox-screenshot/scripts/capture-frame.py \
  http://192.168.0.106:8086/ /absolute/writable/path/boox-frame.jpg
```

Open the JPEG with the available image viewer and use it as visual context for the current request. Capture a fresh frame when asked to look again. Delete the temporary JPEG after inspection unless the user asks to keep it.

If the stream is unavailable or shows the wrong page, ask the user to reopen screen sharing, provide the current address, switch pages, or attach a screenshot.
