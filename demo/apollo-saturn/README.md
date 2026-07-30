# Apollo SoC and Saturn Board Demo

This browser-only demo models the Apollo ADAS SoC blocks and the Saturn
baseboard. It does not build or run Zephyr or Renode.

- `components-specification.json` defines the Apollo SoC subgraph, its internal
  blocks, Saturn components, interfaces, directions, and displayed capabilities.
- `saturn-board-overview.json` shows one Apollo SoC node on the Saturn board and
  stores the eight internal blocks in an editable nested graph.

Right-click the `Apollo SoC` node and select **Edit Subgraph** to enter the SoC
view. Use **Return from subgraph editor** in the top toolbar to return to the
Saturn board.

All downloaded tools stay in `./workspace`, and generated static files go to
`./build`.

## Prerequisites

Install Git, Python 3.9 or newer with `venv`, and Node.js. The checked-in
`.nvmrc` selects the validated Node.js release:

```bash
nvm install
nvm use
```

## Clone and Build

On a new PC, clone the `custom` branch and run the browser-only build:

```bash
git clone --branch custom \
  git@github.com:cometzero/visual-system-designer-app.git
cd visual-system-designer-app
nvm install
nvm use
./tools/build_apollo_saturn_demo.sh
```

Use the HTTPS clone URL if GitHub SSH access is not configured:

```bash
git clone --branch custom \
  https://github.com/cometzero/visual-system-designer-app.git
```

The script creates an isolated environment under `./workspace/apollo-saturn`,
installs the commit-pinned Pipeline Manager, checks out the commit-pinned visual
resources, validates both JSON files, and creates `./build`. Run the same script
after changing the graph. The first build downloads dependencies and can report
upstream npm audit or bundle-size warnings; success ends with
`Built Apollo Saturn demo`.

## Serve on the Local Network

```bash
python3 -m http.server 8000 \
  --bind 0.0.0.0 \
  --directory ./build
```

Find the Linux host address with `hostname -I`. From the Mac, open
`http://<linux-host-ip>:8000/`. Confirm the server locally with:

```bash
curl --head http://127.0.0.1:8000/
```

If UFW blocks the connection, allow TCP port 8000 only from the local subnet,
for example:

```bash
sudo ufw allow from 192.168.0.0/24 to any port 8000 proto tcp
```
