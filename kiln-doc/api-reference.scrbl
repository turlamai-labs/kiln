#lang scribble/manual
@(require (for-label racket/base racket/system racket/file
                     kiln-tools/project kiln-tools/project-check
                     kiln-tools/project-build kiln-tools/project-run
                     kiln-tools/size-report kiln-tools/doctor
                     kiln-tools/kiln-cli))
@title[#:tag "api-reference"]{Experimental Racket API}

These modules expose the same operations as the installed CLI. Reports are
hashes containing JSON-compatible values. The schema is experimental;
callers should inspect the status before reading success-only fields.

@section{Project lifecycle}
@defmodule[kiln-tools/project]
@defproc[(new-project [destination path-string?]) hash?]{
Creates a new directory containing @tt{main.rkt} and @tt{kiln.json}.
Existing files, directories and links are rejected. A partial creation
failure may leave newly created files for inspection. No existing project
is deleted.}

@defmodule[kiln-tools/project-check]
@defproc[(check-project [directory path-string?]) hash?]{
Reads the version-1 project manifest and checks trusted source against
the restricted compiler profile. Expansion may execute host code.
This operation does not generate firmware.}

@section{Native artifacts}
@defmodule[kiln-tools/project-build]
@defproc[(build-project [directory path-string?] [destination path-string?]
                        [#:resolve resolve procedure? find-executable-path]) hash?]{
Compiles a 32-bit project for the synthetic Cortex-M4 layout using LLVM 20.
The resolver accepts a tool name and returns a path or false.
The destination must not exist. A successful report includes the artifact
path and resource report. It does not establish execution or board support.}

@defmodule[kiln-tools/size-report]
@defproc[(size-report [elf path-string?]) hash?]{
Reports ELF resource accounting against the synthetic layout.
The stack reservation is 512 bytes; unknown actual stack consumption
remains JSON null. The target layout is not proof of board compatibility.}

@section{Simulator}
@defmodule[kiln-tools/project-run]
@defproc[(run-project [directory path-string?] [expected exact-integer?]
                      [#:resolve resolve procedure? find-executable-path]) hash?]{
Builds a separate temporary QEMU MPS2-AN386 image and checks startup
and the expected signed 32-bit integer. Linux is the verified host.
A wrong expectation, missing tool or timeout produces a failure report.
No hardware is accessed; the earlier build artifact is not executed.}

@section{Discovery and automation}
@defmodule[kiln-tools/doctor]
@defproc[(doctor-report [#:resolve resolve procedure? find-executable-path]) hash?]{
Reports tool availability without executing tools. Availability does not
establish version compatibility or qualification.}

@defmodule[kiln-tools/kiln-cli]
@defproc[(kiln-capabilities) hash?]{
Reports the experimental operation inventory and machine-interface
capabilities. No hardware operations are available.}

@defproc[(run-kiln-cli [argv vector?]) exact-integer?]{
Runs the CLI dispatcher without exiting the host process. Except for help,
writes a single JSON report to the current output port. Returns 0 for
success, 2 for invalid requests and 1 for other failures.}

@section{Report handling}
@verbatim|{
(require kiln-tools/project-check)
(define report (check-project "hello"))
(unless (equal? (hash-ref report 'status) "ok")
  (error 'check "project rejected: ~a"
         (hash-ref report 'diagnostics)))
}|
Create the project using the Getting Started commands first. Do not parse
human terminal text. Treat trusted-source expansion as host execution,
not as a sandbox.
