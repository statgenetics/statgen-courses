FROM scratch AS tutorials
ADD https://github.com/cumc/handson-tutorials.git#main:contents /

FROM debian:bookworm-slim
LABEL description="Transcriptome-wide association studies"
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates tini libgomp1 libgfortran5 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=mambaorg/micromamba:2.5.0 /bin/micromamba /usr/local/bin/
RUN MAMBA_EXTRACT_THREADS=1 micromamba create -y -p /opt/env --override-channels --strict-channel-priority \
        -c dnachun -c conda-forge -c bioconda \
        python=3.12 jupyterlab=4.2.7 bash_kernel \
        r-base=4.5 r-irkernel dnachun::r-susier=0.16.6 dnachun::r-mvsusier=0.3.0 \
        dnachun::r-pecotmr=0.10.1 dnachun::r-mr.mashr=0.3.44 r-glmnet r-quadprog r-qgg \
    && micromamba clean --all --yes
ENV PATH=/opt/env/bin:/usr/local/bin:$PATH PYTHONWARNINGS=ignore FONTCONFIG_FILE=/opt/env/etc/fonts/fonts.conf

WORKDIR /home/jupyter
RUN mkdir data output && chmod 777 /home/jupyter
COPY --from=tutorials /twas/twas_test.ipynb ./
COPY --from=tutorials /twas/LICENSE /usr/share/doc/twas/LICENSE
RUN sed -i 's|](\.\./|](https://github.com/cumc/handson-tutorials/blob/main/contents/|g' twas_test.ipynb \
    && jupyter nbconvert --clear-output --inplace *.ipynb

COPY <<'CSS' /root/.jupyter/custom/custom.css
.jp-Cell-outputArea { overflow-y: auto; max-height: 24em; }
CSS
COPY --chmod=755 <<'SH' /usr/local/bin/entrypoint.sh
#!/usr/bin/env bash
set -euo pipefail

PORT="${JUPYTER_PORT:-8888}"
TOKEN="${JUPYTER_TOKEN:-$(python -c 'import secrets; print(secrets.token_hex(24))')}"
LOG_FILE="/tmp/jupyterlab.log"

cat <<EOF

Jupyter Lab is ready. Open this URL in your browser:

  http://127.0.0.1:${PORT}/lab?token=${TOKEN}

Press Ctrl+C to stop the server.

EOF
exec jupyter lab --ip=0.0.0.0 --port="${PORT}" --no-browser --allow-root \
    --ServerApp.root_dir=/home/jupyter --ServerApp.token="${TOKEN}" \
    --IdentityProvider.token="${TOKEN}" --ServerApp.password="" \
    --ServerApp.shutdown_no_activity_timeout=300 \
    --ServerApp.log_level=CRITICAL --Application.log_level=CRITICAL \
    --LanguageServerManager.autodetect=False \
    --MappingKernelManager.default_kernel_name=ir --LabApp.custom_css=True \
    > "${LOG_FILE}" 2>&1
SH

EXPOSE 8888
ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["/usr/local/bin/entrypoint.sh"]
