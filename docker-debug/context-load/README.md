# Context-load reproducer

This is a minimal reproducer for duplicated `load build context` vertices when
`docker buildx bake` solves multiple targets that share the same local context
but reference different context paths.

```dockerfile
FROM alpine AS app
RUN --mount=type=bind,source=app/cfg,target=/cfg cat /cfg

FROM alpine AS tools
RUN --mount=type=bind,source=tools/cfg,target=/cfg cat /cfg
```

```hcl
target "app"   { context = "."; target = "app" }
target "tools" { context = "."; target = "tools" }
group "default" { targets = ["app", "tools"] }
```

Run:

```bash
./run.sh
BUILDER=<name> ./run.sh
```

The script parses plain progress output and reports the number of distinct
`[target internal] load build context` vertices. More than one means the shared
local context still went through multiple filtered context-load vertices.
