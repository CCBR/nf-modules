---
name: contribute-nextflow-module-subworkflow
description: >
  Use when asked to contribute a Nextflow module or subworkflow from a pipeline
  repository to CCBR/nf-modules, or to add or update one directly in a CCBR/nf-modules
  checkout. Check for an nf-core equivalent, adapt the component for reuse, and
  add nf-test tests alongside main.nf in CCBR/nf-modules.
metadata:
  version: "1" # skill version within quiver; not the quiver app version
  authors: "kelly-sovacool"
  reviewers: "kopardev"
---

# Contribute a Nextflow module or subworkflow

## When to use this skill

Most contributions start in the Nextflow pipeline checkout that contains the component. You can also start in a clone of [CCBR/nf-modules](https://github.com/CCBR/nf-modules) to work on a contribution directly.

Use this skill to:

- create a new module (`modules/CCBR/<tool>[/<subtool>]`) or subworkflow (`subworkflows/CCBR/<name>`)
- port a process or workflow from a pipeline or project into CCBR/nf-modules
- adapt an nf-core module or subworkflow for CCBR needs
- add nf-test tests to an existing component that only has the legacy pytest-workflow tests under `tests/`

Don't use it to install components from this repo into a pipeline. The README covers that (`nf-core modules --git-remote https://github.com/CCBR/nf-modules install <module>`).

## Repository rules

The repo is laid out like nf-core/modules (`.nf-core.yml` sets `repository_type: modules` and `org_path: CCBR`), but these rules are specific to it:

1. **CCBR components must differ from nf-core.** A contribution has to add something: a different tool, a CCBR-specific script, different inputs or outputs, extra steps, or a CCBR container. The only exception is an unchanged nf-core module that a subworkflow in this repository needs. Keep that module under `modules/nf-core` (rule 6). Don't copy unchanged nf-core subworkflows or modules that no subworkflow here needs.
2. **Credit adapted code.** When a component starts from nf-core code, say so in the `meta.yml` description (for example "Adapted from the nf-core samtools sort module.") and add a line to the "References" section of `README.md` with a commit-pinned link to the nf-core source.
3. **Every new component needs nf-test tests**, stored in a `tests/` directory next to its `main.nf`:

   ```text
   modules/CCBR/<tool>/<subtool>/
   ├── main.nf
   ├── meta.yml
   └── tests/
       ├── main.nf.test
       ├── main.nf.test.snap
       └── nextflow.config   # optional, for ext.args / ext.prefix
   ```

   Subworkflows use the same layout under `subworkflows/CCBR/<name>/`. CI (`.github/workflows/test.yml`) treats a component as an nf-test component when `main.nf.test` exists there. Don't add new tests under the top-level `tests/modules` or `tests/subworkflows` directories; those hold legacy pytest-workflow tests.

4. **Pin a container.** Every process sets one `container` directive with a fixed tag, usually a CCBR image from Docker Hub such as `nciccbr/ccbr_ubuntu_base_20.04:v6.1` (built in [CCBR/dockers2](https://github.com/CCBR/dockers2)) or an official image like `python:3.14.7`. Don't use `latest`. Prefer the container for running the module. You can also include a `conda` directive and an `environment.yml` if the directive uses one. Conda support is optional.
5. **No secrets, credentials, PHI, or absolute paths** in code, configs, or test data.
6. **Keep subworkflow dependencies in this repo.** Reuse modules that are already here. If a required module is missing, include it in the same PR: put custom or adapted modules under `modules/CCBR` and unchanged nf-core modules under `modules/nf-core`. For an unchanged copy, keep the upstream files and record the source commit in the PR.
7. **DSL2 only**, following nf-core module conventions: a `meta` map on inputs and outputs, `task.ext.args` and `task.ext.prefix`, `task.ext.when`, a `stub:` block, and emitted tool versions.

## Instructions

### 1. Find the source and destination

- **Starting in a pipeline checkout:** Find the component and read its callers, process configuration, and any existing tests. Note which inputs, options, helper scripts, and modules the pipeline supplies. If `modules.json` exists, check it for the origin of installed components and any recorded patches.
- **Starting in a CCBR/nf-modules checkout:** Use it as the destination. Read the component you plan to update or a similar one if you're starting from scratch. If you're porting code, inspect the source pipeline too.

For a port, reuse a CCBR/nf-modules checkout in the workspace or clone it into a separate workspace folder outside the pipeline checkout. If no such location is available, ask the user to make a destination checkout available. Check the Git remotes to confirm the destination is CCBR/nf-modules or a fork. Keep the pipeline checkout unchanged.

Run the contribution commands below from the root of the CCBR/nf-modules checkout. Use `pixi run <command>` to run tools in the default environment. nf-test reads `nf-test.config` from that checkout.

Before writing code, identify:

- component type (module or subworkflow) and name
- for a subworkflow, every module it includes, and whether each one is already in `modules/CCBR` or `modules/nf-core`
- what it does, the tool(s) and version(s), and the container to use
- inputs and outputs, including which carry a `meta` map
- where the code comes from (a CCBR pipeline, an nf-core module, or new code)
- the GitHub username to list under `authors` and `maintainers`

Naming conventions:

- Module directories are lowercase `tool/subtool` (for example `bedtools/merge`). Put CCBR scripts that don't wrap a single tool under `custom/` (for example `custom/bed2saf`).
- The process name is the path in upper snake case: `custom/bed2saf` becomes `CUSTOM_BED2SAF`.
- The `meta.yml` `name` is the path in lower snake case (`custom_bed2saf`). The docs site uses it for the page name.
- Subworkflow directories and names use snake_case (`filter_blacklist`, workflow `FILTER_BLACKLIST`).

### 2. Check that it's unique

Check nf-core and CCBR/nf-modules before scaffolding:

```sh
pixi run nf-core modules list remote <tool>
pixi run nf-core subworkflows list remote <keyword>
ls modules/CCBR subworkflows/CCBR
```

If nf-core has a matching component, read its `main.nf` and `meta.yml` and compare them with the proposed contribution. If the nf-core version already meets the pipeline's needs, use it from nf-core unless a subworkflow in this repo needs an unchanged copy (rule 6). Pipeline settings that the existing component already supports can stay in the pipeline. For a custom or adapted component, explain the reusable change in `meta.yml` and the PR description. If the change belongs in an existing CCBR/nf-modules component, update it instead of adding a second copy.

### 3. Scaffold the component

Create a branch first (for example `feat/custom-mytool`). Then scaffold with nf-core tools:

```sh
pixi run nf-core modules create <tool>/<subtool> --author @<github-user> --label process_single
pixi run nf-core subworkflows create <name> --author @<github-user>
```

The nf-core template writes to `modules/CCBR/...` or `subworkflows/CCBR/...` because of `org_path`. Afterwards:

- Set the pinned `container` (rule 4). If you're not adding Conda support, leave out the generated `environment.yml` and `conda` directive.
- Remove every template `TODO` comment.
- If the generated `tests/main.nf.test` uses nf-core-only test data or tags, rewrite it as described in step 5.

If the nf-core CLI can't run, copy the structure of an existing component. `modules/CCBR/custom/bed2saf` is the most current module example.

### 4. Write `main.nf` and `meta.yml`

When porting code, pass required inputs explicitly. Keep pipeline-specific paths and defaults out of the shared component, and check that any helper scripts it needs are available without the source checkout.

If a module's custom process script lives in a separate file, commit it in the module's `templates/` directory next to `main.nf` and load it with `template 'script.py'` in the `script:` block.
Don't rely on the source pipeline's `bin/` directory. See `modules/CCBR/custom/countfastq` for an example.

Model new modules on `modules/CCBR/custom/bed2saf/main.nf`:

- Pick a resource `label` (`process_single`, `process_low`, `process_medium`, `process_high`).
- Emit named outputs (`emit: saf`).
- Report tool versions through the `versions` topic channel with `eval`, like bed2saf does:

  ```groovy
  tuple val("${task.process}"), val('python'), eval('python --version 2>&1 | sed "s/^Python //"'), topic: versions, emit: versions_python
  ```

  Older modules here write a `versions.yml` file instead. Keep that pattern only when editing those modules.

- Read optional flags from `task.ext.args` and output names from `task.ext.prefix`, and keep the `when:` block.
- Add a `stub:` block that creates every non-optional output with `touch`.
- Escape shell variables in script blocks (`\$TMP`).

For subworkflows, make sure all required modules are in the destination checkout before testing (rule 6). New custom or adapted modules need their own `meta.yml` and nf-test tests. Update each `include` to a relative path in the right namespace: `'../../../modules/CCBR/<tool>/<subtool>'` or `'../../../modules/nf-core/<tool>/<subtool>'`. Document each `take:` and `emit:` channel with a comment and pass along the versions of the modules the subworkflow calls. See `subworkflows/CCBR/filter_blacklist/main.nf`.

`meta.yml` must match `main.nf`. Use the nested input and output structure that nf-core tools 4 generates (see `modules/CCBR/custom/bed2saf/meta.yml`). Fill in `description`, `keywords`, `tools` (homepage, documentation, doi, licence), `authors`, and `maintainers`. Subworkflows list the modules they use under `components`. The docs site (`docs/create-listings.py`) builds pages from these files, so keep descriptions accurate and readable.

### 5. Write nf-test tests

If you used `nf-core modules create` or `nf-core subworkflows create` in step 3, edit the `tests/main.nf.test` it created. If you already have a `main.nf` but no test, generate a starter test with the command for your component:

```sh
pixi run nf-test generate process modules/CCBR/<tool>/<subtool>/main.nf
pixi run nf-test generate workflow subworkflows/CCBR/<name>/main.nf
```

The generator writes `main.nf.test` in the same folder as `main.nf`. Move it into the component's `tests/` directory and set `script "../main.nf"`.

The tags must match the CI filters in `.github/workflows/test.yml`:

| Component                      | Required tags                                                                                                                |
| ------------------------------ | ---------------------------------------------------------------------------------------------------------------------------- |
| module `custom/bed2saf`        | `modules`, `modules_CCBR`, `custom`, `custom/bed2saf`                                                                        |
| subworkflow `filter_blacklist` | `subworkflows`, `subworkflows_CCBR`, `subworkflows/filter_blacklist`, plus one tag per included module path (`bwa/mem`, ...) |

Include at least:

- one test with real data that asserts `process.success` (or `workflow.success`) and snapshots the outputs
- one stub test with `options "-stub-run"`

Test data, in order of preference:

1. nf-core test datasets, available as `params.test_data[...]` from `tests/config/test_data.config`. For example, `params.test_data['sarscov2']['genome']['test_bed']`.
2. Small files committed under `data/`, referenced from the repo root with `file("${baseDir}/data/<path>", checkIfExists: true)`. nf-test sets `baseDir` to the directory containing `nf-test.config`. Keep these files to a few KB, and never commit real patient data.

Put test-only process config (`ext.args`, `ext.prefix`) in `tests/nextflow.config` and load it with `config "./nextflow.config"` in the test.

A module test looks like this:

```groovy
nextflow_process {

    name "Test Process CUSTOM_MYTOOL"
    script "../main.nf"
    process "CUSTOM_MYTOOL"
    tag "modules"
    tag "modules_CCBR"
    tag "custom"
    tag "custom/mytool"

    test("sarscov2 bed") {
        when {
            process {
                """
                input[0] = [
                    [ id:'test' ],
                    file(params.test_data['sarscov2']['genome']['test_bed'], checkIfExists: true)
                ]
                """
            }
        }
        then {
            assertAll(
                { assert process.success },
                { assert snapshot(process.out).match() }
            )
        }
    }

    test("sarscov2 bed - stub") {
        options "-stub-run"
        when {
            process {
                """
                input[0] = [
                    [ id:'test' ],
                    file(params.test_data['sarscov2']['genome']['test_bed'], checkIfExists: true)
                ]
                """
            }
        }
        then {
            assertAll(
                { assert process.success },
                { assert snapshot(process.out).match() }
            )
        }
    }
}
```

For a subworkflow, use `nextflow_workflow` with `script "../main.nf"`, `workflow "<NAME>"`, `input[0]`, `input[1]`, ... in a `workflow { }` block, and assert on `workflow.success` and `workflow.out`.

### 6. Run the tests and generate snapshots

Start the container engine, then create the snapshot and run the tests again without `--update-snapshot` to confirm the results are stable:

```sh
pixi run nf-test test --tag <tool>/<subtool> --profile docker --update-snapshot
pixi run nf-test test --tag <tool>/<subtool> --profile docker
```

Use `--tag subworkflows/<name>` for subworkflows. If using Podman, replace `--profile docker` with `--profile podman`. On Biowulf, follow the [compute-node and Apptainer setup in the contributor guide](https://github.com/CCBR/nf-modules/blob/main/.github/CONTRIBUTING.md#on-biowulf) and use `--profile apptainer`.

Open `main.nf.test.snap` and check it:

- every output channel appears, and the md5 sums belong to real content rather than an empty file (unless empty is expected)
- the version entries show the tool versions you expect
- the md5 sums don't change between runs. If an output contains timestamps or paths, snapshot something stable instead, such as the file name, line count, or `path(...).readLines()` subset.

Commit the `.snap` file.

### 7. Lint

```sh
pixi run nf-core modules lint <tool>/<subtool>
pixi run nf-core subworkflows lint <name>
```

Fix every failure. Fix warnings too, unless they come from a convention this repo deliberately follows, such as leaving out the optional Conda environment. Then run `pre-commit run --files <changed files>` if pre-commit is installed.

### 8. Document the change

- Add an entry under the development version heading in `CHANGELOG.md`, in the "New modules" or "New subworkflows" list, with the PR number (for example `- custom/mytool (#80)`). Use the `quiver-add-changelog-entry` skill if it's available.
- If the code was adapted from nf-core, add the credit line to the "References" section of `README.md`.
- If the change affects how people contribute, update `.github/CONTRIBUTING.md`.

### 9. Prepare the pull request

- Use Conventional Commits, for example `feat: create custom/mytool module`. If you helped write the code, end the commit message with `_AI-assisted_: <model>`.
- Fill out every section of `.github/PULL_REQUEST_TEMPLATE.md`: say how the component differs from nf-core (or that nf-core has nothing similar), link related issues, list the nf-test commands you ran, and tick or strike through each checklist item.
- For AI-assisted PRs, add the `AI-assisted` label and end the PR body with _AI-assisted_.
- If asked to open a PR, open a draft against `CCBR/nf-modules`, not the source pipeline. Leave review and merging to the user.

## Examples

### Port a script from a project as a new module

User: "Add the bed-to-SAF conversion from the CCBR-XYZ project as a module."

This example shows how to port a component like `custom/bed2saf`. That module now exists in CCBR/nf-modules, so reuse it if it meets the pipeline's needs.

1. In the project checkout, read the conversion script and its caller. Identify the BED input, the SAF output, and any settings that only apply to the pipeline.
2. In the CCBR/nf-modules checkout, check for an equivalent in nf-core and CCBR/nf-modules before writing code.
3. For a new port, put `CUSTOM_BED2SAF` and its `meta.yml` in `modules/CCBR/custom/bed2saf/`. Pass the BED file as an input so the module can run without the project checkout. Add an nf-test using `params.test_data['sarscov2']['genome']['test_bed']`.
4. From the CCBR/nf-modules checkout, run `pixi run nf-test test --tag custom/bed2saf --profile docker --update-snapshot` (use `--profile apptainer` on Biowulf), review the snapshot, and rerun without `--update-snapshot`. Then run `pixi run nf-core modules lint custom/bed2saf`.

### Request that duplicates nf-core

User: "Add a samtools index module."

`nf-core modules list remote samtools` shows nf-core already has `samtools/index`. If the pipeline just needs that module, recommend `nf-core modules install samtools/index`. If a subworkflow in this repo needs the unchanged module and it isn't already here, add it under `modules/nf-core/samtools/index` as part of the subworkflow contribution.

## Safety and limitations

- Don't commit credentials, PHI, internal sample names, or absolute paths, and keep test data small and synthetic or public.
- Don't push to `main`, publish releases, or merge PRs. Releases go through the draft-release workflow and a human.
- Ask before deleting or rewriting existing modules. Other CCBR pipelines install them, so changes to inputs, outputs, or process names can break those pipelines. Point out breaking changes in the PR and the changelog.
- Make contribution changes only in the CCBR/nf-modules checkout. Update the source pipeline only if the user separately requests it.
- Tests with real data need Docker, Podman, or Apptainer and network access to download containers and nf-core test data. If those aren't available, still write the tests, run the stub test without `--profile` (it runs locally, but `eval` version commands need the tool on your `PATH`), and tell the user which tests you couldn't run.
- The top-level `tests/` directory holds legacy pytest-workflow tests for older components. Use nf-test for new work, and don't remove the legacy tests unless the user asks.
