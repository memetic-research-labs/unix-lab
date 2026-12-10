# Unix Lab

A prompt that turns a terminal coding agent into a hands-on tutor for the Unix
command line, taught through a security lens and run as a game.

The whole project is one file, [`AGENTS.md`](AGENTS.md). Put it in `~/unix-lab`
on a Mac, start [OpenCode](https://opencode.ai) there, and the agent becomes a
tutor that:

- teaches the shell, permissions, Homebrew, Git, SSH and network protocols in
  lessons of 5 to 15 minutes;
- has the student type every command in a second terminal, then verifies the
  result itself;
- explains each tool the way a security engineer sees it: what it trusts, what
  it exposes, how it gets misused, and how to defend it;
- awards XP, belts and boss challenges;
- keeps a full log of every lesson and discussion, so any lesson can be
  replayed and any session rewound.

## Status

This is a first version. It has not yet been run through a full curriculum with
a student, so expect rough edges and please open an issue when you find one.

## Quick start

You need a Mac and [OpenCode](https://opencode.ai) installed and connected to a
model. The prompt expects the lab to live in `~/unix-lab`.

With Git:

```sh
git clone https://github.com/memetic-research-labs/unix-lab.git ~/unix-lab
```

Without Git, which is fine because the lab teaches it later:

```sh
mkdir -p ~/unix-lab
curl -fsSL https://raw.githubusercontent.com/memetic-research-labs/unix-lab/main/AGENTS.md -o ~/unix-lab/AGENTS.md
```

Then:

1. Open a terminal, run `cd ~/unix-lab`, and start `opencode`.
2. Open a second terminal window. This is where you type the lesson commands.
3. Tell the agent "let's start".

The first session asks a few questions about you, looks at your machine, drafts
a curriculum with you, and runs one real lesson.

The prompt is written for OpenCode. Other agents that read `AGENTS.md` and have
shell and file access should work, but they are untested.

## How it works

### Lessons

Each lesson covers one idea. You predict what a command will do, run it, compare
the result with your prediction, look at the security angle, and then solve a
short challenge without step-by-step help. When you're stuck, the tutor gives the
smallest hint that gets you moving.

### The skill tree

| Belt | Stage |
|---|---|
| White | Shell and filesystem |
| Yellow | Users, permissions, processes |
| Orange | Homebrew |
| Green | Git |
| Blue | SSH |
| Purple | Protocols: DNS, HTTP, TLS, ports, packet capture |
| Brown | Integrity, encryption, hardening |
| Black | Offense in the lab: capture-the-flag skills |

You earn a belt by beating that stage's boss challenge, not by collecting XP.
If you already know a stage, you can challenge its boss straight away.

### The log

The tutor has no memory between sessions, so it writes everything down in
`~/unix-lab/log`, which is a Git repository of its own:

| File | Holds |
|---|---|
| `dossier.md` | Who you are as a learner: background, goals, strengths, weak spots |
| `curriculum.md` | The skill tree, with a status for every lesson |
| `scoreboard.md` | Belt, XP, bosses, achievements, and a ledger of every XP award |
| `journal.md` | An append-only, timestamped history of every session |
| `machine-changes.md` | Everything installed or changed on your machine, with its undo |
| `lessons/` | One file per lesson, detailed enough to re-run it |

Ask for "replay lesson 4" or "rewind to before the SSH lessons" at any time.

The log is personal. This repository's `.gitignore` excludes `log/`, `sandbox/`
and `private/`, so they are never pushed here.

### Lab machines (experimental)

Some lessons are too risky for a real Mac: anything with `sudo`, changes to
system settings, and attack practice. After the Homebrew stage, the tutor
offers a lab exercise in which it builds two disposable virtual machines with
[Lima](https://lima-vm.io), with your approval: a macOS guest and a Linux VM.
You verify each step, test the isolation yourself, and learn to delete and
rebuild them.

```mermaid
flowchart TB
    subgraph host["Your real Mac"]
        you["You, typing in a second terminal"]
        tutor["Tutor agent in OpenCode"]
        real["Your real files, SSH keys and settings"]
        sandbox["~/unix-lab/sandbox<br/>shell, files, Git"]
        subgraph lima["Lab machines built with Lima (experimental)"]
            mac["macOS guest<br/>sudo, system settings, hardening"]
            linux["Linux VM<br/>Linux lessons, SSH target, attack practice"]
        end
    end
    you -->|"everyday practice"| sandbox
    you -->|"risky macOS work"| mac
    you -->|"Linux and attack practice"| linux
    tutor -->|"sets up and checks"| sandbox
    tutor -->|"sets up and checks"| mac
    tutor -->|"sets up and checks"| linux
    mac -.-x|"no host folders mounted"| real
    linux -.-x|"no host folders mounted"| real
```

This feature is experimental and opt-in:

- Lima labels macOS guests experimental. They need an Apple silicon Mac whose
  macOS is at least as new as the guest's.
- Each machine is a large download and takes many gigabytes of disk.
- The machines contain what happens inside them. The tutor agent still runs on
  your real Mac, and the machines have network access by default.
- If a build fails, the tutor logs what happened and carries on with the
  sandbox and the outside games.

### How Lima works

The lab machines are built with Lima, a command line for running virtual
machines on the Mac. A few details matter for the lab:

- An *instance* is one VM: its memory, CPU, disk and network, described by a
  file Lima keeps in `~/.lima/<name>/`. A *template* picks the guest system;
  the lab uses the built-in `debian-13` template, which points at Debian's
  official cloud image, the same one Debian's own servers run.
- On Apple silicon Macs the guest runs on Apple's Virtualization framework,
  so it is a real machine in its own right: its own kernel, users and root
  disk, not a container.
- Guest memory is carved out of the Mac's unified memory and cannot be
  borrowed back while the guest runs. The tutor sizes the VM from the Mac's
  total memory (4 GiB on a 16 GB Mac, 8 GiB on 24 to 32 GB, 16 GiB on 64 GB
  and up) so the Mac stays usable.
- The disk is sparse: the size you pick is a cap, and the file only grows as
  the guest writes.
- The lab creates the Linux VM with no host folders mounted, so the guest
  sees none of the Mac's files. That is the isolation you test instead of
  being told.
- You reach the guest with `limactl shell unix-lab`, which is just SSH with
  Lima's generated key filled in.

### Outside games

The tutor can also coach you through existing free material when it fits, such
as OverTheWire Bandit, pwn.college, picoCTF, bashcrawl, Learn Git Branching and
vimtutor.

## Safety

The prompt tells the agent to:

- keep practice inside `~/unix-lab/sandbox` or a disposable lab machine;
- leave your real SSH keys, Git config and shell startup files alone;
- explain every `sudo` and every `brew install` before you run it;
- record every change to your machine with the command that undoes it;
- point scanning, cracking and exploitation only at your own machine, your own
  VM, targets it planted itself, and games that invite it.

These are instructions to a language model, not technical controls. Read what
the agent proposes before you approve it, and keep OpenCode's permission prompts
turned on.

## For mentors

Hand the student this repository and let them run it. The log gives you a
record of what was taught, how each lesson went, which hints were needed, and
where the student struggles. The dossier and journal are plain Markdown, and the
log's Git history shows how the plan changed over time.

To change the curriculum, the XP rules or the safety rules, edit `AGENTS.md`.

## Contributing

Changes go through a pull request. Two rules surprise people:

- Every file must be plain ASCII, so no curly quotes, dashes or emoji.
- Markdown may not contain raw HTML or link reference definitions.

Both exist so that nothing in `AGENTS.md` can be hidden from a reviewer. Run
`tests/check-text.sh` and `tests/check-ignore.sh` before you push.

To report a security problem, see [SECURITY.md](SECURITY.md).

## Acknowledgements

The design borrows from OverTheWire, pwn.college, picoCTF and the other games
named in `AGENTS.md`, and from tutoring practices such as predict-then-run,
hint ladders and mastery gating.

## License

[MIT](LICENSE)
