# cefiro-comfyui-worker

Custom RunPod serverless worker image for Cefiro's Flux endpoint

(volt-comfyui). Identical to the stock runpod/worker- comfyui:5.10.0-flux1-dev-fp8 image except for one file: /comfyui/extra_model_paths.yaml is replaced with a superset that keeps all ten stock network-volume model paths and adds style_models (and diffusion_models), so ComfyUI's StyleModelLoader can see models/style_models/ on the attached volume. That is what FLUX Redux reference-photo workflows

need.

Built and pushed to GHCR by GitHub Actions on every push.
