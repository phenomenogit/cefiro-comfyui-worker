FROM runpod/worker-comfyui:5.10.0-flux1-dev-fp8
# Stock image maps only 10 volume folders into ComfyUI; style_models is not
# among them, so StyleModelLoader always sees an empty list. Replace the
# baked extra_model_paths.yaml with a superset that keeps all 10 stock
# volume paths verbatim and adds style_models + diffusion_models.
# PuLID build (Dec 1, 2026): the same yaml also maps pulid, insightface,
# facexlib and text_encoders onto the volume, so the face-ID models live
# on the shelf instead of the worker's ephemeral disk.
COPY extra_model_paths.yaml /comfyui/extra_model_paths.yaml

# PuLID-Flux face-ID nodes (lldacing fork, pinned to the audited commit).
# Deps go into /opt/venv, the venv start.sh launches ComfyUI with.
# facenet-pytorch is imported at module top level, so it is required even
# though the house paints through the InsightFace loader.
RUN apt-get update && apt-get install -y build-essential \
    && git clone https://github.com/lldacing/ComfyUI_PuLID_Flux_ll.git /comfyui/custom_nodes/ComfyUI_PuLID_Flux_ll \
    && git -C /comfyui/custom_nodes/ComfyUI_PuLID_Flux_ll checkout 7c7362b806c2c0f4bde8742ada9e7cb05b44d249 \
    && /opt/venv/bin/pip install cython \
    && /opt/venv/bin/pip install -r /comfyui/custom_nodes/ComfyUI_PuLID_Flux_ll/requirements.txt \
    && /opt/venv/bin/pip install facenet-pytorch --no-deps \
    && apt-get clean -y && rm -rf /var/lib/apt/lists/*

# The PuLID nodes take the FIRST registered insightface/facexlib path,
# which is the container's own models dir. Symlink those two dirs onto
# the volume so the face models live on the shelf and survive cold starts.
RUN rm -rf /comfyui/models/insightface /comfyui/models/facexlib \
    && ln -s /runpod-volume/models/insightface /comfyui/models/insightface \
    && ln -s /runpod-volume/models/facexlib /comfyui/models/facexlib
