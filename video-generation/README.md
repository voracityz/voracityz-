# Local Colab notebook for video generation

`video_generation.ipynb` turns text prompts into short 480p videos with the open [Wan 2.1 1.3B](https://huggingface.co/Wan-AI/Wan2.1-T2V-1.3B-Diffusers) model. You use it in the Google Colab page while the work runs on your own GPU.

## What you need

- Linux, or Windows with WSL2 (run everything inside WSL2)
- An NVIDIA GPU with a working driver (`nvidia-smi` should list it). The Wan authors quote about 8 GB of VRAM for this model; more gives you headroom.
- Python 3.11 or newer with `venv`
- About 45 GB of free disk space: the model weights are a 29 GB download on first use, plus the Python packages

Macs and AMD GPUs are not supported by this notebook. Use a hosted Colab GPU instead.

## Run it locally

1. Start the server:

   ```bash
   git clone https://github.com/voracityz/voracityz-.git
   cd voracityz-/video-generation
   ./start_local_runtime.sh
   ```

   The first run installs the packages into `.venv`. When it is ready, copy the `http://localhost:8888/?token=...` URL it prints.

2. Go to <https://colab.research.google.com>, choose **File > Upload notebook**, and pick `video_generation.ipynb`.
3. Open the menu next to **Connect**, choose **Connect to a local runtime**, and paste the URL.
4. Run the cells in order. Videos are saved in `video-generation/outputs/`.

If port 8888 is taken, use `PORT=9999 ./start_local_runtime.sh`.

You can also skip Colab and open the printed URL in your browser to use the same notebook in Jupyter.

## Run it on a hosted Colab GPU

Upload the notebook to Colab, choose **Runtime > Change runtime type > GPU**, and run the cells. Set `DOWNLOAD = True` in the last cell to save the videos before the runtime ends.

## Security

Anyone with the token URL can run code on your computer, so do not share it. While connected, a notebook has access to your files: only run notebooks you trust. Press Ctrl+C in the terminal when you are done.

## Troubleshooting

| Problem | Try |
| --- | --- |
| Colab cannot connect | Check that the script is still running and the whole URL, token included, was pasted. If the browser asks for local network access, allow it; otherwise try Chrome. |
| "No NVIDIA GPU found" | Run `nvidia-smi` in the same terminal. If it fails, fix the driver first. |
| Out of memory | Lower `SECONDS`, then `WIDTH` and `HEIGHT`. Close other programs using the GPU, restart the runtime, and run again. |
| Blurry or odd results | Raise `STEPS` to 50, write a more detailed prompt, or change `SEED`. |
