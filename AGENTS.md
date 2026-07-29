# Repository Guidelines

## Project Structure & Module Organization

`vsd/` contains the Python package and `vsd` CLI. Keep command wiring in
`vsd/__main__.py`; backend communication, graph handling, Zephyr generation,
build orchestration, and Renode simulation live in their corresponding modules.
`demo/` holds Zephyr applications, the sample system graph, and reusable
templates. Put maintenance and broad platform-validation utilities in `tools/`.
GitHub and GitLab automation is defined in `.github/workflows/workflow.yml` and
`.ci.yml`. Generated `workspace/`, `build/`, and `*.egg-info` content is ignored
and must not be committed.

## Build, Test, and Development Commands

Create an isolated editable installation:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -e .
vsd init workspace
export VSD_WORKSPACE="$PWD/workspace"
```

Run `vsd run` to start the browser application on `localhost:9000`. Exercise
the command-line flow with:

```bash
vsd prepare-zephyr-app demo/stm32-led-thermometer.json demo/blinky-temperature
vsd simulate demo_blinky_temp
```

Install `tools/requirements.txt` and run `./tools/validate.py all-socs` for the
CI-style platform matrix. This requires the initialized Zephyr workspace,
toolchain, and Renode dependencies described in `README.md`.

## Coding Style & Naming Conventions

Use four spaces in Python, `snake_case` for functions and modules, and
`CapWords` for classes. Group standard-library, third-party, and local imports;
prefer `pathlib.Path` for filesystem work. Match nearby type annotations and
error handling instead of introducing new abstractions. C demo code follows
Zephyr conventions: tabs for indentation, `snake_case` symbols, and uppercase
macros. Preserve copyright and SPDX headers. No formatter is configured, so
keep edits consistent with surrounding code.

## Testing Guidelines

There is no standalone unit-test suite. Validate the smallest affected surface,
then run the demo build and Renode simulation for build, graph, template, or
backend changes. Treat a simulation that runs until the CI timeout as success.
For template changes, test both the checked-in demo and `--from-template`
generation. Include exact commands and results in the pull request.

## Commit & Pull Request Guidelines

Recent commits use short imperative subjects, often prefixed by a tracked issue
and component, for example `[#58478] vsd: init: Improve printed information`.
Keep commits focused and sign them off with `git commit -s`. Pull requests
should explain the user-visible change, link the issue, list validation
evidence, and include screenshots for browser or graph-rendering changes.
