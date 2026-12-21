# Anime video with ComfyUI (8 GB NVIDIA GPU, Windows)

`install.ps1` sets up [ComfyUI](https://github.com/Comfy-Org/ComfyUI) with two models that work as a pair:

1. **[Anima](https://huggingface.co/circlestone-labs/Anima)** draws the picture. It is an anime model that knows characters by name, with training data up to September 2025. Its license is **non-commercial**: read it before using results for anything paid.
2. **[Wan 2.2 5B](https://huggingface.co/Comfy-Org/Wan-2.2)** animates that picture. Video models are weak at naming anime characters, so the picture carries the character's look.

## Install

You need Windows 10 or 11, an NVIDIA GPU with its driver, and about 40 GB free. Open PowerShell from the Start menu and run:

```powershell
irm https://raw.githubusercontent.com/voracityz/voracityz-/claude/eager-goldberg-cb53wk/comfyui-anime/install.ps1 | iex
```

It downloads about 26 GB, checks every program and model file against a known checksum, and installs to `ComfyUI-Anime` in your user folder. If it is interrupted, run the same command again to continue.

## Make a video

1. Double-click **ComfyUI Anime** on the desktop. Keep the black window open; ComfyUI opens in your browser.
2. Press **W** and open **1 - Anime picture (Anima)**. Edit the prompt and press **Run**.
3. Right-click the picture you like and save it.
4. Press **W** and open **2 - Animate a picture (Wan 2.2)**. Upload the picture in **Load Image**, describe the *movement* in the positive prompt, and press **Run**.

Results are in `ComfyUI-Anime\ComfyUI_windows_portable\ComfyUI\output`.

## Tips

- Prompt characters with Danbooru-style tags, character then series: `1girl, frieren, sousou no frieren, ...`. For lesser-known characters, also describe hair, eyes and outfit.
- `turbo_mode` is on for speed. Turn it off for more varied pictures.
- Videos start at 960x544 and 49 frames (2 seconds). When that works, try `length` 121 (5 seconds) or 1280x704.
- Out of memory: lower `length` first, then the size (multiples of 32). Close games and browser tabs.

## Uninstall

Move anything you want to keep out of the `output` folder, then delete `ComfyUI-Anime` and the desktop shortcut.
