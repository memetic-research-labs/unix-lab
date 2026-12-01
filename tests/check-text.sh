#!/usr/bin/env bash
#
# Checks that what a person sees when reading this repository is what an agent
# reads. AGENTS.md is followed by an agent with shell access, so text that a
# reviewer cannot see is a way to smuggle instructions in.
#
# Rule 1: every tracked file is plain ASCII with LF line endings. This rules
#         out zero-width characters, bidirectional overrides, look-alike
#         letters and terminal escape sequences.
#
# Rule 2: Markdown files contain no raw HTML and no link reference definitions
#         outside fenced code blocks. GitHub hides HTML comments and unused
#         reference definitions when it renders a page, but an agent still
#         reads them.
#
# Run it from anywhere inside the repository: tests/check-text.sh

set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

status=0

if ! git ls-files -z | xargs -0 perl -ne '
    if (/[^\x09\x0A\x20-\x7E]/) {
        print "$ARGV:$.: character outside plain ASCII\n";
        $bad = 1;
    }
    close ARGV if eof;
    END { exit($bad ? 1 : 0) }
'; then
    status=1
fi

if ! git ls-files -z -- "*.md" | xargs -0 perl -ne '
    $fence = 0 if $. == 1;
    if (/^\s*(?:```|~~~)/) {
        $fence = !$fence;
    } elsif (!$fence) {
        (my $line = $_) =~ s/`[^`]*`//g;
        if ($line =~ /<(?!https?:\/\/)[A-Za-z!\/?]/) {
            print "$ARGV:$.: raw HTML outside a code block\n";
            $bad = 1;
        }
        if ($line =~ /^ {0,3}\[[^\]]+\]:/) {
            print "$ARGV:$.: link reference definition\n";
            $bad = 1;
        }
    }
    close ARGV if eof;
    END { exit($bad ? 1 : 0) }
'; then
    status=1
fi

if [ "$status" -eq 0 ]; then
    echo "check-text: ok"
else
    echo "check-text: failed"
fi
exit "$status"
