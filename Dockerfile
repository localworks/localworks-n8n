ARG UPSTREAM_TAG=2.49.7
FROM alpine:3.24 AS ffmpeg

RUN apk add --no-cache ffmpeg

FROM n8nio/n8n:${UPSTREAM_TAG}

# 公式イメージに apk はない。n8n のライブラリに影響しないよう、FFmpeg 専用のパスに配置する。
USER root
COPY --from=ffmpeg /usr/lib/ /opt/ffmpeg/lib/
COPY --from=ffmpeg /usr/bin/ffmpeg /usr/bin/ffprobe /opt/ffmpeg/bin/
RUN set -eux; \
    for program in ffmpeg ffprobe; do \
        printf '%s\n' '#!/bin/sh' \
            "LD_LIBRARY_PATH=/opt/ffmpeg/lib:/opt/ffmpeg/lib/pulseaudio exec /opt/ffmpeg/bin/$program \"\$@\"" \
            > "/usr/local/bin/$program"; \
        chmod +x "/usr/local/bin/$program"; \
    done
USER node
