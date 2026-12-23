# Contributing to nf-modules

This repository holds Nextflow modules and subworkflows that CCBR pipelines share.
A **module** wraps a single process, usually one tool or script.
A **subworkflow** chains several modules together.
The layout follows [nf-core/modules](https://github.com/nf-core/modules), so pipelines can install our components with nf-core tools.

## Before you start

### Check that your component is new

New CCBR modules and subworkflows must differ from what nf-core already provides. The only exception is an unchanged nf-core module needed by a subworkflow in this repository. Keep those copies under `modules/nf-core`.
Search the [nf-core modules](https://nf-co.re/modules) and [subworkflows](https://nf-co.re/subworkflows) pages, or run:

```sh
pixi run nf-core modules list remote <tool>
```

If your pipeline only needs an existing nf-core component, install it from nf-core instead of copying it here.
If you're adapting an nf-core module (for example, using a CCBR container or adding an output), that's fine.
Say what you changed in the module's `meta.yml` description, and add a link to the original nf-core code in the "References" section of the README.

Also check [modules/CCBR](../modules/CCBR) and [subworkflows/CCBR](../subworkflows/CCBR) so you don't duplicate one of ours.

### Set up your tools

We use [Pixi](https://pixi.sh) on Apple Silicon and Linux x86-64 (including Biowulf) to install the right versions of Nextflow, nf-core tools, and nf-test.
After [installing a current release of Pixi](https://pixi.sh/latest/#installation), run commands from the repository root with `pixi run <command>`. The default environment includes nf-core tools, nf-test, and documentation dependencies.
To run tests, use Docker, Podman (`--profile podman`), or Apptainer (`--profile apptainer`).

#### On Biowulf

Install a current Pixi release in your user account; Biowulf's `pixi/0.40.3` module cannot read this repository's lockfile.
Run tests on a compute node, not the login node. For a small test, start an [interactive job](https://hpc.nih.gov/docs/userguide.html#int) with `sinteractive --cpus-per-task=4 --mem=10g`.
On the compute node, load [Apptainer](https://hpc.nih.gov/apps/apptainer.html):

```sh
module load apptainer
```

Use `--profile apptainer` instead of `--profile docker` in the test commands below.

## Create a module or subworkflow

1. Create a new branch for your work.
2. Generate the files from the nf-core template:

   ```sh
   pixi run nf-core modules create <tool>/<subtool> --author @<your-github-username>
   ```

   For a subworkflow, use `pixi run nf-core subworkflows create <name> --author @<your-github-username>` instead.
   The template puts your files in `modules/CCBR/<tool>/<subtool>/` or `subworkflows/CCBR/<name>/`.
   Every module a subworkflow uses must also be in this repository. If one is missing, add it in the same pull request. Put custom or adapted modules under `modules/CCBR` and unchanged nf-core dependencies under `modules/nf-core`.

3. Edit `main.nf`. Set a `container` with a pinned version tag (not `latest`), such as one of the `nciccbr/*` images from [CCBR/dockers2](https://github.com/CCBR/dockers2).
   The container is the preferred way to run the module. If you also want to support Conda, you can keep the `conda` line and its environment file.

   If a module's custom process script lives in a separate file, commit it in the module's `templates/` directory next to `main.nf` and load it with `template 'script.py'` in the `script:` block.
   Don't rely on the source pipeline's `bin/` directory. See [custom/countfastq](../modules/CCBR/custom/countfastq) for an example.

4. Fill in `meta.yml` with a description, keywords, the tools used, and every input and output.
   This file is used to build the [documentation website](https://ccbr.github.io/nf-modules/).

[modules/CCBR/custom/bed2saf](../modules/CCBR/custom/bed2saf) is a good, small example to copy from.

## Write tests

Every new module and subworkflow needs tests written with [nf-test](https://www.nf-test.com/).
Put them in a `tests/` folder next to `main.nf`:

```text
modules/CCBR/custom/bed2saf/
├── main.nf
├── meta.yml
└── tests/
    ├── main.nf.test
    └── main.nf.test.snap
```

Your `main.nf.test` should include:

- tags for the component, such as `modules`, `modules_CCBR`, `custom`, and `custom/bed2saf`. Our automated tests use these tags to find which tests to run.
- a test that runs on small example data and saves a snapshot of the outputs
- a stub test (`options "-stub-run"`) that checks the `stub:` block in `main.nf`

For example data, use the nf-core test datasets listed in [tests/config/test_data.config](../tests/config/test_data.config), for example `params.test_data['sarscov2']['genome']['test_bed']`.
If you need your own files, keep them tiny, add them under [data/](../data), and load them with `file("${baseDir}/data/<path>")`.
Never commit real patient data.

Run the tests and create the snapshot file:

```sh
pixi run nf-test test --tag <tool>/<subtool> --profile docker --update-snapshot
```

Open `main.nf.test.snap` and check that the outputs look right.
Then run the same command without `--update-snapshot` to make sure the results are the same each time.
Commit the `.snap` file along with your test.

Older components have pytest-workflow tests in the top-level [tests/](../tests) folder.
Don't add new tests there.

## Lint your code

nf-core tools checks that your component follows the expected structure:

```sh
pixi run nf-core modules lint <tool>/<subtool>
pixi run nf-core subworkflows lint <name>
```

Fix any failures before opening a pull request.

## Pre-commit hooks

Pre-commit can automatically format your code, check for spelling errors, etc. every time you commit.

Install [pre-commit](https://pre-commit.com/#installation) if you haven't already,
then run `pre-commit install` to install the hooks specified in `.pre-commit-config.yaml`.
Pre-commit will run the hooks every time you commit.

Commit messages must follow [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/), for example `feat: create custom/bed2saf module`.

## Changelog

Keep the changelog up to date with all notable changes in `CHANGELOG.md`[^2].
Add new modules and subworkflows under the development version heading with your pull request number, for example `- custom/bed2saf (#50)`.

[^2]: changelog guidelines: <https://keepachangelog.com/en/1.1.0/>

## Open a pull request

Open a pull request into `main` and fill out every section of the template.
Explain what the component does and how it differs from nf-core.
GitHub Actions will lint and test your component, and a CCBR team member will review it.

## VS code extensions

If you use VS code, installing [nf-core extension pack](https://marketplace.visualstudio.com/items?itemName=nf-core.nf-core-extensionpack) is recommended.
