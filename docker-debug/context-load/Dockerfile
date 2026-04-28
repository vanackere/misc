FROM alpine AS app
RUN --mount=type=bind,source=app/cfg,target=/cfg cat /cfg

FROM alpine AS tools
RUN --mount=type=bind,source=tools/cfg,target=/cfg cat /cfg
